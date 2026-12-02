import { entitled as isEntitled, merge, publishedValues, type Key, type Subject } from "../domain/entitlements";
import { refused, refusedWith } from "../refusals";
import { aliases, keyOf, keysFor, publish, stamp, type Db, type Doc, type Tx } from "./db";

/**
 * Entitlements (PRD 4b.2 to 4b.4): grants merged per subject and key, metered keys spent under a row lock with
 * add-on top-ups, and what changed published as entitlement.changed to every service that copies it.
 */

/** Active (non add-on) grant values and what is left of active top-ups, for one subject and key. */
async function grantFacts(db: Db, type: Subject, id: string, key: string): Promise<{ values: unknown[]; extras: number; addOns: number }> {
  const [r] = await db<{ values: unknown[] | null; extras: number; add_ons: number }[]>`
    select array_agg(g.value) filter (where g.source <> 'add_on') as values,
           coalesce(sum((g.value #>> '{}')::int - g.consumed) filter (where g.source = 'add_on' and (g.value #>> '{}')::int > g.consumed), 0)::int as extras,
           coalesce(sum((g.value #>> '{}')::int) filter (where g.source = 'add_on'), 0)::int as add_ons
      from billing.entitlement_grants g
     where g.subject_type = ${type} and g.subject_id = ${id} and g.key = ${key}
       and g.revoked_at is null and g.starts_at <= now() and (g.ends_at is null or g.ends_at > now())`;
  const beta = type === "user" ? await betaValue(db, id, key) : undefined;
  return { values: [...(r?.values ?? []), ...(beta === undefined ? [] : [beta])], extras: r?.extras ?? 0, addOns: r?.add_ons ?? 0 };
}

/**
 * The beta phase (`billing.beta`, decision 2026-12-02): while `free_pro` is true every active student holds Student
 * Pro's grants, derived like the stack's `derived_user_values` (never a stored grant, never bought). The value of one
 * key for one user, or undefined when the beta gives nothing.
 */
async function betaValue(db: Db, userId: string, key: string): Promise<unknown> {
  const [r] = await db<{ v: unknown }[]>`
    select p.grants -> ${key} as v from billing.plans p
     where p.id = 'student_pro_monthly'
       and coalesce((select (c.value ->> 'free_pro')::boolean from billing.config c where c.key = 'billing.beta'), false)
       and exists (select 1 from billing.members m where m.user_id = ${userId} and m.role = 'student' and m.status = 'active')`;
  return r?.v ?? undefined;
}

/** Whether the beta gives students Pro free now. */
export async function betaFreePro(db: Db): Promise<boolean> {
  const [r] = await db<{ on: boolean | null }[]>`select (value ->> 'free_pro')::boolean as on from billing.config where key = 'billing.beta'`;
  return r?.on === true;
}

/** `entitlement_value(type, id, key)`: null for an unknown key or another subject's key. */
export async function value(db: Db, type: Subject, id: string | null, name: string): Promise<unknown> {
  const k = await keyOf(db, name);
  if (!k || k.subject !== type || !id) return null;
  return merge(k, (await grantFacts(db, type, id, k.key)).values);
}

/** `entitled(type, id, key)`: false for an unknown key or another subject's key. */
export async function entitled(db: Db, type: Subject, id: string | null, name: string): Promise<boolean> {
  const k = await keyOf(db, name);
  if (!k || k.subject !== type || !id) return false;
  const f = await grantFacts(db, type, id, k.key);
  return isEntitled(k, merge(k, f.values), f.extras);
}

/**
 * `quota_period_start(type, id, key)`, computed in Postgres as the stack did and returned as text, so the paid
 * subscription's start keeps its microseconds (a JavaScript Date would drop them and the counter would miss it).
 */
export async function periodStart(db: Db, type: Subject, id: string, k: Key): Promise<string | null> {
  if (k.period === "none") return null;
  const [r] = await db<{ start: string | null }[]>`
    with sub as (select current_period_start as s from billing.subscriptions
                  where subject_type = ${type} and subject_id = ${id} and status in ('active', 'past_due'))
    select (case ${k.period}
             when 'quarter' then date_trunc('quarter', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'
             when 'month' then date_trunc('month', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'
             when 'billing_period' then coalesce((select s from sub), date_trunc('month', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi')
             else (select case when a.anchor is null then date_trunc('year', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'
                               else a.anchor + make_interval(years => greatest(0, extract(year from age(now(), a.anchor))::int)) end
                     from (select coalesce((select s from sub),
                                           (select min(g.starts_at) from billing.entitlement_grants g
                                             where g.subject_type = ${type} and g.subject_id = ${id} and g.key = 'uni.plan'
                                               and g.source in ('plan', 'admin') and g.revoked_at is null and g.starts_at <= now()
                                               and (g.ends_at is null or g.ends_at > now()))) as anchor) a) end)::text as start`;
  return r?.start ?? null;
}

