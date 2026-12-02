/**
 * Billing for any service's tests: the real billing schema in the same Postgres (through market's `withMarket` option),
 * the simulated gateway's secret made for the run (TransportOptions.secrets, never stored). Add "billing" to the hosted
 * services. `settleBilling` runs billing's consumer as the host would; `runBillingJob` runs one of its jobs. Read
 * helpers here stand in for queries on billing's schema in other services' tests.
 */
import { randomBytes } from "node:crypto";
import { join } from "node:path";
import { createClientFactory, type Job } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import type postgres from "postgres";
import { withMarket, type MarketParts } from "../../market/test/world";
import { billingGateways } from "../src/domain/gateways/config";
import { billingJobs } from "../src/jobs";
import { ports } from "../src/ports";
import { copiesConsumer, COPIES_CONSUMER, COPY_EVENTS } from "../src/store/consumers";

export const BILLING_MIGRATIONS = join(import.meta.dirname, "../migrations");

export interface BillingParts {
  billing: postgres.Sql;
  /** The simulated gateway's signing secret for this run (Key Vault `billing-simulated-secret` in Azure). */
  simulatedSecret: string;
}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };
const quiet = { info() {}, warn() {}, error() {}, debug() {} } as never;

/** Market with the real billing schema, and billing's secret. */
export function withBilling<W extends { pg: { service(name: string, dir: string): Promise<postgres.Sql> } }>(
  start: () => Promise<TransportOptions>,
  base: () => W,
  onMarket: (p: MarketParts) => void,
  onParts: (p: BillingParts) => void,
): () => Promise<TransportOptions> {
  process.env["BILLING_JOBS"] = "off";
  let market: MarketParts | undefined;
  const inner = withMarket(start, base, (p) => (market = p, onMarket(p)), { billingMigrations: BILLING_MIGRATIONS });
  return async () => {
    const o = await inner();
    const simulatedSecret = randomBytes(24).toString("hex");
    onParts({ billing: market!.billing, simulatedSecret });
    return { ...o, secrets: { ...o.secrets, "billing-simulated-secret": simulatedSecret } };
  };
}

async function pending(sql: postgres.Sql): Promise<number> {
  const [r] = await sql<{ n: number }[]>`
    select count(*)::int as n from platform.events e
     where e.type = any(${[...COPY_EVENTS]}::text[]) and not exists (select 1 from platform.applied_events a where a.consumer = ${COPIES_CONSUMER} and a.event_id = e.id)`;
  return r!.n;
}

/** Runs billing's consumer until it has read every event it handles. */
export async function settleBilling(p: BillingParts, host: Host): Promise<void> {
  const c = copiesConsumer({ sql: p.billing, logger: quiet, ports: ports(host.clientsFor("billing")) });
  for (let i = 0; i < 200 && (await pending(p.billing)) > 0; i++) await c.runOnce();
  if ((await pending(p.billing)) > 0) throw new Error("billing.copies did not catch up");
}

/** A schedule's slot (or a queued job's kind) now: one job, run and committed, with the simulated gateway only. */
export async function runBillingJob(p: BillingParts, host: Host, kind: string, payload: Record<string, unknown> = {}, attempts = 0): Promise<void> {
  const gateways = billingGateways((n) => (n === "SIMULATED_GATEWAY_SECRET" ? p.simulatedSecret : undefined), { appUrl: "http://localhost:3000", production: false });
  const handlers = billingJobs({ sql: p.billing, logger: quiet, ports: ports(host.clientsFor("billing")), gateways: () => Promise.resolve(gateways) });
  const job = { id: "0", kind, payload, attempts, max_attempts: 5 } as unknown as Job;
  await p.billing.begin((tx) => handlers[kind]!(tx, job));
}

/** The jobs billing queued (renewal charges and refunds), oldest first, then marked done as the worker would. */
export async function takeQueued(p: BillingParts, kind: "billing-charge" | "billing-refund"): Promise<Record<string, unknown>[]> {
  const rows = await p.billing<{ id: string; payload: Record<string, unknown> }[]>`
    select id::text, payload from platform.jobs where kind = ${kind} and status = 'queued' order by created_at, id`;
  if (rows.length) await p.billing`update platform.jobs set status = 'done' where id = any(${rows.map((r) => r.id)}::bigint[])`;
  return rows.map((r) => r.payload);
}

