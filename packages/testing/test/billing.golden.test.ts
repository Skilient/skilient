/**
 * Billing golden recordings (W12). Records what the current stack (local Supabase) returns for the ported billing
 * functions, so the billing service can be held to the same results. The sheet is docs/azure/billing-function-bins.md;
 * the world is test/fixtures/billing-world.ts.
 *
 *   GOLDEN_STACK_DB_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres GOLDEN_RECORD=1 pnpm exec vitest run test/billing.golden.test.ts
 *
 * Without GOLDEN_RECORD it compares the stack with the files. Without GOLDEN_STACK_DB_URL the file is skipped. Every
 * case runs in its own transaction that is rolled back, and reads only the fixture's rows (by the fixture's ids, or
 * rows this transaction wrote). Every step a later one depends on checks it worked (`ok`); private helpers run as the
 * owner, so no step is recorded without reaching the stack. Generated ids, tokens and times are recorded as their type
 * (normalised); invoice numbers as their series and their place after the counter this case started from (`n+1`,
 * `n+2`), so the stack's other invoices never change a recording; content hashes as `<hash>`.
 */
import { join } from "node:path";
import type postgres from "postgres";
import { describe, expect, it } from "vitest";
import { actAs, assertLocalStack, attempt, callCurrentStackSql, golden, type SqlOutcome, type StackActor } from "../src/golden";
import * as F from "./fixtures/billing-world";

const DB = process.env["GOLDEN_STACK_DB_URL"];
if (DB !== undefined) assertLocalStack(DB);
const DIR = join(import.meta.dirname, "golden", "billing");

type Tx = postgres.TransactionSql;
const OWNER: StackActor = { role: "postgres" };
const as = (user: string, aal: "aal1" | "aal2" = F.AAL2.has(user) ? "aal2" : "aal1"): StackActor => ({
  role: "authenticated",
  claims: { sub: user, role: "authenticated", aal, email: F.EMAIL[user] },
});

async function seed(tx: Tx): Promise<void> {
  const u = F.UNIVERSITY;
  const year = F.finalYear(new Date());
  await tx.unsafe(`insert into public.universities (id, name, slug, city, province, live_at) values ($1, $2, $3, $4, $5, now() - interval '1 day')`, [u.id, u.name, u.slug, u.city, u.province]);
  await tx.unsafe(`insert into public.university_domains (university_id, domain, kind, source) values ($1, $2, 'both', 'ops')`, [u.id, u.domain]);
  for (const id of F.USERS) {
    const role = F.ROLE[id]!;
    await tx.unsafe(
      `insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
       values ('00000000-0000-0000-0000-000000000000', $1, 'authenticated', 'authenticated', $2, '', now() - interval '30 days',
               '{"provider":"email","providers":["email"]}'::jsonb, $3::text::jsonb, now() - interval '30 days', now())`,
      [id, F.EMAIL[id]!, JSON.stringify({ full_name: F.NAME[id], ...(role === "student" ? {} : { role }) })],
    );
    await tx.unsafe(`update public.profiles set username = $2, department = 'Computer Science', graduation_year = $3, onboarding_complete = true where user_id = $1`, [
      id,
      F.USERNAME[id]!,
      id === F.BILAL ? year : year + 2,
    ]);
  }
  for (const [id, role] of Object.entries(F.STAFF)) await tx.unsafe(`insert into public.staff_roles (user_id, role) values ($1, $2::public.staff_role)`, [id, role]);
  const c = F.COMPANY;
  await tx.unsafe(
    `insert into public.organizations (id, slug, name, domain, website, industry, size, city, signer_role, status, verified_at, province, created_by)
     values ($1, $2, $3, $4, $5, 'Fintech', '11-50', $6, 'Founder', 'verified', now() - interval '20 days', $7, $8)`,
    [c.id, c.slug, c.name, c.domain, `https://www.${c.domain}`, c.city, c.province, F.RIYA],
  );
  for (const [id, role] of Object.entries(F.ORG_ROLE)) await tx.unsafe(`insert into public.org_members (org_id, user_id, role, status) values ($1, $2, $3::public.org_role, 'active')`, [c.id, id, role]);
  await tx.unsafe(`insert into public.university_admins (user_id, university_id, role) values ($1, $2, 'owner')`, [F.UMA, u.id]);
  await tx.unsafe(`update public.universities set owner_id = $2 where id = $1`, [u.id, F.UMA]);
  await tx.unsafe(`insert into public.tax_rates (province, label, rate, effective_from, reason, entered_by) values ($1, $2, $3, (now() at time zone 'Asia/Karachi')::date - 30, $4, $5)`, [
    F.SINDH_TAX.province,
    F.SINDH_TAX.label,
    F.SINDH_TAX.rate,
    F.SINDH_TAX.reason,
    F.SARA,
  ]);
}

/** One step as an actor, in a savepoint: its rows, or the SQLSTATE and message it was refused with. */
async function step<T = unknown>(tx: Tx, actor: StackActor, sql: string, args: unknown[] = []): Promise<SqlOutcome<T>> {
  return attempt(tx, async (sp) => {
    await actAs(sp, actor);
    const rows = await sp.unsafe(sql, args as never[]);
    await actAs(sp, OWNER);
    return rows as unknown as T;
  });
}
function ok<T>(o: SqlOutcome<T>): T {
  if (!o.ok) throw new Error(`a step the case depends on was refused: ${o.code} ${o.message}`);
  return o.value;
}
/** The single value of a one-row, one-column step (refusals unchanged). */
async function one(tx: Tx, actor: StackActor, sql: string, args: unknown[] = []): Promise<SqlOutcome<unknown>> {
  const r = await step<Record<string, unknown>[]>(tx, actor, sql, args);
  return r.ok ? { ok: true, value: Object.values(r.value[0] ?? {})[0] ?? null } : r;
}
const val = async (tx: Tx, actor: StackActor, sql: string, args: unknown[] = []) => ok(await one(tx, actor, sql, args));
async function rows(tx: Tx, sql: string, args: unknown[] = []): Promise<Record<string, unknown>[]> {
  return [...(await tx.unsafe(sql, args as never[]))] as Record<string, unknown>[];
}

/**
 * Rows of `table` written by this case (in the last ten minutes, at or before now()) are spaced a second apart, in the
 * order they were written (earlier spreads first), the newest at now(); repeating it never makes a tie. Triggers are
 * off for the update (owner only, rolled back with the case).
 */
async function apart(tx: Tx, table: string, column = "created_at"): Promise<void> {
  const order = ORDER[table] ?? "ctid";
  await tx.unsafe(`set local session_replication_role = replica`);
  await tx.unsafe(
    `with r as (select ctid, row_number() over (order by ${column} desc, ${order} desc) - 1 as n from ${table}
                 where ${column} > now() - interval '10 minutes' and ${column} <= now())
     update ${table} t set ${column} = now() - r.n * interval '1 second' from r where t.ctid = r.ctid`,
  );
  await tx.unsafe(`set local session_replication_role = origin`);
}

/**
 * The order rows tied at now() are moved apart in: insertion order (`ctid`) for tables never updated, a fixed order of
 * their content for tables whose rows are updated (an update moves a row's ctid).
 */
const ORDER: Record<string, string> = {
  "public.subscriptions": "subject_id, plan_id, status::text",
  "public.payments": "gateway_payment_id",
  "public.entitlement_grants": "subject_id, key, source::text, value::text, coalesce(ends_at::text, ''), coalesce(revoked_reason, '')",
  "public.checkout_sessions": "idempotency_key",
  "public.add_on_orders": "kind, quantity, currency",
  "public.hire_fees": "kind, amount",
  "public.billing_tasks": "kind",
  "public.notifications": "type, user_id, data::text",
  "public.ops_audit_log": "action, target_type, target_id, coalesce(reason, '')",
};
/** Every table a case reads by time, moved apart in write order (safe to repeat: only rows still at now() move). */
async function spread(tx: Tx): Promise<void> {
  for (const t of ["public.subscriptions", "public.payments", "public.notifications", "public.entitlement_grants", "public.checkout_sessions", "public.add_on_orders", "public.hire_fees", "public.billing_tasks", "public.ops_audit_log"])
    await apart(tx, t);
}

const NUMBER = /^(SKL|TEST)(-CN)?-(\d{4})-(\d{6})$/;
const HASH = /^[0-9a-f]{64}$/;
/** Dates the stack prints for people (`DD Mon YYYY`, Pakistan time), relative to the day the case ran. */
const DATE = /^\d{2} [A-Z][a-z]{2} \d{4}$/;
/** Invoice numbers as series and place after this case's starting counter; content hashes as their type. */
function masked(v: unknown, base: Record<string, number>): unknown {
  if (typeof v === "string") {
    const m = NUMBER.exec(v);
    if (m) return `${m[1]}${m[2] ?? ""}-<year>-n+${Number(m[4]) - (base[`${m[1]}${m[2] ?? ""}`] ?? 0)}`;
    if (HASH.test(v)) return "<hash>";
    if (DATE.test(v)) return "<date>";
    const inText = v.replace(/\b\d{2} [A-Z][a-z]{2} \d{4}\b/g, "<date>").replace(/(SKL|TEST)(-CN)?-\d{4}-(\d{6})/g, (_s, a: string, b: string | undefined, n: string) => `${a}${b ?? ""}-<year>-n+${Number(n) - (base[`${a}${b ?? ""}`] ?? 0)}`);
    return inText;
  }
  if (Array.isArray(v)) return v.map((x) => masked(x, base));
  if (v && typeof v === "object") return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, masked(x, base)]));
  return v;
}

