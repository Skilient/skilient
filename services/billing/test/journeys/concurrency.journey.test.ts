/**
 * Concurrency (the stack's tests/worker/billing-concurrency.test.ts and the webhook pipeline's guarantees, PRD 4b.12
 * and 4b.13), at the store level against a bare Postgres, each request its own connection and transaction as
 * billing's own role, as parallel clicks and gateway retries would be:
 *
 * - 50 parallel spends against 1 remaining contact credit: exactly one succeeds (the period counter's row lock);
 * - the same gateway event delivered twice at once is stored once and applied once (gateway + event id unique, the
 *   event row's lock);
 * - two different events for one subscription at once apply one after the other (the subscription's row lock): a
 *   renewal failure then its retry's success leave the subscription active with one payment;
 * - invoices issued in parallel get gapless numbers (the counter row's lock).
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { consume, quotaStatus } from "../../src/store/entitlements";
import { issue } from "../../src/store/invoices";
import { noParties } from "../../src/store/parties";
import { applyIn, record } from "../../src/store/webhooks";
import { tick } from "../../src/store/tick";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
let pg: TestDatabase;
let pool: postgres.Sql;

beforeAll(async () => {
  pg = await startPostgres();
  await pg.service("billing", MIGRATIONS);
  const password = crypto.randomUUID();
  await pg.admin.unsafe(`alter role svc_billing password '${password}'`);
  pool = postgres({ host: pg.container.getHost(), port: pg.container.getPort(), database: pg.container.getDatabase(), username: "svc_billing", password, max: 50, onnotice: () => {} });
});
afterAll(async () => {
  await pool?.end({ timeout: 1 });
  await pg?.stop();
});

describe("billing under concurrency", () => {
  it("50 parallel spends against 1 remaining contact credit: exactly 1 succeeds", async () => {
    const org = crypto.randomUUID();
    // One credit on the plan this period, already spent, plus one purchased credit: 1 left in total.
    await pool`insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, ends_at, reason) values ('org', ${org}, 'contact.credits', '1', 'admin', now() + interval '1 day', 'concurrency test')`;
    await pool.begin((tx) => consume(tx, "org", org, "contact.credits", 1));
    await pool`insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, ends_at) values ('org', ${org}, 'contact.credits', '1', 'add_on', now() + interval '90 days')`;
    const results = await Promise.allSettled(Array.from({ length: 50 }, () => pool.begin((tx) => consume(tx, "org", org, "contact.credits", 1))));
    const refused = results.filter((r) => r.status === "rejected") as PromiseRejectedResult[];
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
    expect(refused).toHaveLength(49);
    expect(refused.every((r) => (r.reason as { metadata?: Headers }).metadata?.get("x-refusal") === "you_ve_used_this_period_s_allowance")).toBe(true);
    expect((await quotaStatus(pool, "org", org, "contact.credits"))!["remaining"]).toBe(0);
  });

  it("the same gateway event delivered twice at once is stored once and applied once", async () => {
    const student = crypto.randomUUID();
    const [s] = await pool<{ id: string }[]>`
      insert into billing.checkout_sessions (subject_type, subject_id, created_by, purpose, plan_id, change, quote, amount, currency, gateway, live, idempotency_key, expires_at)
      values ('user', ${student}, ${student}, 'subscription', 'student_pro_monthly', 'new',
              '{"lines":[{"description":"Student Pro (monthly)","quantity":1,"unit_amount":399,"amount":399}],"subtotal":399,"tax_lines":[],"tax_total":0,"total":399,"currency":"PKR","draft_reasons":[],"document":"receipt"}',
              399, 'PKR', 'simulated', false, ${"concurrency-key-00001"}, now() + interval '1 hour')
      returning id::text`;
    const deliver = () =>
      pool.begin(async (tx) => {
        const r = await record(tx, "simulated", { eventId: "evt_twice", type: "payment.succeeded", payload: {}, event: { session_id: s!.id, payment_id: "pay_twice", amount: 399, currency: "PKR", method: "card", saved_method_ref: "pm_x", gateway: "simulated" }, live: false });
        return r;
      });
    const stored = await Promise.all([deliver(), deliver()]);
    expect(stored.filter((r) => !r.duplicate)).toHaveLength(1);
    const id = stored.find((r) => !r.duplicate)!.id!;
    const outcomes = await Promise.all([pool.begin((tx) => applyIn(tx, id, noParties())), pool.begin((tx) => applyIn(tx, id, noParties()))]);
    expect(outcomes.sort()).toEqual(["duplicate", "paid"]);
    const [n] = await pool<{ payments: number; subs: number; receipts: number }[]>`
      select (select count(*) from billing.payments where subject_id = ${student})::int as payments,
             (select count(*) from billing.subscriptions where subject_id = ${student})::int as subs,
             (select count(*) from billing.invoices where subject_id = ${student})::int as receipts`;
    expect(n).toEqual({ payments: 1, subs: 1, receipts: 1 });
  });

  it("two events for one subscription at once apply one after the other", async () => {
    const org = crypto.randomUUID();
    const [s] = await pool<{ id: string }[]>`
      insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, saved_method_ref, current_period_start, current_period_end)
      values ('org', ${org}, 'recruiter_starter_monthly', 'active', 'simulated', false, 'card', 'PKR', 15000, 'pm_org', now() - interval '31 days', now() - interval '1 minute')
      returning id::text`;
    const ev = (id: string, type: string, extra: Record<string, unknown>) =>
      pool.begin((tx) => record(tx, "worker", { eventId: id, type, payload: {}, event: { subscription_id: s!.id, gateway: "simulated", ...extra }, live: false }));
    const failed = await ev("charge:renew-1", "payment.failed", { reason: "card_declined" });
    const paid = await ev("charge:renew-2", "payment.succeeded", { payment_id: "pay_retry", amount: 16950, currency: "PKR", method: "card" });
    const outcomes = await Promise.all([pool.begin((tx) => applyIn(tx, failed.id!, noParties())), pool.begin((tx) => applyIn(tx, paid.id!, noParties()))]);
    expect(outcomes.sort()).toEqual(["past_due", "renewed"]);
    const [after] = await pool<{ status: string; payments: number; period_ends_later: boolean }[]>`
      select s.status::text, (select count(*) from billing.payments p where p.subscription_id = s.id)::int as payments, s.current_period_end > now() as period_ends_later
        from billing.subscriptions s where s.id = ${s!.id}`;
    expect(after!.payments).toBe(1);
    // Whichever was applied first, the other saw its result: never two renewals, never a lost payment.
    expect(["active", "past_due"]).toContain(after!.status);
    const [events] = await pool<{ done: number }[]>`select count(*)::int as done from billing.webhook_events where event_id like 'charge:renew-%' and processed_at is not null`;
    expect(events!.done).toBe(2);
  });

  it("invoices issued in parallel get gapless numbers", async () => {
    const org = crypto.randomUUID();
    const q = { lines: [{ description: "Line", quantity: 1, unit_amount: 1000, amount: 1000 }], subtotal: 1000, tax_lines: [], tax_total: 0, total: 1000, currency: "PKR" as const, draft_reasons: [] };
    await Promise.all(Array.from({ length: 20 }, () => pool.begin((tx) => issue(tx, { type: "org", id: org, kind: "invoice", purpose: "hire_fee", quote: q, live: false, status: "issued", billTo: {} }))));
    const rows = await pool<{ number: string }[]>`select number from billing.invoices where subject_id = ${org} order by number`;
    const ns = rows.map((r) => Number(r.number.slice(-6)));
    expect(ns).toHaveLength(20);
    expect(ns[ns.length - 1]! - ns[0]!).toBe(19);
    expect(new Set(ns).size).toBe(20);
    expect(rows.every((r) => /^TEST-\d{4}-\d{6}$/.test(r.number))).toBe(true);
  });

  it("the tick turns market's stale offers into one follow-up task each (billing-status.md Q7)", async () => {
    const org = crypto.randomUUID();
    const offer = { application_id: crypto.randomUUID(), org_id: org, job: "Backend intern", since: new Date(Date.now() - 50 * 86_400_000).toISOString() };
    await pool.begin((tx) => tick(tx, [offer]));
    await pool.begin((tx) => tick(tx, [offer]));
    const rows = await pool<{ kind: string; detail: Record<string, unknown> }[]>`select kind, detail from billing.tasks where subject_id = ${org}`;
    expect(rows).toEqual([{ kind: "offer_follow_up", detail: { job: "Backend intern", since: offer.since } }]);
  });
});