// ---- Read helpers for other services' tests (they never query billing's schema themselves) ----

/** A subject's active grants (key, value, source). */
export const grantsOf = (p: BillingParts, subjectId: string) =>
  p.billing<{ key: string; value: unknown; source: string }[]>`
    select key, value, source::text from billing.entitlement_grants
     where subject_id = ${subjectId} and revoked_at is null and starts_at <= now() and (ends_at is null or ends_at > now()) order by key, source`.then((r) => [...r]);
/** What billing last published as entitlement.changed for a subject (name to value). */
export const publishedOf = (p: BillingParts, subjectId: string) =>
  p.billing<{ name: string; value: unknown }[]>`select name, value from billing.published where subject_id = ${subjectId} order by name`.then((r) => Object.fromEntries(r.map((x) => [x.name, x.value])));
/** A subject's invoices, receipts and credit notes, by number. */
export const invoicesOf = (p: BillingParts, subjectId: string) =>
  p.billing<{ number: string; kind: string; purpose: string; total: string; status: string; live: boolean }[]>`
    select number, kind, purpose, total::text, status, live from billing.invoices where subject_id = ${subjectId} order by number`.then((r) => [...r]);
/** A subject's subscriptions, newest first. */
export const subscriptionsOf = (p: BillingParts, subjectId: string) =>
  p.billing<{ id: string; plan_id: string; status: string; gateway: string; ended_reason: string | null }[]>`
    select id::text, plan_id, status::text, gateway, ended_reason from billing.subscriptions where subject_id = ${subjectId} order by created_at desc`.then((r) => [...r]);
/** An organisation's hiring fees. */
export const hireFeesOf = (p: BillingParts, orgId: string) =>
  p.billing<{ kind: string; amount: string; status: string }[]>`select kind, amount::text, status from billing.hire_fees where org_id = ${orgId} order by created_at`.then((r) => [...r]);
/** Billing's staff audit rows (copied to trust's /ops audit view by audit.recorded). */
export const billingAudit = (p: BillingParts) =>
  p.billing<{ action: string; target_type: string; target_id: string; before: unknown; after: unknown }[]>`
    select action, target_type, target_id, before, after from billing.audit_log order by created_at, id`.then((r) => [...r]);
/** Stored gateway events (gateway, event id, outcome). */
export const webhookEventsOf = (p: BillingParts) =>
  p.billing<{ gateway: string; event_id: string; type: string; outcome: string | null; attempts: number }[]>`
    select gateway, event_id, type, outcome, attempts from billing.webhook_events order by id`.then((r) => [...r]);
/** Billing details of an organisation or university, as staff and invoices see them. */
export async function setDetails(p: BillingParts, subjectType: "org" | "university", subjectId: string, d: { province?: string; ntn?: string; address?: string }): Promise<void> {
  await p.billing`
    insert into billing.details (subject_type, subject_id, province, ntn, address) values (${subjectType}, ${subjectId}, ${d.province ?? null}, ${d.ntn ?? null}, ${d.address ?? null})
    on conflict (subject_id) do update set province = excluded.province, ntn = excluded.ntn, address = excluded.address`;
}
/** The beta switch as billing holds it (tests that sell Student Pro turn it off; staff use trust's /ops/config). */
export async function setBeta(p: { billing: postgres.Sql }, freePro: boolean): Promise<void> {
  await p.billing`update billing.config set value = ${JSON.stringify({ free_pro: freePro })}::text::jsonb where key = 'billing.beta'`;
}

/**
 * A staff-style grant made straight in billing for other services' tests (a year long), then published as billing
 * publishes (entitlement.changed): the real path the copies and ConsumeQuota read. `key` may be an alias.
 */
export async function grantInBilling(p: { billing: postgres.Sql }, subjectId: string, key: string, value: unknown): Promise<void> {
  const { keyOf } = await import("../src/store/db");
  const { syncPublished } = await import("../src/store/entitlements");
  await p.billing.begin(async (tx) => {
    const k = await keyOf(tx, key);
    if (!k) throw new Error(`no billing key ${key}`);
    await tx`
      insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, ends_at, reason)
      values (${k.subject}, ${subjectId}, ${k.key}, ${JSON.stringify(value)}::text::jsonb, 'admin', now() + interval '1 year', 'test grant')`;
    await syncPublished(tx, [{ type: k.subject, id: subjectId }]);
  });
}
