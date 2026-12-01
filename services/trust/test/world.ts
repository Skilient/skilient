/**
 * Trust for any service's tests: wraps a world's start so the same Postgres also holds trust's schema, with a fake
 * PostHog key made for the run (TransportOptions.secrets, never stored). Add "trust" to the hosted services.
 * `settleTrust` runs trust's consumers as the host would; `runTrustJobs` runs its jobs against a fake outside world.
 * Read helpers here stand in for queries on trust's schema in other services' tests.
 */
import { randomBytes } from "node:crypto";
import { join } from "node:path";
import { createClientFactory, type Job } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import type postgres from "postgres";
import { posthogConfig } from "../src/domain/posthog";
import { trustJobs } from "../src/jobs";
import { ports } from "../src/ports";
import { analyticsConsumer, ANALYTICS_CONSUMER, ANALYTICS_TYPES, copiesConsumer, COPIES_CONSUMER, COPY_EVENTS, disputesConsumer, DISPUTES_CONSUMER, DISPUTE_EVENTS } from "../src/store/consumers";

export const TRUST_MIGRATIONS = join(import.meta.dirname, "../migrations");

export interface TrustParts {
  trust: postgres.Sql;
  /** The PostHog project key made for this run (a fake: only the fake PostHog accepts it). */
  posthogKey: string;
}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };
const quiet = { info() {}, warn() {}, error() {}, debug() {} } as never;

export const posthogSecret = (key: string) => JSON.stringify({ project_key: key, project_id: "4242", personal_key: `phx_${randomBytes(8).toString("hex")}` });

export function withTrust<W extends { pg: { service(name: string, dir: string): Promise<postgres.Sql> } }>(
  start: () => Promise<TransportOptions>,
  base: () => W,
  onParts: (p: TrustParts) => void,
): () => Promise<TransportOptions> {
  process.env["TRUST_JOBS"] = "off";
  return async () => {
    const o = await start();
    const trust = await base().pg.service("trust", TRUST_MIGRATIONS);
    const posthogKey = `phc_${randomBytes(12).toString("hex")}`;
    onParts({ trust, posthogKey });
    const db = o.database!;
    return {
      ...o,
      secrets: { ...o.secrets, "trust-posthog": posthogSecret(posthogKey) },
      database: (s: string) => (s === "trust" ? trust : db(s)),
    };
  };
}

async function pending(sql: postgres.Sql, consumer: string, types: readonly string[]): Promise<number> {
  const [r] = await sql<{ n: number }[]>`
    select count(*)::int as n from platform.events e
     where e.type = any(${[...types]}::text[])
       and not exists (select 1 from platform.applied_events a where a.consumer = ${consumer} and a.event_id = e.id)`;
  return r!.n;
}

/** Runs trust's three consumers until each has read every event it handles. */
export async function settleTrust(p: TrustParts, host: Host): Promise<void> {
  const x = ports(host.clientsFor("trust"));
  for (const [c, name, types] of [
    [copiesConsumer({ sql: p.trust, logger: quiet }), COPIES_CONSUMER, COPY_EVENTS],
    [disputesConsumer({ sql: p.trust, ports: x, logger: quiet }), DISPUTES_CONSUMER, DISPUTE_EVENTS],
    [analyticsConsumer({ sql: p.trust, logger: quiet }), ANALYTICS_CONSUMER, ANALYTICS_TYPES],
  ] as const) {
    for (let i = 0; i < 200 && (await pending(p.trust, name, types)) > 0; i++) await c.runOnce();
    if ((await pending(p.trust, name, types)) > 0) throw new Error(`${name} did not catch up`);
  }
}

/** A schedule's slot now: one job of the kind, run (committed) against the given outside world. */
export async function runTrustJob(p: TrustParts, host: Host, kind: string, outside: { fetch: typeof fetch }): Promise<void> {
  const handlers = trustJobs({ logger: quiet, ports: ports(host.clientsFor("trust")), posthog: posthogConfig(posthogSecret(p.posthogKey), () => undefined), fetch: outside.fetch });
  const job = { id: "0", kind, payload: {}, attempts: 0, max_attempts: 5 } as unknown as Job;
  await p.trust.begin((tx) => handlers[kind]!(tx, job));
}

// ---- Read helpers for other services' tests (they never query trust's schema themselves) ----

/** The case on a target, or null. */
export const caseOn = (p: TrustParts, targetId: string) =>
  p.trust<{ id: string; status: string; reports: number; owner_id: string | null; snapshot: Record<string, unknown> }[]>`
    select id::text, status, reports, owner_id::text, snapshot from trust.report_cases where target_id = ${targetId}`.then((r) => r[0] ?? null);

/** The /ops audit view's rows of one service (trust's own, or copies of another's audit.recorded). */
export const auditRowsOf = (p: TrustParts, service: string) =>
  p.trust<{ action: string; target_type: string; target_id: string; staff_id: string | null }[]>`
    select action, target_type, target_id, staff_id::text from trust.audit_log where service = ${service} order by created_at, id`.then((r) => [...r]);

/** The analytics outbox's captures, oldest first. */
export const capturesOf = (p: TrustParts) =>
  p.trust<{ kind: string; message: Record<string, unknown> }[]>`select kind, message from trust.analytics_outbox order by id`.then((r) => [...r]);

/** Service signals of a kind recorded by RecordServiceSignal (the payment webhook alert's input), for other services' tests. */
export const signalsOf = (p: TrustParts, kind: string) =>
  p.trust<{ n: number }[]>`select coalesce(sum(value), 0)::int as n from trust.service_signals where kind = ${kind}`.then((r) => r[0]!.n);
