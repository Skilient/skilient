import { createConsumer, startCall, type Consumer, type LoggedEvent, type Logger } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import { ANALYTICS_EVENTS, captures, type AnalyticsEvent } from "../domain/analytics";
import type { Ports, TargetFact } from "../ports";
import { forget, track } from "./analytics";
import { copyAudit } from "./audit";
import { openCase } from "./cases";
import { publish, type Tx } from "./db";
import { deleteUserFeedback } from "./feedback";
import { fillDoc } from "./fill";
import { bump, rankingRun } from "./metrics";

/**
 * Trust's consumers. Each event type has its owning producer role; anything else is logged and dropped. Idempotent
 * (the platform records applied event ids).
 *
 * | Event (v1)            | From                                  | Consumer        | Effect                                           |
 * | --------------------- | ------------------------------------- | --------------- | ------------------------------------------------ |
 * | audit.recorded        | identity, people, work, ranking, community, credentials | trust.copies | a copy in the /ops audit view  |
 * | user.created          | identity                              | trust.copies    | the signups series                               |
 * | user.deleted          | identity                              | trust.copies    | reports, feedback, appeals, analytics person go; user.deletion_confirmed |
 * | ranking.published     | ranking                               | trust.copies    | the ranking runs series                          |
 * | post.removed          | content                               | trust.copies    | nothing: a case keeps its snapshot               |
 * | payment.disputed      | community                             | trust.disputes  | a case on the registration (community's snapshot) |
 * | (ANALYTICS_EVENTS)    | each                                  | trust.analytics | captures to the outbox; posts and messages counted |
 */
export const COPIES_CONSUMER = "trust.copies";
export const DISPUTES_CONSUMER = "trust.disputes";
export const ANALYTICS_CONSUMER = "trust.analytics";
export const COPY_EVENTS = ["audit.recorded", "user.created", "user.deleted", "ranking.published", "post.removed"] as const;
export const DISPUTE_EVENTS = ["payment.disputed"] as const;
export const ANALYTICS_TYPES = Object.keys(ANALYTICS_EVENTS) as AnalyticsEvent[];

const AUDITORS = new Set(["svc_identity", "svc_people", "svc_work", "svc_ranking", "svc_community", "svc_credentials", "svc_market", "svc_billing"]);
const OWNER: Record<string, string> = {
  "user.created": "svc_identity",
  "user.deleted": "svc_identity",
  "ranking.published": "svc_ranking",
  "payment.disputed": "svc_community",
  "post.removed": "svc_content",
};

export type Outcome = "applied" | "ignored" | "wrong_producer" | "invalid_payload" | "unknown_type";
type Event = Pick<LoggedEvent, "id" | "type" | "producer" | "payload" | "version" | "subjects"> & { at?: Date | string };

const id = z.uuid();
const S = {
  audit: z.object({ audit_id: id, action: z.string().regex(/^[a-z][a-z0-9_.]{0,99}$/), target_type: z.string().max(60), target_id: z.string().max(200) }),
  created: z.object({ user_id: id, role: z.string().max(40).optional() }),
  published: z.object({ run_on: z.string().max(40), students: z.number().int().optional(), held: z.number().int().optional() }),
  disputed: z.object({ payment_id: id, registration_id: id, user_id: id.nullable().optional(), president_id: id.nullable().optional(), reason: z.string().max(40) }),
};
const when = (e: Event) => (e.at ? new Date(e.at).toISOString() : new Date().toISOString());

/** Removes a deleted user's rows from trust (as the stack's cascades from auth.users did). */
export async function deleteUser(tx: Tx, user: string): Promise<void> {
  await tx`delete from trust.reports where reporter_id = ${user}`;
  await tx`update trust.report_cases set owner_id = null where owner_id = ${user}`;
  await tx`delete from trust.appeals where appellant_id = ${user}`;
  await tx`delete from trust.sanctions where user_id = ${user}`;
  await tx`delete from trust.view_sessions where user_id = ${user}`;
  await deleteUserFeedback(tx, user);
  await forget(tx, user);
}

export async function applyCopyEvent(tx: Tx, event: Event): Promise<Outcome> {
  if (event.version !== 1) return "invalid_payload";
  const parse = <T>(s: z.ZodType<T>) => {
    const r = s.safeParse(event.payload);
    return r.success ? r.data : null;
  };
  if (event.type === "audit.recorded") {
    if (!AUDITORS.has(event.producer)) return "wrong_producer";
    const p = parse(S.audit);
    if (!p) return "invalid_payload";
    const staff = event.subjects[0] && id.safeParse(event.subjects[0]).success ? event.subjects[0] : null;
    await copyAudit(tx, { id: p.audit_id, service: event.producer.replace(/^svc_/, ""), staffId: staff, action: p.action, targetType: p.target_type, targetId: p.target_id, at: when(event) });
    return "applied";
  }
  const owner = OWNER[event.type];
  if (!owner) return "unknown_type";
  if (owner !== event.producer) return "wrong_producer";
  if (event.type === "user.created") {
    const p = parse(S.created);
    if (!p) return "invalid_payload";
    await bump(tx, "signups", p.role ?? "student", when(event));
    return "applied";
  }
  if (event.type === "post.removed") {
    // A deleted or removed post's case stays as it was (the stack's report_cases had no tie to posts): the snapshot
    // keeps what was reported, for the decision and any appeal.
    return "ignored";
  }
  if (event.type === "ranking.published") {
    const p = parse(S.published);
    if (!p) return "invalid_payload";
    await rankingRun(tx, { runOn: p.run_on, students: p.students ?? 0, held: p.held ?? 0 });
    return "applied";
  }
  const user = event.subjects[0] ?? (typeof event.payload["user_id"] === "string" ? event.payload["user_id"] : null);
  if (!user || !id.safeParse(user).success) return "invalid_payload";
  await deleteUser(tx, user);
  await publish(tx, [{ type: "user.deletion_confirmed", subjects: [user], payload: { user_id: user } }]);
  return "applied";
}