async function run(name: string, file: string, body: (tx: Tx) => Promise<unknown>): Promise<void> {
  const out = await callCurrentStackSql(DB!, async (tx) => {
    await seed(tx);
    const base = Object.fromEntries(
      (await rows(tx, `select series, last from public.invoice_counters where year = extract(year from now() at time zone 'Asia/Karachi')::int`)).map((r) => [String(r["series"]), Number(r["last"])]),
    );
    return masked(await body(tx), base);
  });
  if (!out.ok) throw new Error(`case ${name} failed on the stack: ${out.code} ${out.message}`);
  const r = golden(join(DIR, file), name, out.value, { dropKeys: ["idempotency_key"] });
  if (r.status === "differs") expect(r.actual).toEqual(r.expected);
}

// ---- Helpers over the stack's functions ----
const grant = (tx: Tx, type: string, id: string, k: string, value: unknown, source = "admin") =>
  tx.unsafe(
    `insert into public.entitlement_grants (subject_type, subject_id, key, value, source, reason)
     values ($1::public.billing_subject, $2, $3, $4::text::jsonb, $5::public.grant_source, 'golden grant') returning id::text`,
    [type, id, k, JSON.stringify(value), source],
  );
async function readKeys(tx: Tx, type: string, id: string, keys: readonly string[]) {
  const out: Record<string, unknown> = {};
  for (const k of keys)
    out[k] = {
      value: await val(tx, OWNER, `select private.entitlement_value($1::public.billing_subject, $2::uuid, $3)`, [type, id, k]),
      entitled: await val(tx, OWNER, `select private.entitled($1::public.billing_subject, $2::uuid, $3)`, [type, id, k]),
    };
  return out;
}
const SUBJECT_ID: Record<string, string> = { user: F.AMNA, org: F.ORG, university: F.UNI };
const actorFor: Record<string, string> = { user: F.AMNA, org: F.RIYA, university: F.UMA };

async function checkout(tx: Tx, who: string, subject: string, plan: string, currency: string, gateway: string, k: string) {
  return one(tx, as(who), `select private.create_checkout($1, $2, $3, $4, $5)`, [subject, plan, currency, gateway, F.key(k)]);
}
async function sessionOf(tx: Tx, who: string, subject: string, plan: string, k: string, currency = "PKR"): Promise<{ session_id: string; amount: number; currency: string }> {
  return ok(await checkout(tx, who, subject, plan, currency, "simulated", k)) as { session_id: string; amount: number; currency: string };
}
/** Records one normalised gateway event as the webhook route did, then applies it as the cron job did. */
async function deliver(tx: Tx, gateway: string, eventId: string, type: string, event: Record<string, unknown>, live = false) {
  const recorded = (await val(tx, OWNER, `select private.record_billing_event($1, $2, $3, '{}'::jsonb, $4::text::jsonb, $5)`, [gateway, eventId, type, JSON.stringify(event), live])) as {
    duplicate: boolean;
    id?: number;
  };
  if (recorded.duplicate) return { recorded: { duplicate: true }, applied: null };
  const applied = await one(tx, OWNER, `select private.billing_apply_event($1::bigint)`, [recorded.id]);
  return { recorded: { duplicate: false }, applied };
}
async function pay(tx: Tx, s: { session_id: string; amount: number; currency: string }, payment: string, extra: Record<string, unknown> = {}) {
  return deliver(tx, "simulated", `evt_${payment}`, "payment.succeeded", {
    session_id: s.session_id,
    payment_id: payment,
    amount: Number(s.amount),
    currency: s.currency,
    method: "card",
    saved_method_ref: "pm_golden_card",
    ...extra,
  });
}

