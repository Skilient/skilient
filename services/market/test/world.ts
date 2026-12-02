/**
 * Market for any service's tests: wraps a world's start so the same Postgres also holds market's schema, with the
 * webhook and check-in keys made for the run (TransportOptions.secrets, never stored). Add "market" to the hosted
 * services. `settleMarket` runs market's consumer as the host would; `runMarketJob` runs one of its jobs against a
 * fake outside world. Read helpers here stand in for queries on market's schema in other services' tests.
 */
import { randomBytes } from "node:crypto";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createClientFactory, type Job } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import type postgres from "postgres";
import type { Outside } from "../src/api/util";
import { marketJobs } from "../src/jobs";
import { ports } from "../src/ports";
import { copiesConsumer, COPIES_CONSUMER, COPY_EVENTS } from "../src/store/consumers";

export const MARKET_MIGRATIONS = join(import.meta.dirname, "../migrations");

export interface MarketParts {
  market: postgres.Sql;
  /**
   * billing's role: with no billing migrations given, a bare schema whose role publishes entitlement.changed as
   * payload-only events (`grant`, `recruiterPlan`, `universityPlan`) for tests that don't host billing; with them, the
   * real billing schema (billing's own world, services/billing/test/world.ts).
   */
  billing: postgres.Sql;
  webhookKey: Buffer;
  checkinKey: Buffer;
}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };
const quiet = { info() {}, warn() {}, error() {}, debug() {} } as never;

export function withMarket<W extends { pg: { service(name: string, dir: string): Promise<postgres.Sql> } }>(
  start: () => Promise<TransportOptions>,
  base: () => W,
  onParts: (p: MarketParts) => void,
  options: { billingMigrations?: string } = {},
): () => Promise<TransportOptions> {
  process.env["MARKET_JOBS"] = "off";
  return async () => {
    const o = await start();
    const market = await base().pg.service("market", MARKET_MIGRATIONS);
    const billing = await base().pg.service("billing", options.billingMigrations ?? mkdtempSync(join(tmpdir(), "billing-")));
    const webhookKey = randomBytes(32);
    const checkinKey = randomBytes(32);
    onParts({ market, billing, webhookKey, checkinKey });
    const db = o.database!;
    return {
      ...o,
      secrets: { ...o.secrets, "market-webhook-key": webhookKey.toString("base64url"), "market-checkin-key": checkinKey.toString("base64url") },
      database: (s: string) => (s === "market" ? market : s === "billing" && options.billingMigrations ? billing : db(s)),
    };
  };
}

async function pending(sql: postgres.Sql): Promise<number> {
  const [r] = await sql<{ n: number }[]>`
    select count(*)::int as n from platform.events e
     where e.type = any(${[...COPY_EVENTS]}::text[]) and not exists (select 1 from platform.applied_events a where a.consumer = ${COPIES_CONSUMER} and a.event_id = e.id)`;
  return r!.n;
}

/** Runs market's consumer until it has read every event it handles. */
export async function settleMarket(p: MarketParts): Promise<void> {
  const c = copiesConsumer({ sql: p.market, logger: quiet });
  for (let i = 0; i < 200 && (await pending(p.market)) > 0; i++) await c.runOnce();
  if ((await pending(p.market)) > 0) throw new Error("market.copies did not catch up");
}

/** A schedule's slot now: one job of the kind, run (committed) against the given outside world. */
export async function runMarketJob(p: MarketParts, host: Host, kind: string, outside: Outside): Promise<void> {
  const handlers = marketJobs({ sql: p.market, logger: quiet, ports: ports(host.clientsFor("market")), outside, webhookKey: p.webhookKey });
  const job = { id: "0", kind, payload: {}, attempts: 0, max_attempts: 5 } as unknown as Job;
  await p.market.begin((tx) => handlers[kind]!(tx, job));
}

/** A grant made in billing (the real path: billing publishes entitlement.changed; ConsumeQuota reads it). */
export async function grant(p: MarketParts, subjectId: string, key: string, value: unknown): Promise<void> {
  const { grantInBilling } = await import("../../billing/test/world");
  await grantInBilling(p, subjectId, key, value);
}

/** The recruiter plan's grants the stack's paid plans gave (seats, contacts, jobs, search, lists, the API). */
export async function recruiterPlan(p: MarketParts, orgId: string): Promise<void> {
  for (const [k, v] of Object.entries({
    seats: 5,
    "contact.credits": 50,
    "jobs.active_posts": 5,
    "talent.full_profile": true,
    "recruit.shortlists": true,
    saved_searches: true,
    "api.access": true,
    analytics: true,
    "competitions.create": 1,
  }))
    await grant(p, orgId, k, v);
}
export async function universityPlan(p: MarketParts, universityId: string): Promise<void> {
  for (const [k, v] of Object.entries({
    "uni.plan": "campus",
    "uni.admin_seats": 10,
    "uni.job_fairs": 5,
    "uni.hackathons": 5,
    "uni.student_records": true,
    "uni.dashboard": "full",
    "uni.outcomes": true,
  }))
    await grant(p, universityId, k, v);
}

// ---- Read helpers for other services' tests (they never query market's schema themselves) ----

/** The portals flag as market holds it (config.portals_changed). */
export const portalsOf = (p: MarketParts) => p.market<{ value: Record<string, boolean> }[]>`select value from market.config where key = 'portals.enabled'`.then((r) => r[0]!.value);
/** Market's staff audit rows (copied to trust by audit.recorded). */
export const marketAudit = (p: MarketParts) =>
  p.market<{ action: string; target_type: string; target_id: string; before: unknown; after: unknown }[]>`select action, target_type, target_id, before, after from market.audit_log order by created_at, id`.then((r) => [...r]);
/** A university's own audit log, oldest first. */
export const uniAuditOf = (p: MarketParts, universityId: string) =>
  p.market<{ action: string; target_type: string }[]>`select action, target_type from market.university_audit_log where university_id = ${universityId} order by id`.then((r) => [...r]);

/** Market's copy of billing's entitlement.changed for a subject (key to value and period start), for other services' tests. */
export const marketEntitlementsOf = (p: MarketParts, subjectId: string) =>
  p.market<{ key: string; value: unknown; period_start: Date | null }[]>`select key, value, period_start from market.entitlements where subject_id = ${subjectId} order by key`.then((r) =>
    Object.fromEntries(r.map((x) => [x.key, x.value])),
  );
/** When market counts a subject's metered key from (billing's published period start). */
export const marketPeriodOf = (p: MarketParts, subjectId: string, key: string) =>
  p.market<{ at: Date | null }[]>`select period_start as at from market.entitlements where subject_id = ${subjectId} and key = ${key}`.then((r) => r[0]?.at ?? null);
/** A job post's status and sponsored end, as market holds them (other services' tests). */
export const jobOf = (p: MarketParts, jobId: string) =>
  p.market<{ status: string; sponsored_until: Date | null }[]>`select status::text, sponsored_until from market.job_posts where id = ${jobId}`.then((r) => r[0]);