/** The registrations' snapshots, one community call per batch (names filled from people). */
export async function gatherDisputes(events: readonly Event[], ports: Ports, logger?: Logger): Promise<Map<string, TargetFact>> {
  const wanted = events
    .filter((e) => e.type === "payment.disputed" && e.producer === "svc_community")
    .map((e) => S.disputed.safeParse(e.payload))
    .filter((r) => r.success)
    .map((r) => r.data);
  if (wanted.length === 0) return new Map();
  try {
    const call = startCall();
    const viewer = wanted[0]!.user_id ?? wanted[0]!.president_id ?? "";
    const r = await ports.reportTargets("community", viewer, wanted.map((w) => ({ type: "event_registration", id: w.registration_id })), [], call);
    const facts = await Promise.all(r.facts.map(async (f) => ({ ...f, snapshot: await fillDoc(f.snapshot, ports, call) })));
    return new Map(facts.map((f) => [f.id, f]));
  } catch (e) {
    // A snapshot that can't be read never stops the case: it opens with what the event says.
    logger?.warn("disputes.snapshot_failed", { action: "prepare.community", outcome: "error", error: e instanceof Error ? e.message.slice(0, 120) : "unknown" });
    return new Map();
  }
}

export async function applyDisputeEvent(tx: Tx, event: Event, facts: Map<string, TargetFact>): Promise<Outcome> {
  if (event.version !== 1) return "invalid_payload";
  if (event.type !== "payment.disputed") return "unknown_type";
  if (event.producer !== "svc_community") return "wrong_producer";
  const r = S.disputed.safeParse(event.payload);
  if (!r.success) return "invalid_payload";
  const f = facts.get(r.data.registration_id);
  await openCase(tx, {
    type: "event_registration",
    targetId: r.data.registration_id,
    ownerId: f?.ownerId ?? r.data.president_id ?? null,
    snapshot: f?.snapshot ?? {},
    report: false,
  });
  return "applied";
}

export async function applyAnalyticsEvent(tx: Tx, event: Event): Promise<Outcome> {
  if (event.version !== 1) return "invalid_payload";
  const owner = ANALYTICS_EVENTS[event.type as AnalyticsEvent] as string | undefined;
  if (!owner) return "unknown_type";
  if (!owner.split("|").includes(event.producer)) return "wrong_producer";
  const at = when(event);
  if (event.type === "post.created") await bump(tx, "posts", "", at);
  if (event.type === "message.sent") await bump(tx, "messages", "", at);
  const cs = captures(event.type, event.payload);
  for (const c of cs) await track(tx, c, at);
  return cs.length ? "applied" : "ignored";
}

const quietSkip = (logger: Logger | undefined, outcome: Outcome, type: string) => {
  if (outcome !== "applied" && outcome !== "ignored") logger?.warn("trust.event_skipped", { action: `consume.${type}`, outcome: "skipped", error_code: outcome });
};

export function copiesConsumer(o: { sql: postgres.Sql; logger?: Logger; pollMs?: number }): Consumer {
  return createConsumer({ sql: o.sql, name: COPIES_CONSUMER, types: COPY_EVENTS, pollMs: o.pollMs, logger: o.logger, handle: async (tx, e) => quietSkip(o.logger, await applyCopyEvent(tx, e), e.type) });
}

export function disputesConsumer(o: { sql: postgres.Sql; ports: Ports; logger?: Logger; pollMs?: number }): Consumer {
  return createConsumer({
    sql: o.sql,
    name: DISPUTES_CONSUMER,
    types: DISPUTE_EVENTS,
    pollMs: o.pollMs,
    logger: o.logger,
    batch: 50,
    prepare: (events) => gatherDisputes(events, o.ports, o.logger),
    handle: async (tx, e, facts) => quietSkip(o.logger, await applyDisputeEvent(tx, e, facts), e.type),
  });
}

export function analyticsConsumer(o: { sql: postgres.Sql; logger?: Logger; pollMs?: number }): Consumer {
  return createConsumer({ sql: o.sql, name: ANALYTICS_CONSUMER, types: ANALYTICS_TYPES, pollMs: o.pollMs, logger: o.logger, handle: async (tx, e) => quietSkip(o.logger, await applyAnalyticsEvent(tx, e), e.type) });
}