/** What the fixture's subjects hold and owe, in a stable order. */
async function state(tx: Tx) {
  const ids = [F.AMNA, F.BILAL, F.ORG, F.UNI];
  await spread(tx);
  return {
    subscriptions: await rows(
      tx,
      `select subject_type::text, subject_id::text, plan_id, status::text, gateway, live, payment_method, currency, period_amount::text, cancel_at_period_end, next_period_paid,
              next_plan_id, retry_count, charge_pending, case when current_period_end > now() then 'future' else 'past' end as period_ends, ended_reason,
              (grace_ends_at is not null) as grace, (next_retry_at is not null) as retry_set
         from public.subscriptions where subject_id = any($1::uuid[]) order by subject_id, plan_id, status::text`,
      [ids],
    ),
    grants: await rows(
      tx,
      `select subject_id::text, key, value, source::text, consumed, (ends_at is not null) as ends, revoked_reason
         from public.entitlement_grants where subject_id = any($1::uuid[]) order by subject_id, key, source, created_at, value::text`,
      [ids],
    ),
    payments: await rows(tx, `select kind, amount::text, currency, gateway, gateway_payment_id, method, status, refunded_amount::text, live from public.payments where subject_id = any($1::uuid[]) order by created_at, gateway_payment_id`, [ids]),
    invoices: await rows(
      tx,
      `select number, kind, purpose, lines, subtotal::text, tax_lines, tax_total::text, total::text, currency, status, draft_reasons, live, bill_to, content_hash, (due_at is not null) as due,
              (select c.number from public.invoices c where c.id = i.credits_invoice_id) as credits
         from public.invoices i where subject_id = any($1::uuid[]) order by number`,
      [ids],
    ),
    notices: await rows(tx, `select user_id::text, type, data from public.notifications where user_id = any($1::uuid[]) and type like 'billing_%' order by created_at, type, user_id`, [F.USERS]),
  };
}

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: entitlements", () => {
  it("entitlement_value and entitled after grants, per subject type, with aliases and unknown keys", () =>
    run("merge", "entitlements.json", async (tx) => {
      const before: Record<string, unknown> = {};
      for (const [type, keys] of Object.entries(F.READ_KEYS)) before[type] = await readKeys(tx, type, SUBJECT_ID[type]!, keys);
      for (const [type, id, k, v, source] of F.MERGE_GRANTS) await grant(tx, type, id, k, v, source);
      const after: Record<string, unknown> = {};
      for (const [type, keys] of Object.entries(F.READ_KEYS)) after[type] = await readKeys(tx, type, SUBJECT_ID[type]!, keys);
      // An ended and a revoked grant count for nothing.
      await tx.unsafe(`update public.entitlement_grants set ends_at = now() - interval '1 second', starts_at = now() - interval '2 days' where subject_id = $1 and key = 'cv.pdf_export'`, [F.AMNA]);
      await tx.unsafe(`update public.entitlement_grants set revoked_at = now(), revoked_reason = 'golden revoke' where subject_id = $1 and key = 'org.seats'`, [F.ORG]);
      const ended = await readKeys(tx, "user", F.AMNA, ["cv.pdf_export"]);
      const revoked = await readKeys(tx, "org", F.ORG, ["org.seats", "seats"]);
      const refused: Record<string, unknown> = {};
      for (const [n, [type, k, v]] of Object.entries({
        wrongSubject: ["user", "org.seats", 2],
        badBool: ["user", "cv.pdf_export", 1],
        badEnum: ["org", "org.plan", "platinum"],
        negative: ["org", "org.seats", -1],
        fraction: ["org", "org.seats", 1.5],
        addOnBool: ["org", "api.access", true],
      } as Record<string, [string, string, unknown]>))
        refused[n] = await attempt(tx, (sp) => grant(sp, type, SUBJECT_ID[type]!, k, v, n === "addOnBool" ? "add_on" : "admin"));
      return { before, after, ended, revoked, refused };
    }));

  it("effective_entitlements per subject type, and the caller's my_entitlements and require_entitlement", () =>
    run("effective", "entitlements.json", async (tx) => {
      await grant(tx, "user", F.AMNA, "cv.pdf_export", true);
      await grant(tx, "org", F.ORG, "contact.credits", 10);
      await grant(tx, "org", F.ORG, "talent.full_profile", true);
      await grant(tx, "university", F.UNI, "uni.plan", "growth");
      await grant(tx, "university", F.UNI, "uni.job_fairs", 1);
      const effective: Record<string, unknown> = {};
      for (const [type, id] of Object.entries(SUBJECT_ID)) effective[type] = await val(tx, OWNER, `select private.effective_entitlements($1::public.billing_subject, $2::uuid)`, [type, id]);
      const mine: Record<string, unknown> = {};
      for (const [type, who] of Object.entries(actorFor)) mine[type] = await one(tx, as(who), `select private.my_entitlements($1)`, [type]);
      mine["orgAal1"] = await one(tx, as(F.RIYA, "aal1"), `select private.my_entitlements('org')`);
      mine["studentAsOrg"] = await one(tx, as(F.AMNA), `select private.my_entitlements('org')`);
      mine["badSubject"] = await one(tx, as(F.AMNA), `select private.my_entitlements('team')`);
      const require: Record<string, unknown> = {};
      for (const [n, [who, k]] of Object.entries({
        studentHas: [F.AMNA, "cv.pdf_export"],
        studentLacks: [F.AMNA, "cv.refresh_on_demand"],
        studentAlias: [F.AMNA, "privacy.viewer_names"],
        unknown: [F.AMNA, "nope.key"],
        orgMetered: [F.RIYA, "contact.credits"],
        orgBool: [F.OMAR, "talent.full_profile"],
        orgLacks: [F.RIYA, "api.access"],
        studentOrgKey: [F.AMNA, "api.access"],
        uniLimit: [F.UMA, "uni.job_fairs"],
        uniLacks: [F.UMA, "uni.hackathons"],
      } as Record<string, [string, string]>))
        require[n] = await one(tx, as(who), `select private.require_entitlement($1)`, [k]);
      return { effective, mine, require };
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: quotas", () => {
  it("consume_quota and release_quota: the plan's allowance, add-on top-ups oldest-ending first, refusals", () =>
    run("consume", "quotas.json", async (tx) => {
      await grant(tx, "org", F.ORG, "contact.credits", 3);
      // Two top-ups: the one ending sooner is spent first.
      await tx.unsafe(
        `insert into public.entitlement_grants (subject_type, subject_id, key, value, source, ends_at) values
           ('org', $1, 'contact.credits', '2', 'add_on', now() + interval '80 days'),
           ('org', $1, 'contact.credits', '4', 'add_on', now() + interval '10 days')`,
        [F.ORG],
      );
      const left = (o: SqlOutcome<unknown>) => o;
      const take: unknown[] = [];
      take.push(left(await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 2)`, [F.ORG])));
      take.push(left(await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 3)`, [F.ORG])));
      const afterFive = await val(tx, OWNER, `select private.quota_status('org', $1::uuid, 'contact.credits')`, [F.ORG]);
      const topups1 = await rows(tx, `select value, consumed, (ends_at < now() + interval '30 days') as sooner from public.entitlement_grants where subject_id = $1 and source = 'add_on' order by ends_at`, [F.ORG]);
      take.push(await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 5)`, [F.ORG]));
      take.push(await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 4)`, [F.ORG]));
      const full = await val(tx, OWNER, `select private.quota_status('org', $1::uuid, 'contact.credits')`, [F.ORG]);
      take.push(await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 1)`, [F.ORG]));
      await val(tx, OWNER, `select private.release_quota('org', $1::uuid, 'contact.credits', 4)`, [F.ORG]);
      const released = await val(tx, OWNER, `select private.quota_status('org', $1::uuid, 'contact.credits')`, [F.ORG]);
      await val(tx, OWNER, `select private.release_quota('org', $1::uuid, 'contact.credits', 3)`, [F.ORG]);
      const topups2 = await rows(tx, `select value, consumed from public.entitlement_grants where subject_id = $1 and source = 'add_on' order by ends_at`, [F.ORG]);
      const refused = {
        notLimit: await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'api.access', 1)`, [F.ORG]),
        wrongSubject: await one(tx, OWNER, `select private.consume_quota('user', $1::uuid, 'contact.credits', 1)`, [F.AMNA]),
        zero: await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 0)`, [F.ORG]),
        tooMany: await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 1001)`, [F.ORG]),
        alias: await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'competitions.create', 1)`, [F.ORG]),
      };
      return { take, afterFive, topups1, full, released, topups2, refused };
    }));

  it("counter periods: billing period, calendar month, quarter, licence year; a new period starts a new counter", () =>
    run("periods", "quotas.json", async (tx) => {
      const pkt = (sql: string) => `(${sql})`;
      const starts: Record<string, unknown> = {
        contactNoSubscription: await val(tx, OWNER, `select private.quota_period_start('org', $1::uuid, 'contact.credits') = date_trunc('month', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'`, [F.ORG]),
        competitionsQuarter: await val(tx, OWNER, `select private.quota_period_start('org', $1::uuid, 'competitions.run') = date_trunc('quarter', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'`, [F.ORG]),
        fairsNoLicence: await val(tx, OWNER, `select private.quota_period_start('university', $1::uuid, 'uni.job_fairs') = date_trunc('year', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'`, [F.UNI]),
        notLimit: await val(tx, OWNER, `select private.quota_period_start('org', $1::uuid, 'api.access') is null`, [F.ORG]),
      };
      void pkt;
      // A licence started 400 days ago: the year rolls on its anniversary.
      await tx.unsafe(
        `insert into public.entitlement_grants (subject_type, subject_id, key, value, source, starts_at, reason) values ('university', $1, 'uni.plan', '"growth"', 'admin', now() - interval '400 days', 'golden licence')`,
        [F.UNI],
      );
      starts["fairsLicenceAnniversary"] = await val(tx, OWNER, `select private.quota_period_start('university', $1::uuid, 'uni.job_fairs') = (now() - interval '400 days') + interval '1 year'`, [F.UNI]);
      // A paid subscription: contact credits follow its period.
      await tx.unsafe(
        `insert into public.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, current_period_start, current_period_end)
         values ('org', $1, 'recruiter_starter_monthly', 'active', 'simulated', false, 'card', now() - interval '5 days', now() + interval '25 days')`,
        [F.ORG],
      );
      starts["contactSubscription"] = await val(tx, OWNER, `select private.quota_period_start('org', $1::uuid, 'contact.credits') = now() - interval '5 days'`, [F.ORG]);
      await grant(tx, "org", F.ORG, "contact.credits", 2);
      // Last period's counter is full; this period's is new.
      await tx.unsafe(`insert into public.usage_counters (subject_type, subject_id, key, period_start, used) values ('org', $1, 'contact.credits', now() - interval '35 days', 2)`, [F.ORG]);
      const take = await one(tx, OWNER, `select private.consume_quota('org', $1::uuid, 'contact.credits', 2)`, [F.ORG]);
      const counters = await rows(tx, `select used, (period_start = now() - interval '5 days') as current from public.usage_counters where subject_id = $1 order by period_start`, [F.ORG]);
      return { starts, take, counters };
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: checkout", () => {
  it("create_checkout: the price and tax from plans and tax_rates, never the client; refusals", () =>
    run("pricing", "checkout.json", async (tx) => {
      const out: Record<string, unknown> = {};
      for (const [n, [subject, plan, currency, gateway]] of Object.entries(F.CHECKOUTS)) out[n] = await checkout(tx, actorFor[subject]!, subject, plan, currency, gateway, n);
      // The same click twice returns the same session.
      out["repeat"] = await checkout(tx, F.AMNA, "user", "student_pro_monthly", "PKR", "simulated", "studentMonthly");
      out["billingMember"] = await checkout(tx, F.OMAR, "org", "recruiter_growth_monthly", "PKR", "simulated", "billingMember");
      out["orgAal1"] = await checkout(tx, F.RIYA, "org", "recruiter_growth_monthly", "PKR", "simulated", "orgAal1x");
      out["shortKey"] = await one(tx, as(F.AMNA), `select private.create_checkout('user', 'student_pro_monthly', 'PKR', 'simulated', 'short')`);
      // No province: tax can't be decided.
      await tx.unsafe(`update public.organizations set province = null where id = $1`, [F.ORG]);
      out["noProvince"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "noProvince");
      out["noProvinceUsd"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "USD", "simulated", "noProvinceUsd");
      await tx.unsafe(`update public.organizations set province = 'Punjab', status = 'pending' where id = $1`, [F.ORG]);
      out["unverified"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "unverified");
      await tx.unsafe(`update public.organizations set status = 'verified' where id = $1`, [F.ORG]);
      // Punjab has no rate entered: a draft reason, no tax line.
      out["noTaxRate"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "noTaxRate");
      out["faculty"] = await checkout(tx, F.UMA, "user", "student_pro_monthly", "PKR", "simulated", "facultyUser");
      return out;
    }));

  it("create_checkout over a current plan: upgrade credit, prepaid renewal, same plan, downgrade", () =>
    run("changes", "checkout.json", async (tx) => {
      await tx.unsafe(
        `insert into public.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end)
         values ('org', $1, 'recruiter_starter_monthly', 'active', 'simulated', false, 'wallet', 'PKR', 15000, now() - interval '20 days', now() + interval '10 days')`,
        [F.ORG],
      );
      const upgrade = await checkout(tx, F.RIYA, "org", "recruiter_growth_monthly", "PKR", "simulated", "upgrade");
      const renew = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "renewPrepaid");
      const yearlySame = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "yearlyUp");
      await tx.unsafe(`update public.subscriptions set current_period_end = now() + interval '20 days' where subject_id = $1`, [F.ORG]);
      const samePlan = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "samePlan");
      await tx.unsafe(`update public.subscriptions set plan_id = 'recruiter_growth_monthly' where subject_id = $1`, [F.ORG]);
      const downgrade = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "downgrade");
      await tx.unsafe(`update public.subscriptions set status = 'past_due', plan_id = 'recruiter_starter_monthly' where subject_id = $1`, [F.ORG]);
      const pastDue = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "pastDue");
      return { upgrade, renew, yearlySame, samePlan, downgrade, pastDue };
    }));

  it("create_add_on_checkout and create_invoice_checkout; checkout_session and cancel_checkout", () =>
    run("addOns", "checkout.json", async (tx) => {
      const job = ok(
        await one(
          tx,
          OWNER,
          `insert into public.job_posts (org_id, title, type, salary_min, salary_max, deadline, description, status, published_at, remote)
           values ($1, 'Golden engineer', 'internship', 50000, 80000, current_date + 30, 'Build the golden ledger, keep the books balanced and the numbers gapless.', 'live', now(), true) returning id::text`,
          [F.ORG],
        ),
      ) as string;
      const addOn = (who: string, kind: string, qty: number | null, j: string | null, currency: string, k: string, gateway = "simulated") =>
        one(tx, as(who), `select private.create_add_on_checkout($1, $2, $3::uuid, $4, $5, $6)`, [kind, qty, j, currency, gateway, F.key(k)]);
      const credits = await addOn(F.RIYA, "contact_credits", 10, null, "PKR", "credits");
      const out: Record<string, unknown> = {
        credits,
        creditsUsd: await addOn(F.OMAR, "contact_credits", 20, null, "USD", "creditsUsd"),
        tooFew: await addOn(F.RIYA, "contact_credits", 4, null, "PKR", "tooFew"),
        tooMany: await addOn(F.RIYA, "contact_credits", 101, null, "PKR", "tooMany"),
        sponsored: await addOn(F.RIYA, "sponsored_post", null, job, "PKR", "sponsored"),
        notLive: await addOn(F.RIYA, "sponsored_post", null, F.UNI, "PKR", "notLive"),
        unknownKind: await addOn(F.RIYA, "billboard", 1, null, "PKR", "unknownKind"),
        student: await addOn(F.AMNA, "contact_credits", 10, null, "PKR", "student"),
        orders: await rows(tx, `select kind, quantity, amount::text, currency, status, live from public.add_on_orders where subject_id = $1 order by created_at, kind, quantity`, [F.ORG]),
      };
      const sid = (ok(credits) as { session_id: string }).session_id;
      out["session"] = await one(tx, as(F.RIYA), `select private.checkout_session($1::uuid)`, [sid]);
      out["sessionOther"] = await one(tx, as(F.AMNA), `select private.checkout_session($1::uuid)`, [sid]);
      out["sessionAal1"] = await one(tx, as(F.OMAR, "aal1"), `select private.checkout_session($1::uuid)`, [sid]);
      out["cancelOther"] = await one(tx, as(F.OMAR), `select private.cancel_checkout($1::uuid)`, [sid]);
      out["cancel"] = await one(tx, as(F.RIYA), `select private.cancel_checkout($1::uuid)`, [sid]);
      out["afterCancel"] = await rows(tx, `select c.status, o.status as order_status from public.checkout_sessions c join public.add_on_orders o on o.id = c.add_on_order_id where c.id = $1`, [sid]);
      // An issued invoice paid through the local gateway.
      const invoice = (await val(
        tx,
        OWNER,
        `select private.issue_invoice('org', $1::uuid, 'invoice', 'hire_fee', private.billing_quote('org', $1::uuid, '[{"description":"Hiring fee","quantity":1,"unit_amount":30000,"amount":30000}]'::jsonb, 'PKR'), false, 'issued', now() + interval '30 days')`,
        [F.ORG],
      )) as string;
      out["invoiceCheckout"] = await one(tx, as(F.RIYA), `select private.create_invoice_checkout('org', $1::uuid, 'simulated', $2)`, [invoice, F.key("invoice")]);
      out["invoiceWrongGateway"] = await one(tx, as(F.RIYA), `select private.create_invoice_checkout('org', $1::uuid, 'paddle', $2)`, [invoice, F.key("invoicePaddle")]);
      out["invoiceOther"] = await one(tx, as(F.UMA), `select private.create_invoice_checkout('university', $1::uuid, 'simulated', $2)`, [invoice, F.key("invoiceUni")]);
      return out;
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: gateway events", () => {
  it("payment.succeeded for a new plan, a duplicate delivery, an amount mismatch, a gateway mismatch", () =>
    run("paid", "events.json", async (tx) => {
      const student = await sessionOf(tx, F.AMNA, "user", "student_pro_monthly", "paid-student");
      const org = await sessionOf(tx, F.RIYA, "org", "recruiter_starter_monthly", "paid-org");
      const first = await pay(tx, student, "pay_golden_student");
      const again = await pay(tx, student, "pay_golden_student");
      const mismatch = await deliver(tx, "simulated", "evt_mismatch", "payment.succeeded", { session_id: org.session_id, payment_id: "pay_golden_short", amount: 1, currency: "PKR", method: "card" });
      const wrongGateway = await deliver(tx, "safepay", "evt_wrong_gw", "payment.succeeded", { session_id: org.session_id, payment_id: "pay_golden_wrong", amount: Number(org.amount), currency: "PKR", method: "card" });
      const orgPaid = await pay(tx, org, "pay_golden_org", { method: "wallet", saved_method_ref: "" });
      const unknownSession = await attempt(tx, (sp) =>
        sp.unsafe(`select private.billing_apply_event((private.record_billing_event('simulated', 'evt_unknown', 'payment.succeeded', '{}', $1::text::jsonb, false) ->> 'id')::bigint)`, [
          JSON.stringify({ session_id: F.UNI, payment_id: "pay_x", amount: 1, currency: "PKR" }),
        ]),
      );
      await apart(tx, "public.notifications");
      await apart(tx, "public.subscriptions");
      return {
        first,
        again,
        mismatch,
        wrongGateway,
        orgPaid,
        unknownSession,
        tasks: await rows(tx, `select kind, subject_type::text, detail - 'event' as detail from public.billing_tasks where subject_id = $1`, [F.ORG]),
        events: await rows(tx, `select gateway, event_id, type, outcome, live, (processed_at is not null) as processed, error from public.billing_webhook_events where event_id like 'evt_%' and received_at = now() order by id`),
        sessions: await rows(tx, `select purpose, status, live from public.checkout_sessions where subject_id = any($1::uuid[]) order by created_at, purpose`, [[F.AMNA, F.ORG]]),
        ...(await state(tx)),
      };
    }));

  it("payment.failed at checkout and at renewal; checkout.cancelled; an upgrade; a trial converting", () =>
    run("failed", "events.json", async (tx) => {
      const s = await sessionOf(tx, F.AMNA, "user", "student_pro_monthly", "failed-student");
      const failedCheckout = await deliver(tx, "simulated", "evt_fail_checkout", "payment.failed", { session_id: s.session_id, reason: "card_declined" });
      const credits = ok(await one(tx, as(F.RIYA), `select private.create_add_on_checkout('contact_credits', 10, null, 'PKR', 'simulated', $1)`, [F.key("cancel-credits")])) as { session_id: string };
      const cancelled = await deliver(tx, "simulated", "evt_cancel", "checkout.cancelled", { session_id: credits.session_id });
      // A paid org renewing on a card: the worker's charge fails.
      const org = await sessionOf(tx, F.RIYA, "org", "recruiter_starter_monthly", "failed-org");
      await pay(tx, org, "pay_golden_org_first");
      const sub = (await val(tx, OWNER, `select id::text from public.subscriptions where subject_id = $1 and status = 'active'`, [F.ORG])) as string;
      await tx.unsafe(`update public.subscriptions set current_period_end = now() - interval '1 minute', current_period_start = now() - interval '30 days' where id = $1`, [sub]);
      const tick = await val(tx, OWNER, `select private.billing_tick()`);
      const renewalFailed = await deliver(tx, "worker", "charge:golden-renew-1", "payment.failed", { subscription_id: sub, gateway: "simulated", reason: "card_declined" });
      const secondFail = await deliver(tx, "worker", "charge:golden-renew-2", "payment.failed", { subscription_id: sub, gateway: "simulated", reason: "card_declined" });
      // The student takes a trial, then pays: the trial converts in place.
      const trial = await one(tx, as(F.BILAL), `select private.start_trial() is not null`);
      const pro = await sessionOf(tx, F.BILAL, "user", "student_pro_yearly", "trial-convert");
      const converted = await pay(tx, pro, "pay_golden_trial");
      // Upgrade: the starter plan ends now, growth starts.
      const up = await sessionOf(tx, F.RIYA, "org", "recruiter_growth_monthly", "failed-upgrade");
      const upgraded = await deliver(tx, "simulated", "evt_up", "payment.succeeded", { session_id: up.session_id, payment_id: "pay_golden_up", amount: Number(up.amount), currency: "PKR", method: "card", saved_method_ref: "pm_up" });
      await apart(tx, "public.notifications");
      await apart(tx, "public.subscriptions");
      await apart(tx, "public.payments");
      return { failedCheckout, cancelled, tick, renewalFailed, secondFail, trial, converted, upgraded, upQuote: up, ...(await state(tx)) };
    }));

  it("a renewal charged by the worker; payment.refunded in part and in full, with credit notes; an add-on paid", () =>
    run("refunds", "events.json", async (tx) => {
      const org = await sessionOf(tx, F.RIYA, "org", "recruiter_starter_monthly", "refund-org");
      await pay(tx, org, "pay_golden_r1");
      const sub = (await val(tx, OWNER, `select id::text from public.subscriptions where subject_id = $1 and status = 'active'`, [F.ORG])) as string;
      await tx.unsafe(`update public.subscriptions set current_period_end = now() - interval '1 minute', current_period_start = now() - interval '30 days' where id = $1`, [sub]);
      await val(tx, OWNER, `select private.billing_tick()`);
      const pending = await rows(tx, `select charge_pending, pending_charge from public.subscriptions where id = $1`, [sub]);
      const renewed = await deliver(tx, "worker", "charge:golden-renew-ok", "payment.succeeded", { subscription_id: sub, gateway: "simulated", payment_id: "pay_golden_r2", amount: 16950, currency: "PKR", method: "card" });
      const partial = await deliver(tx, "simulated", "re_golden_1", "payment.refunded", { payment_id: "pay_golden_r2", amount: 1000, currency: "PKR" });
      const full = await deliver(tx, "simulated", "re_golden_2", "payment.refunded", { payment_id: "pay_golden_r2" });
      const nothing = await deliver(tx, "simulated", "re_golden_3", "payment.refunded", { payment_id: "pay_golden_r2", amount: 5 });
      const credits = ok(await one(tx, as(F.RIYA), `select private.create_add_on_checkout('contact_credits', 10, null, 'PKR', 'simulated', $1)`, [F.key("refund-credits")])) as {
        session_id: string;
        amount: number;
        currency: string;
      };
      const addOnPaid = await pay(tx, credits, "pay_golden_credits");
      const addOnRefund = await deliver(tx, "simulated", "re_golden_4", "payment.refunded", { payment_id: "pay_golden_credits" });
      const unknown = await attempt(tx, (sp) => sp.unsafe(`select private.billing_apply_event((private.record_billing_event('simulated', 're_golden_x', 'payment.refunded', '{}', '{"payment_id":"nope"}', false) ->> 'id')::bigint)`));
      await apart(tx, "public.notifications");
      await apart(tx, "public.payments");
      return { pending, renewed, partial, full, nothing, addOnPaid, addOnRefund, unknown, ...(await state(tx)) };
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: billing_tick", () => {
  it("trials, ended periods (cancel, prepaid, card, wallet), grace, retries, licences, reminders, abandoned checkouts", () =>
    run("tick", "tick.json", async (tx) => {
      ok(await one(tx, as(F.AMNA), `select private.start_trial()`));
      await tx.unsafe(`update public.subscriptions set trial_ends_at = now() - interval '1 minute' where subject_id = $1`, [F.AMNA]);
      // Bilal: an active wallet plan with 2 days left (a reminder), Riya's org: a card plan ending (a charge queued).
      await tx.unsafe(
        `insert into public.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end) values
           ('user', $1, 'student_pro_monthly', 'active', 'simulated', false, 'wallet', 'PKR', 399, now() - interval '28 days', now() + interval '2 days'),
           ('org', $2, 'recruiter_starter_monthly', 'active', 'simulated', false, 'card', 'PKR', 15000, now() - interval '31 days', now() - interval '1 hour')`,
        [F.BILAL, F.ORG],
      );
      await tx.unsafe(`update public.subscriptions set saved_method_ref = 'pm_golden' where subject_id = $1`, [F.ORG]);
      // The university: a licence whose invoice is long overdue.
      await tx.unsafe(
        `insert into public.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end)
         values ('university', $1, 'uni_basic_yearly', 'active', 'manual', false, 'bank_transfer', 'PKR', 300000, now() - interval '60 days', now() + interval '300 days')`,
        [F.UNI],
      );
      await val(
        tx,
        OWNER,
        `select private.issue_invoice('university', $1::uuid, 'invoice', 'licence', private.billing_quote('university', $1::uuid, '[{"description":"Basic licence","quantity":1,"unit_amount":300000,"amount":300000}]'::jsonb, 'PKR'), false, 'issued', now() - interval '20 days')`,
        [F.UNI],
      );
      for (const s of [F.AMNA, F.BILAL, F.ORG, F.UNI]) await tx.unsafe(`select private.sync_plan_grants(id) from public.subscriptions where subject_id = $1`, [s]);
      const open = ok(await checkout(tx, F.AMNA, "user", "student_pro_yearly", "PKR", "simulated", "abandoned")) as { session_id: string };
      await tx.unsafe(`update public.checkout_sessions set expires_at = now() - interval '1 minute' where id = $1`, [open.session_id]);
      const first = await val(tx, OWNER, `select private.billing_tick()`);
      const second = await val(tx, OWNER, `select private.billing_tick()`);
      const queued = await rows(tx, `select message - 'idempotency_key' - 'subscription_id' as job from pgmq.q_billing_jobs where message->>'subscription_id' in (select id::text from public.subscriptions where subject_id = $1)`, [F.ORG]);
      // The charge fails: past due with retries, then the grace period ends.
      const sub = (await val(tx, OWNER, `select id::text from public.subscriptions where subject_id = $1`, [F.ORG])) as string;
      await deliver(tx, "worker", "charge:golden-tick-1", "payment.failed", { subscription_id: sub, gateway: "simulated", reason: "card_declined" });
      await tx.unsafe(`update public.subscriptions set next_retry_at = now() - interval '1 minute' where id = $1`, [sub]);
      const retry = await val(tx, OWNER, `select private.billing_tick()`);
      await deliver(tx, "worker", "charge:golden-tick-2", "payment.failed", { subscription_id: sub, gateway: "simulated", reason: "card_declined" });
      await tx.unsafe(`update public.subscriptions set grace_ends_at = now() - interval '1 minute' where id = $1`, [sub]);
      const grace = await val(tx, OWNER, `select private.billing_tick()`);
      await apart(tx, "public.notifications");
      return {
        first,
        second,
        queued,
        retry,
        grace,
        reminders: await rows(tx, `select kind from public.billing_reminders r join public.subscriptions s on s.id = r.subscription_id where s.subject_id = $1`, [F.BILAL]),
        session: await rows(tx, `select status from public.checkout_sessions where id = $1`, [open.session_id]),
        ...(await state(tx)),
      };
    }));

  it("cancel at period end, a paid next period, a manual licence renewing on its invoice, hiring fees overdue", () =>
    run("rolls", "tick.json", async (tx) => {
      await tx.unsafe(
        `insert into public.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end, cancel_at_period_end, next_period_paid) values
           ('user', $1, 'student_pro_monthly', 'active', 'simulated', false, 'wallet', 'PKR', 399, now() - interval '31 days', now() - interval '1 minute', true, false),
           ('user', $2, 'student_pro_monthly', 'active', 'simulated', false, 'wallet', 'PKR', 399, now() - interval '31 days', now() - interval '1 minute', false, true)`,
        [F.AMNA, F.BILAL],
      );
      await tx.unsafe(
        `insert into public.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end, next_plan_id)
         values ('university', $1, 'uni_basic_yearly', 'active', 'manual', false, 'bank_transfer', 'PKR', 300000, now() - interval '366 days', now() - interval '1 minute', 'uni_growth_yearly')`,
        [F.UNI],
      );
      const renewal = (await val(
        tx,
        OWNER,
        `select private.issue_invoice('university', $1::uuid, 'invoice', 'licence', private.billing_quote('university', $1::uuid, '[{"description":"Growth licence","quantity":1,"unit_amount":900000,"amount":900000}]'::jsonb, 'PKR'), false, 'issued', now() + interval '30 days')`,
        [F.UNI],
      )) as string;
      await tx.unsafe(`update public.subscriptions set renewal_invoice_id = $2 where subject_id = $1`, [F.UNI, renewal]);
      for (const s of [F.AMNA, F.BILAL, F.UNI]) await tx.unsafe(`select private.sync_plan_grants(id) from public.subscriptions where subject_id = $1`, [s]);
      // A hiring fee past due.
      await tx.unsafe(`insert into public.hires (org_id, job_type, kind, student_id, hired_by) values ($1, 'full_time', 'full_time', $2, $3)`, [F.ORG, F.AMNA, F.RIYA]);
      await tx.unsafe(`update public.hire_fees set due_at = now() - interval '1 day' where org_id = $1`, [F.ORG]);
      const tick = await val(tx, OWNER, `select private.billing_tick()`);
      const contact = await one(tx, OWNER, `select private.consume_quota($1::uuid, 'contact.credits', 1)`, [F.ORG]);
      await apart(tx, "public.notifications");
      await apart(tx, "public.subscriptions");
      return { tick, contact, fees: await rows(tx, `select kind, amount::text, status, (overdue_notified_at is not null) as notified from public.hire_fees where org_id = $1`, [F.ORG]), ...(await state(tx)) };
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: invoices", () => {
  it("numbering: TEST and SKL series and their credit notes, gapless per series and year", () =>
    run("numbering", "invoices.json", async (tx) => {
      const numberOf = async (id: unknown) => val(tx, OWNER, `select number from public.invoices where id = $1::uuid`, [id]);
      const issue = async (live: boolean) =>
        numberOf(
          await val(
            tx,
            OWNER,
            `select private.issue_invoice('org', $1::uuid, 'invoice', 'hire_fee', private.billing_quote('org', $1::uuid, '[{"description":"Line","quantity":1,"unit_amount":1000,"amount":1000}]'::jsonb, 'PKR'), $2, 'issued')`,
            [F.ORG, live],
          ),
        );
      const numbers: unknown[] = [];
      numbers.push(await issue(false));
      numbers.push(await issue(false));
      numbers.push(await issue(true));
      const first = (await val(tx, OWNER, `select id::text from public.invoices where subject_id = $1 order by number limit 1`, [F.ORG])) as string;
      numbers.push(
        await numberOf(
          await val(
            tx,
            OWNER,
            `select private.issue_invoice('org', $1::uuid, 'credit_note', 'refund', '{"lines":[],"subtotal":-1000,"tax_lines":[],"tax_total":0,"total":-1000,"currency":"PKR","draft_reasons":[]}'::jsonb, false, 'issued', null, null, null, $2::uuid)`,
            [F.ORG, first],
          ),
        ),
      );
      numbers.push(await issue(true));
      const refusals = {
        change: await attempt(tx, (sp) => sp.unsafe(`update public.invoices set total = 1 where id = $1`, [first])),
        delete: await attempt(tx, (sp) => sp.unsafe(`delete from public.invoices where id = $1`, [first])),
        statusOnly: await attempt(tx, (sp) => sp.unsafe(`update public.invoices set status = 'void', voided_at = now(), void_reason = 'golden' where id = $1 returning status`, [first])),
        creditWithoutTarget: await attempt(tx, (sp) =>
          sp.unsafe(`select private.issue_invoice('org', $1::uuid, 'credit_note', 'refund', '{"lines":[],"subtotal":-1,"tax_lines":[],"tax_total":0,"total":-1,"currency":"PKR","draft_reasons":[]}'::jsonb, false, 'issued')`, [F.ORG]),
        ),
      };
      // Company details filled: a live document loses its draft reasons.
      await tx.unsafe(
        `insert into public.platform_config (key, version, value, reason) select 'billing.company', max(version) + 1, '{"legal_name":"Skilient Golden (Pvt) Ltd","trading_name":"Skilient","ntn":"1234567-8","strn":"32-77-1234-567-89","address":"1 Golden Road, Karachi","email":"","phone":"","bank":{}}', 'golden' from public.platform_config where key = 'billing.company'`,
      );
      numbers.push(await issue(true));
      return { numbers, refusals, invoices: (await state(tx)).invoices };
    }));

  it("hiring fees from a recorded hire: invoiced, waived by the plan, and the document", () =>
    run("hireFees", "invoices.json", async (tx) => {
      await tx.unsafe(`insert into public.hires (org_id, job_type, kind, student_id, hired_by) values ($1, 'internship', 'intern', $2, $3)`, [F.ORG, F.AMNA, F.RIYA]);
      await grant(tx, "org", F.ORG, "hire_fee.waived", true);
      await tx.unsafe(`insert into public.hires (org_id, job_type, kind, student_id, hired_by) values ($1, 'full_time', 'full_time', $2, $3)`, [F.ORG, F.BILAL, F.RIYA]);
      const fees = await rows(tx, `select f.kind, f.amount::text, f.status, f.resolution_reason, (f.invoice_id is not null) as invoiced, (f.due_at is not null) as due, h.fee_status from public.hire_fees f join public.hires h on h.id = f.hire_id where f.org_id = $1 order by f.created_at, f.kind`, [F.ORG]);
      const invoice = (await val(tx, OWNER, `select invoice_id::text from public.hire_fees where org_id = $1 and status = 'invoiced'`, [F.ORG])) as string;
      const fee = (await val(tx, OWNER, `select id::text from public.hire_fees where invoice_id = $1`, [invoice])) as string;
      await apart(tx, "public.notifications");
      return {
        fees,
        document: await one(tx, as(F.RIYA), `select private.invoice_document($1::uuid)`, [invoice]),
        documentBilling: await one(tx, as(F.OMAR), `select private.invoice_document($1::uuid) ->> 'number'`, [invoice]),
        documentStaff: await one(tx, as(F.SARA), `select private.invoice_document($1::uuid) ->> 'number'`, [invoice]),
        documentStudent: await one(tx, as(F.AMNA), `select private.invoice_document($1::uuid)`, [invoice]),
        documentAal1: await one(tx, as(F.RIYA, "aal1"), `select private.invoice_document($1::uuid)`, [invoice]),
        dispute: {
          short: await one(tx, as(F.RIYA), `select private.dispute_hire_fee($1::uuid, 'candidate_withdrew', 'short')`, [fee]),
          kind: await one(tx, as(F.RIYA), `select private.dispute_hire_fee($1::uuid, 'other', 'The candidate never started.')`, [fee]),
          student: await one(tx, as(F.AMNA), `select private.dispute_hire_fee($1::uuid, 'candidate_withdrew', 'The candidate never started.')`, [fee]),
          ok: await one(tx, as(F.OMAR), `select private.dispute_hire_fee($1::uuid, 'candidate_withdrew', 'The candidate never started.')`, [fee]),
          again: await one(tx, as(F.RIYA), `select private.dispute_hire_fee($1::uuid, 'candidate_withdrew', 'The candidate never started.')`, [fee]),
        },
        ...(await state(tx)),
      };
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: staff", () => {
  const audit = async (tx: Tx) =>
    (await spread(tx),
    rows(tx, `select action, target_type, reason, before, after from public.ops_audit_log where staff_id = any($1::uuid[]) and created_at > now() - interval '1 hour' and created_at <= now() order by created_at`, [[F.SARA, F.SAMI]]));

  it("ops grants, revokes, quota overrides, comp plans and ending them, with audit rows; refusals", () =>
    run("grants", "ops.json", async (tx) => {
      const ends = `now() + interval '90 days'`;
      const g = await one(tx, as(F.SARA), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', ${ends}, 'Launch partner') is not null`, [F.ORG]);
      const refusals = {
        notStaff: await one(tx, as(F.AMNA), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', ${ends}, 'Launch partner')`, [F.ORG]),
        aal1: await one(tx, as(F.SARA, "aal1"), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', ${ends}, 'Launch partner')`, [F.ORG]),
        noExpiry: await one(tx, as(F.SARA), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', null, 'Launch partner')`, [F.ORG]),
        tooLong: await one(tx, as(F.SARA), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', now() + interval '4 years', 'Launch partner')`, [F.ORG]),
        wrongKey: await one(tx, as(F.SARA), `select private.ops_grant('user', $1::uuid, 'api.access', 'true', ${ends}, 'Launch partner')`, [F.AMNA]),
        noReason: await one(tx, as(F.SARA), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', ${ends}, 'x')`, [F.ORG]),
        unknownSubject: await one(tx, as(F.SARA), `select private.ops_grant('org', $1::uuid, 'api.access', 'true', ${ends}, 'Launch partner')`, [F.UNI]),
        badValue: await one(tx, as(F.SARA), `select private.ops_grant('org', $1::uuid, 'org.seats', '"many"', ${ends}, 'Launch partner')`, [F.ORG]),
      };
      const grantId = (await val(tx, OWNER, `select id::text from public.entitlement_grants where subject_id = $1 and key = 'api.access'`, [F.ORG])) as string;
      const revoke = await one(tx, as(F.SARA), `select private.ops_revoke_grant($1::uuid, 'Partner ended')`, [grantId]);
      const revokeAgain = await one(tx, as(F.SARA), `select private.ops_revoke_grant($1::uuid, 'Partner ended')`, [grantId]);
      await grant(tx, "org", F.ORG, "contact.credits", 25);
      const override = await one(tx, as(F.SARA), `select private.ops_quota_override('org', $1::uuid, 'contact.credits', 7, 'Goodwill reset')`, [F.ORG]);
      const overrideBool = await one(tx, as(F.SARA), `select private.ops_quota_override('org', $1::uuid, 'api.access', 7, 'Goodwill reset')`, [F.ORG]);
      const comp = await one(tx, as(F.SARA), `select private.ops_comp_plan('org', $1::uuid, 'recruiter_growth_yearly', 6, 'Launch partner', 'PO-1') is not null`, [F.ORG]);
      const compAgain = await one(tx, as(F.SARA), `select private.ops_comp_plan('org', $1::uuid, 'recruiter_growth_yearly', 6, 'Launch partner')`, [F.ORG]);
      const compBadPlan = await one(tx, as(F.SARA), `select private.ops_comp_plan('user', $1::uuid, 'recruiter_growth_yearly', 6, 'Launch partner')`, [F.AMNA]);
      const compMonths = await one(tx, as(F.SARA), `select private.ops_comp_plan('user', $1::uuid, 'student_pro_monthly', 37, 'Launch partner')`, [F.AMNA]);
      ok(await one(tx, as(F.BILAL), `select private.start_trial()`));
      const compOverTrial = await one(tx, as(F.SARA), `select private.ops_comp_plan('user', $1::uuid, 'student_pro_monthly', 2, 'Moving to a comp plan') is not null`, [F.BILAL]);
      const sub = (await val(tx, OWNER, `select id::text from public.subscriptions where subject_id = $1 and status = 'active'`, [F.ORG])) as string;
      const end = await one(tx, as(F.SARA), `select private.ops_end_subscription($1::uuid, 'Contract ended')`, [sub]);
      const endAgain = await one(tx, as(F.SARA), `select private.ops_end_subscription($1::uuid, 'Contract ended')`, [sub]);
      await apart(tx, "public.subscriptions");
      return {
        g,
        refusals,
        revoke,
        revokeAgain,
        override,
        overrideBool,
        counters: await rows(tx, `select key, used from public.usage_counters where subject_id = $1`, [F.ORG]),
        comp,
        compAgain,
        compBadPlan,
        compMonths,
        compOverTrial,
        end,
        endAgain,
        audit: await audit(tx),
        ...(await state(tx)),
      };
    }));

  it("licences, voiding, marking paid, refunds, hiring-fee resolution, tax rates, tasks", () =>
    run("money", "ops.json", async (tx) => {
      ok(await one(tx, as(F.UMA), `select private.request_licence('growth', 'For our careers office')`));
      const tasksBefore = await one(tx, as(F.SARA), `select private.ops_billing_tasks()`);
      const licence = await one(tx, as(F.SARA), `select private.ops_issue_licence($1::uuid, 'growth', null, 'PO-77', 'Signed contract') is not null`, [F.UNI]);
      const licenceAgain = await one(tx, as(F.SARA), `select private.ops_issue_licence($1::uuid, 'growth', null, 'PO-78', 'Signed contract')`, [F.UNI]);
      const licenceNoPo = await one(tx, as(F.SARA), `select private.ops_issue_licence($1::uuid, 'growth', null, '', 'Signed contract')`, [F.UNI]);
      const licenceLevel = await one(tx, as(F.SARA), `select private.ops_issue_licence($1::uuid, 'gold', null, 'PO-1', 'Signed contract')`, [F.UNI]);
      const invoice = (await val(tx, OWNER, `select id::text from public.invoices where subject_id = $1 and purpose = 'licence'`, [F.UNI])) as string;
      const paid = await one(tx, as(F.SARA), `select private.ops_mark_invoice_paid($1::uuid, 'HBL-2026-0001', 'Transfer arrived')`, [invoice]);
      const paidAgain = await one(tx, as(F.SARA), `select private.ops_mark_invoice_paid($1::uuid, 'HBL-2026-0001', 'Transfer arrived')`, [invoice]);
      const payment = (await val(tx, OWNER, `select id::text from public.payments where subject_id = $1`, [F.UNI])) as string;
      const refundTooMuch = await one(tx, as(F.SARA), `select private.ops_refund($1::uuid, 1000000, 'Goodwill')`, [payment]);
      const refund = await one(tx, as(F.SARA), `select private.ops_refund($1::uuid, 100000, 'Goodwill')`, [payment]);
      const refundEvent = await rows(tx, `select gateway, type, event - 'payment_id' as event from public.billing_webhook_events where gateway = 'worker' and received_at = now()`);
      const applied = await val(tx, OWNER, `select private.billing_apply_event(id) from public.billing_webhook_events where gateway = 'worker' and received_at = now()`);
      // A hiring fee disputed, then resolved (void), and another voided.
      await tx.unsafe(`insert into public.hires (org_id, job_type, kind, student_id, hired_by) values ($1, 'internship', 'intern', $2, $3)`, [F.ORG, F.AMNA, F.RIYA]);
      const fee = (await val(tx, OWNER, `select id::text from public.hire_fees where org_id = $1`, [F.ORG])) as string;
      ok(await one(tx, as(F.RIYA), `select private.dispute_hire_fee($1::uuid, 'marked_in_error', 'We marked the wrong applicant.')`, [fee]));
      const tasks = await one(tx, as(F.SARA), `select private.ops_billing_tasks()`);
      const resolveBad = await one(tx, as(F.SARA), `select private.ops_resolve_hire_fee($1::uuid, 'refunded', 'Agreed')`, [fee]);
      const resolve = await one(tx, as(F.SARA), `select private.ops_resolve_hire_fee($1::uuid, 'void', 'Agreed, marked in error')`, [fee]);
      await tx.unsafe(`insert into public.hires (org_id, job_type, kind, student_id, hired_by) values ($1, 'full_time', 'full_time', $2, $3)`, [F.ORG, F.BILAL, F.RIYA]);
      const second = (await val(tx, OWNER, `select invoice_id::text from public.hire_fees where org_id = $1 and status = 'invoiced'`, [F.ORG])) as string;
      const voided = await one(tx, as(F.SARA), `select private.ops_void_invoice($1::uuid, 'Issued in error')`, [second]);
      const voidPaid = await one(tx, as(F.SARA), `select private.ops_void_invoice($1::uuid, 'Issued in error')`, [invoice]);
      const tax = await one(tx, as(F.SARA), `select private.ops_set_tax_rate('Punjab', 'Punjab sales tax on services', 0.16, (now() at time zone 'Asia/Karachi')::date, 'Accountant advice') is not null`);
      const taxBad = await one(tx, as(F.SARA), `select private.ops_set_tax_rate('Punjab', 'Punjab sales tax on services', 0.6, (now() at time zone 'Asia/Karachi')::date, 'Accountant advice')`);
      const taxOld = await one(tx, as(F.SARA), `select private.ops_set_tax_rate('Punjab', 'Punjab sales tax on services', 0.1, (now() at time zone 'Asia/Karachi')::date - 60, 'Accountant advice')`);
      const task = (await val(tx, OWNER, `select id::text from public.billing_tasks where subject_id = $1`, [F.UNI])) as string | null;
      const closeAgain = task ? await one(tx, as(F.SARA), `select private.ops_close_task($1::uuid, 'Done')`, [task]) : null;
      const sub = (await val(tx, OWNER, `select id::text from public.subscriptions where subject_id = $1`, [F.UNI])) as string;
      const simulateLive = await one(tx, as(F.SARA), `select private.ops_simulate($1::uuid, 'fail_next', 'Testing')`, [sub]);
      await apart(tx, "public.notifications");
      return {
        tasksBefore,
        licence,
        licenceAgain,
        licenceNoPo,
        licenceLevel,
        paid,
        paidAgain,
        refundTooMuch,
        refund,
        refundEvent,
        applied,
        tasks,
        resolveBad,
        resolve,
        voided,
        voidPaid,
        tax,
        taxBad,
        taxOld,
        closeAgain,
        simulateLive,
        fees: await rows(tx, `select kind, status, resolution_reason, dispute_kind from public.hire_fees where org_id = $1 order by created_at, kind`, [F.ORG]),
        audit: await audit(tx),
        ...(await state(tx)),
      };
    }));

  it("simulate on test subscriptions; the subject view; plans and prices with history (super admin)", () =>
    run("tools", "ops.json", async (tx) => {
      const s = await sessionOf(tx, F.RIYA, "org", "recruiter_starter_monthly", "tools-org");
      await pay(tx, s, "pay_golden_tools");
      const sub = (await val(tx, OWNER, `select id::text from public.subscriptions where subject_id = $1 and status = 'active'`, [F.ORG])) as string;
      const failNext = await one(tx, as(F.SARA), `select private.ops_simulate($1::uuid, 'fail_next', 'Testing renewals')`, [sub]);
      const renewNow = await one(tx, as(F.SARA), `select private.ops_simulate($1::uuid, 'renew_now', 'Testing renewals')`, [sub]);
      const job = await rows(tx, `select message->>'simulate_fail' as simulate_fail, message->>'kind' as kind from pgmq.q_billing_jobs where message->>'subscription_id' = $1`, [sub]);
      const endGraceActive = await one(tx, as(F.SARA), `select private.ops_simulate($1::uuid, 'end_grace', 'Testing renewals')`, [sub]);
      const unknownAction = await one(tx, as(F.SARA), `select private.ops_simulate($1::uuid, 'explode', 'Testing renewals')`, [sub]);
      await spread(tx);
      const subject = await one(tx, as(F.SARA), `select private.ops_billing_subject('org', $1::uuid)`, [F.ORG]);
      const subjectMissing = await one(tx, as(F.SARA), `select private.ops_billing_subject('org', $1::uuid)`, [F.UNI]);
      const search = await one(tx, as(F.SARA), `select private.ops_billing_search('Kestrel Pay')`);
      const searchStudent = await one(tx, as(F.SARA), `select private.ops_billing_search('bg_amna')`);
      const searchShort = await one(tx, as(F.SARA), `select private.ops_billing_search('k')`);
      const plans = await one(tx, as(F.SARA), `select jsonb_agg(p - 'changes') from jsonb_array_elements(private.ops_plans()) p`);
      const priceNotSuper = await one(tx, as(F.SARA), `select private.ops_set_plan_price('student_pro_monthly', 449, null, 'New price')`);
      const price = await one(tx, as(F.SAMI), `select private.ops_set_plan_price('student_pro_monthly', 449, null, 'New price')`);
      const priceSame = await one(tx, as(F.SAMI), `select private.ops_set_plan_price('student_pro_monthly', 449, null, 'New price')`);
      const priceCurrency = await one(tx, as(F.SAMI), `select private.ops_set_plan_price('student_pro_monthly', 449, 2, 'New price')`);
      const priceComp = await one(tx, as(F.SAMI), `select private.ops_set_plan_price('recruiter_enterprise_yearly', 1, null, 'New price')`);
      const priceZero = await one(tx, as(F.SAMI), `select private.ops_set_plan_price('student_pro_monthly', 0, null, 'New price')`);
      const priceUnknown = await one(tx, as(F.SAMI), `select private.ops_set_plan_price('nope_plan', 1, null, 'New price')`);
      const history = await one(tx, as(F.SARA), `select jsonb_agg(h - 'at') from jsonb_array_elements(private.ops_plan_history('student_pro_monthly')) h where h ->> 'staff_name' = $1`, [F.NAME[F.SAMI]]);
      const newPrice = await checkout(tx, F.AMNA, "user", "student_pro_monthly", "PKR", "simulated", "after-price");
      const mayStudent = await one(tx, as(F.AMNA), `select private.may_use_simulated()`);
      const mayStaff = await one(tx, as(F.SARA), `select private.may_use_simulated()`);
      return { failNext, renewNow, job, endGraceActive, unknownAction, subject, subjectMissing, search, searchStudent, searchShort, plans, priceNotSuper, price, priceSame, priceCurrency, priceComp, priceZero, priceUnknown, history, newPrice, mayStudent, mayStaff, audit: await audit(tx) };
    }));
});

// ===========================================================================================================
describe.skipIf(!DB)("billing goldens on the current stack: accounts", () => {
  it("start_trial, schedule_plan_change, cancel_subscription and resuming, billing_overview", () =>
    run("plans", "account.json", async (tx) => {
      const trial = await one(tx, as(F.AMNA), `select private.start_trial() is not null`);
      const trialAgain = await one(tx, as(F.AMNA), `select private.start_trial()`);
      const trialRecruiter = await one(tx, as(F.RIYA), `select private.start_trial()`);
      const overviewTrial = await one(tx, as(F.AMNA), `select private.billing_overview('user') - 'subject_id'`);
      const cancelTrial = await one(tx, as(F.AMNA), `select private.cancel_subscription('user', false)`);
      const trialOver = await one(tx, as(F.AMNA), `select private.start_trial()`);
      const s = await sessionOf(tx, F.RIYA, "org", "recruiter_growth_monthly", "plans-org");
      await pay(tx, s, "pay_golden_plans");
      const change = {
        upgrade: await one(tx, as(F.RIYA), `select private.schedule_plan_change('org', 'recruiter_growth_yearly')`),
        downgrade: await one(tx, as(F.RIYA), `select private.schedule_plan_change('org', 'recruiter_starter_monthly')`),
        same: await one(tx, as(F.OMAR), `select private.schedule_plan_change('org', 'recruiter_growth_monthly')`),
        free: await one(tx, as(F.RIYA), `select private.schedule_plan_change('org', 'free')`),
        unknown: await one(tx, as(F.RIYA), `select private.schedule_plan_change('org', 'student_pro_monthly')`),
        none: await one(tx, as(F.BILAL), `select private.schedule_plan_change('user', 'student_pro_yearly')`),
      };
      const resume = await one(tx, as(F.RIYA), `select private.cancel_subscription('org', true)`);
      const cancel = await one(tx, as(F.OMAR), `select private.cancel_subscription('org', false)`);
      const cancelNone = await one(tx, as(F.BILAL), `select private.cancel_subscription('user', false)`);
      const overviewOrg = await one(tx, as(F.RIYA), `select private.billing_overview('org') - 'subject_id' - 'members' - 'live_jobs' - 'paused_posts'`);
      const overviewUni = await one(tx, as(F.UMA), `select private.billing_overview('university') - 'subject_id'`);
      const overviewStudentAsOrg = await one(tx, as(F.AMNA), `select private.billing_overview('org')`);
      await apart(tx, "public.notifications");
      await apart(tx, "public.subscriptions");
      return { trial, trialAgain, trialRecruiter, overviewTrial, cancelTrial, trialOver, change, resume, cancel, cancelNone, overviewOrg, overviewUni, overviewStudentAsOrg, ...(await state(tx)) };
    }));

  it("save_billing_details, request_licence, sponsorship_sync", () =>
    run("details", "account.json", async (tx) => {
      const details = {
        org: await one(tx, as(F.OMAR), `select private.save_billing_details('org', '{"province":"Punjab","ntn":"7654321-0","address":"2 Golden Street, Lahore"}')`),
        badProvince: await one(tx, as(F.RIYA), `select private.save_billing_details('org', '{"province":"Mars"}')`),
        uni: await one(tx, as(F.UMA), `select private.save_billing_details('university', '{"ntn":"1112223-4","address":"Golden Campus, Karachi"}')`),
        student: await one(tx, as(F.AMNA), `select private.save_billing_details('user', '{}')`),
        saved: await rows(tx, `select province, billing_ntn, billing_address from public.organizations where id = $1 union all select province, billing_ntn, billing_address from public.universities where id = $2`, [F.ORG, F.UNI]),
      };
      const licence = {
        badLevel: await one(tx, as(F.UMA), `select private.request_licence('gold', null)`),
        long: await one(tx, as(F.UMA), `select private.request_licence('basic', repeat('x', 1001))`),
        ok: await one(tx, as(F.UMA), `select private.request_licence('campus', '  For all students  ')`),
        notOwner: await one(tx, as(F.RIYA), `select private.request_licence('campus', null)`),
        tasks: await rows(tx, `select kind, subject_type::text, detail - 'by' as detail from public.billing_tasks where subject_id = $1`, [F.UNI]),
      };
      // Campus sponsors everyone; Growth only the final year.
      await grant(tx, "university", F.UNI, "uni.plan", "growth");
      await grant(tx, "university", F.UNI, "uni.sponsored_pro", "final_year");
      const growth = await val(tx, OWNER, `select private.sponsorship_sync()`);
      const sponsoredGrowth = await rows(tx, `select subject_id::text, count(*)::int as grants, bool_and(ends_at is null) as open from public.entitlement_grants where source = 'sponsorship' and source_id = $1 group by subject_id order by subject_id`, [F.UNI]);
      const again = await val(tx, OWNER, `select private.sponsorship_sync()`);
      await tx.unsafe(`update public.entitlement_grants set revoked_at = now(), revoked_reason = 'golden downgrade' where subject_id = $1 and key = 'uni.sponsored_pro'`, [F.UNI]);
      const ending = await val(tx, OWNER, `select private.sponsorship_sync()`);
      const endsAt = await val(tx, OWNER, `select bool_and(ends_at = private.sponsorship_end_date()) from public.entitlement_grants where source = 'sponsorship' and source_id = $1`, [F.UNI]);
      await grant(tx, "university", F.UNI, "uni.sponsored_pro", "all");
      const restored = await val(tx, OWNER, `select private.sponsorship_sync()`);
      const sponsoredAll = await rows(tx, `select subject_id::text, bool_and(ends_at is null) as open from public.entitlement_grants where source = 'sponsorship' and source_id = $1 and revoked_at is null group by subject_id order by subject_id`, [F.UNI]);
      const overview = await one(tx, as(F.BILAL), `select private.billing_overview('user') -> 'sponsored'`);
      const endDate = await val(tx, OWNER, `select to_char(private.sponsorship_end_date() at time zone 'Asia/Karachi', 'DD') || ':' || (private.sponsorship_end_date() > now() + interval '30 days')::text`);
      await apart(tx, "public.notifications");
      return { details, licence, growth, sponsoredGrowth, again, ending, endsAt, restored, sponsoredAll, overview, endDate, notices: (await state(tx)).notices };
    }));
});