/** `quota_status(type, id, key)`: limit, use and top-ups of one metered key this period (null for other keys). */
export async function quotaStatus(db: Db, type: Subject, id: string, name: string): Promise<Doc | null> {
  const k = await keyOf(db, name);
  if (!k || k.kind !== "limit" || k.subject !== type) return null;
  const period = await periodStart(db, type, id, k);
  const f = await grantFacts(db, type, id, k.key);
  const limitValue = Number(merge(k, f.values));
  const [c] = await db<{ used: number }[]>`
    select used from billing.usage_counters where subject_type = ${type} and subject_id = ${id} and key = ${k.key} and period_start = ${period}::text::timestamptz`;
  const used = c?.used ?? 0;
  return { key: k.key, limit: limitValue, used, extras: f.extras, remaining: Math.max(limitValue - used, 0) + f.extras, period_start: stamp(period) };
}

/** `effective_entitlements(type, id)`: every registry key of the subject, merged, plus metered status. */
export async function effective(db: Db, type: Subject, id: string): Promise<Doc> {
  const values: Doc = {};
  const quotas: Doc = {};
  for (const k of await keysFor(db, type)) {
    values[k.key] = merge(k, (await grantFacts(db, type, id, k.key)).values);
    if (k.kind === "limit") quotas[k.key] = await quotaStatus(db, type, id, k.key);
  }
  return { values, quotas };
}

/**
 * `consume_quota(type, id, key, n)`: one transaction, the period's counter row locked, the plan's allowance first,
 * then top-ups ending soonest; two parallel requests never both spend the last credit. Returns what is left.
 */
export async function consume(tx: Tx, type: Subject, id: string, name: string, n: number): Promise<number> {
  const k = await keyOf(tx, name);
  if (!k || k.kind !== "limit" || k.subject !== type || !id) throw refused("this_isn_t_included_in_your_plan");
  if (!Number.isInteger(n) || n < 1 || n > 1000) throw refused("invalid_amount");
  const period = await periodStart(tx, type, id, k);
  await tx`insert into billing.usage_counters (subject_type, subject_id, key, period_start, used) values (${type}, ${id}, ${k.key}, ${period}::text::timestamptz, 0) on conflict do nothing`;
  const [c] = await tx<{ used: number }[]>`
    select used from billing.usage_counters where subject_type = ${type} and subject_id = ${id} and key = ${k.key} and period_start = ${period}::text::timestamptz for update`;
  const used = c!.used;
  const limitValue = Number(merge(k, (await grantFacts(tx, type, id, k.key)).values));
  const base = Math.min(n, Math.max(limitValue - used, 0));
  let rest = n - base;
  if (rest > 0) {
    const topUps = await tx<{ id: string; left_over: number }[]>`
      select x.id, (x.value #>> '{}')::int - x.consumed as left_over from billing.entitlement_grants x
       where x.subject_type = ${type} and x.subject_id = ${id} and x.key = ${k.key} and x.source = 'add_on'
         and x.revoked_at is null and x.starts_at <= now() and (x.ends_at is null or x.ends_at > now())
         and (x.value #>> '{}')::int > x.consumed
       order by x.ends_at nulls last, x.created_at for update`;
    for (const g of topUps) {
      if (rest === 0) break;
      const take = Math.min(rest, g.left_over);
      await tx`update billing.entitlement_grants set consumed = consumed + ${take} where id = ${g.id}`;
      rest -= take;
    }
    if (rest > 0) throw refused("you_ve_used_this_period_s_allowance");
  }
  await tx`update billing.usage_counters set used = used + ${base} where subject_type = ${type} and subject_id = ${id} and key = ${k.key} and period_start = ${period}::text::timestamptz`;
  return Math.max(limitValue - used - base, 0) + (await grantFacts(tx, type, id, k.key)).extras;
}

/** `release_quota(type, id, key, n)`: this period's counter first, then the newest top-up. */
export async function release(tx: Tx, type: Subject, id: string, name: string, n: number): Promise<void> {
  const k = await keyOf(tx, name);
  if (!k || k.kind !== "limit" || !Number.isInteger(n) || n < 1) return;
  const period = await periodStart(tx, type, id, k);
  const [c] = await tx<{ used: number }[]>`
    select used from billing.usage_counters where subject_type = ${type} and subject_id = ${id} and key = ${k.key} and period_start = ${period}::text::timestamptz for update`;
  let rest = n;
  const back = Math.min(c?.used ?? 0, rest);
  if (back > 0) {
    await tx`update billing.usage_counters set used = used - ${back} where subject_type = ${type} and subject_id = ${id} and key = ${k.key} and period_start = ${period}::text::timestamptz`;
    rest -= back;
  }
  const spent = await tx<{ id: string; consumed: number }[]>`
    select id, consumed from billing.entitlement_grants
     where subject_type = ${type} and subject_id = ${id} and key = ${k.key} and source = 'add_on' and consumed > 0
     order by ends_at desc nulls first for update`;
  for (const g of spent) {
    if (rest === 0) break;
    const take = Math.min(rest, g.consumed);
    await tx`update billing.entitlement_grants set consumed = consumed - ${take} where id = ${g.id}`;
    rest -= take;
  }
}

