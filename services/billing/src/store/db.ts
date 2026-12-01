import { appendEvents, rateLimit, uuidv7, type NewEvent } from "@skilient/platform";
import type postgres from "postgres";
import type { Key } from "../domain/entitlements";
import type { Plan, TaxRate } from "../domain/pricing";
import { refused, type RefusalReason } from "../refusals";

export type Tx = postgres.TransactionSql;
export type Db = postgres.Sql | Tx;
export type Row = Record<string, unknown>;
export type Doc = Record<string, unknown>;

export async function publish(tx: Tx, events: NewEvent[]): Promise<void> {
  if (events.length) await appendEvents(tx, events);
}

/** `private.rate_limit(key, n, window)`: refuses with the stack's "rate limited" once the window is full. */
export async function limit(tx: Tx, key: string, n: number, seconds: number, reason: RefusalReason = "rate_limited"): Promise<void> {
  if (!(await rateLimit(tx, key, n, seconds))) throw refused(reason);
}

/** A timestamp as the stack's jsonb showed it (UTC, microseconds, +00:00). */
export function stamp(d: Date | string | null | undefined): string | null {
  if (d === null || d === undefined) return null;
  const x = d instanceof Date ? d : new Date(d);
  return x.toISOString().replace("Z", "+00:00");
}

export async function now(db: Db): Promise<Date> {
  const [r] = await db<{ now: Date }[]>`select now()`;
  return r!.now;
}

/** A number as numeric(12, 2) comes back from postgres.js (a string), for the documents. */
export const money = (v: unknown): number => Number(v);

// ---------------------------------------------------------------------------------------------------------------
// Config (billing.* keys; trust's config.changed for the copied keys)
// ---------------------------------------------------------------------------------------------------------------
export async function config<T>(db: Db, key: string): Promise<T> {
  const [r] = await db<{ value: T }[]>`select value from billing.config where key = ${key}`;
  return r!.value;
}
export interface Lifecycle {
  trial_days: number;
  grace_days: number;
  retry_days: number[];
  reminder_days: number[];
  licence_terms_days: number;
  licence_grace_days: number;
  sponsorship_notice_days: number;
  hire_fee_due_days: number;
  hire_fee_dispute_days: number;
  offer_follow_up_days: number;
  checkout_minutes: number;
}
export const lifecycle = (db: Db) => config<Lifecycle>(db, "billing.lifecycle");
export const liveMode = async (db: Db) => (await config<unknown>(db, "billing.live_mode")) === true;
export const company = (db: Db) => config<Record<string, unknown>>(db, "billing.company");

// ---------------------------------------------------------------------------------------------------------------
// Registry, plans, tax
// ---------------------------------------------------------------------------------------------------------------
/** `entitlement_key(key)`: the key or the key an alias names; undefined for an unknown key. */
export async function keyOf(db: Db, name: string): Promise<Key | undefined> {
  const [k] = await db<Key[]>`
    select k.key, k.subject::text as subject, k.kind::text as kind, k.period, k.free_value, k.levels, k.label
      from billing.entitlement_keys k
     where k.key = coalesce((select a.key from billing.entitlement_key_aliases a where a.alias = ${name}), ${name})`;
  return k;
}
export async function keysFor(db: Db, subject?: string): Promise<Key[]> {
  return [
    ...(await db<Key[]>`
      select key, subject::text as subject, kind::text as kind, period, free_value, levels, label
        from billing.entitlement_keys where ${subject ?? null}::text is null or subject::text = ${subject ?? null} order by key`),
  ];
}
export async function aliases(db: Db): Promise<Map<string, string[]>> {
  const out = new Map<string, string[]>();
  for (const a of await db<{ alias: string; key: string }[]>`select alias, key from billing.entitlement_key_aliases order by alias`) {
    if (!out.has(a.key)) out.set(a.key, []);
    out.get(a.key)!.push(a.alias);
  }
  return out;
}

export async function plan(db: Db, id: string): Promise<Plan | undefined> {
  const [p] = await db<Plan[]>`
    select id, audience::text as audience, tier, label, interval, price_pkr::float8 as price_pkr, price_usd::float8 as price_usd, grants, self_serve, active, position
      from billing.plans where id = ${id}`;
  return p;
}

/** `tax_rate_for(province, on)`: the newest rate in force on the date (Pakistan time). */
export async function taxRateFor(db: Db, province: string | null): Promise<(TaxRate & { id: string }) | null> {
  if (!province) return null;
  const [t] = await db<(TaxRate & { id: string })[]>`
    select id::text, label, province, rate::float8 as rate from billing.tax_rates
     where province = ${province} and effective_from <= (now() at time zone 'Asia/Karachi')::date
     order by effective_from desc limit 1`;
  return t ?? null;
}

// ---------------------------------------------------------------------------------------------------------------
// Staff audit (ops_audit_log on the stack): billing's rows, copied to trust's /ops view by audit.recorded
// ---------------------------------------------------------------------------------------------------------------
export interface AuditRow {
  staffId: string;
  action: string;
  targetType: string;
  targetId: string;
  reason: string | null;
  before: unknown;
  after: unknown;
}

/** `billing_audit`: the reason checked as the stack did (3 to 2,000 characters), then one row with before and after. */
export async function audit(tx: Tx, row: AuditRow, checkReason = true): Promise<void> {
  const reason = (row.reason ?? "").trim();
  if (checkReason && (reason.length < 3 || reason.length > 2000)) throw refused("give_a_reason_3_to_2_000_characters");
  const id = uuidv7();
  await tx`
    insert into billing.audit_log (id, staff_id, action, target_type, target_id, reason, before, after)
    values (${id}, ${row.staffId}, ${row.action}, ${row.targetType}, ${row.targetId}, ${reason || null},
            ${row.before == null ? null : JSON.stringify(row.before)}::text::jsonb, ${row.after == null ? null : JSON.stringify(row.after)}::text::jsonb)`;
  await publish(tx, [{ type: "audit.recorded", subjects: [row.staffId], payload: { audit_id: id, action: row.action, target_type: row.targetType, target_id: row.targetId } }]);
}