/** `require_entitlement(key)` for a subject already resolved from the caller. */
export async function requireEntitlement(db: Db, type: Subject, id: string, name: string): Promise<void> {
  const k = await keyOf(db, name);
  if (!k) throw refused("this_isn_t_included_in_any_plan");
  if (!(await entitled(db, k.subject, id, k.key))) throw refusedWith("not_included_in_your_plan", k.label);
  void type;
}

// ---------------------------------------------------------------------------------------------------------------
// Publishing: entitlement.changed with absolute values (null when back at the free value), only on a change
// ---------------------------------------------------------------------------------------------------------------
/** The subjects with any grant or publish state (for the backfill and the period sweep). */
export async function knownSubjects(db: Db): Promise<{ type: Subject; id: string }[]> {
  return [
    ...(await db<{ type: Subject; id: string }[]>`
      select distinct subject_type::text as type, subject_id::text as id from billing.entitlement_grants
      union select k.subject::text, p.subject_id::text from billing.published p join billing.entitlement_keys k on k.key = p.name
      union select 'user', m.user_id::text from billing.members m
       where m.role = 'student' and m.status = 'active'
         and coalesce((select (c.value ->> 'free_pro')::boolean from billing.config c where c.key = 'billing.beta'), false)
      order by 2`),
  ];
}

/**
 * Publishes what changed for each subject since the last publish: every published name whose value or counter period
 * moved. Called in the transaction of every write that touches grants, by the tick (grants that ended, periods that
 * rolled) and by the backfill job (copies converge after cutover).
 */
export async function syncPublished(tx: Tx, subjects: readonly { type: Subject; id: string }[]): Promise<number> {
  const seen = new Set<string>();
  const al = await aliases(tx);
  let changed = 0;
  for (const s of subjects) {
    if (seen.has(s.id)) continue;
    seen.add(s.id);
    const keys = await keysFor(tx, s.type);
    const values = new Map<string, unknown>();
    // Market counts a limit's use per period against the copy (market Q7, decisions 2026-12-01): a top-up is published
    // as part of the allowance for as long as it runs (billing can't see what market spent of it: billing-status.md Q2).
    const extras = new Map<string, number>();
    const periods = new Map<string, string | null>();
    for (const k of keys) {
      const f = await grantFacts(tx, s.type, s.id, k.key);
      values.set(k.key, merge(k, f.values));
      extras.set(k.key, f.addOns);
      if (k.kind === "limit") {
        const p = stamp(await periodStart(tx, s.type, s.id, k));
        periods.set(k.key, p);
        for (const a of al.get(k.key) ?? []) periods.set(a, p);
      }
    }
    const shown = publishedValues(keys, al, values, extras);
    // An organisation with a hiring-fee invoice unpaid after its due date can't send contact requests (the stack's
    // consume_quota wrapper): its contact credits are published as none until the invoice is paid, voided or waived.
    if (s.type === "org") {
      const [late] = await tx`select 1 from billing.hire_fees where org_id = ${s.id} and status = 'invoiced' and due_at < now()`;
      if (late) for (const name of ["contact.credits", ...(al.get("contact.credits") ?? [])]) shown.set(name, null);
    }
    const before = new Map(
      (await tx<{ name: string; value: unknown; period_start: Date | null }[]>`select name, value, period_start from billing.published where subject_id = ${s.id}`).map((r) => [
        r.name,
        { value: r.value, period: stamp(r.period_start) },
      ]),
    );
    for (const [name, v] of shown) {
      const period = periods.get(name) ?? null;
      const was = before.get(name);
      const same = was ? JSON.stringify(was.value) === JSON.stringify(v) && (v === null || was.period === period) : v === null;
      if (same) continue;
      await tx`
        insert into billing.published (subject_id, name, value, period_start, updated_at) values (${s.id}, ${name}, ${v === null ? null : JSON.stringify(v)}::text::jsonb, ${period}::text::timestamptz, now())
        on conflict (subject_id, name) do update set value = excluded.value, period_start = excluded.period_start, updated_at = now()`;
      await publish(tx, [{ type: "entitlement.changed", subjects: [s.id], payload: { subject_id: s.id, key: name, value: v, ...(period && v !== null ? { period_start: period } : {}) } }]);
      changed++;
    }
  }
  return changed;
}
