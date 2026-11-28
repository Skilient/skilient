import { createConsumer, type Consumer, type LoggedEvent, type Logger } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import type { Draft } from "../domain/record";
import type { Db, Tx } from "./db";
import { issueEntry } from "./issuing";

/**
 * Trust's reads and decisions on the Record and CVs (W10):
 * - ReportTargets: a sealed entry is reportable when it is pinned and shown (or by an officer of its society, which
 *   web reaches from the society's page; trust has no officer check here, decisions.md W10), the holder owns the case;
 * - AppealSubjects: CVs revoked by staff and revoked entries (`appeal_subject`), decided by a trust reviewer;
 * - appeal.overturned: a revoked entry is issued again under a new code (a signed revocation stands); an overturned
 *   CV revocation needs nothing here (the student issues a new CV).
 */

export async function reportTargets(db: Db, viewer: string, ids: string[]) {
  return db<{ id: string; reportable: boolean; owner_id: string | null; snapshot: Record<string, unknown> }[]>`
    select e.id::text, e.status = 'sealed' and e.user_id is distinct from ${viewer}::uuid and e.pinned_at is not null and not e.hidden as reportable,
           e.user_id::text as owner_id,
           jsonb_build_object('title', e.title, 'body', e.evidence ->> 'line', 'kind', e.kind, 'issuer', e.issuer_name, 'code', e.code,
                              'author', '$name:' || e.user_id, 'author_username', '$username:' || e.user_id, 'created_at', e.signed_at) as snapshot
      from credentials.record_entries e where e.id = any(${ids}::uuid[]) and e.user_id is not null`;
}

export async function appealSubjects(db: Db, q: { userId: string | null; subjects: { type: string; id: string }[] }) {
  const all = q.subjects.length === 0;
  const cvs = q.subjects.filter((s) => s.type === "cv_revocation").map((s) => s.id);
  const entries = q.subjects.filter((s) => s.type === "record_revocation").map((s) => s.id);
  return db<{ type: string; id: string; owner_id: string; staff_id: string | null; decided_at: Date; summary: Record<string, unknown> }[]>`
    select 'cv_revocation' as type, r.id::text, r.user_id::text as owner_id, r.revoked_by::text as staff_id, r.revoked_at as decided_at,
           jsonb_build_object('code', r.code, 'version', r.version) as summary
      from credentials.cv_records r
     where (${all} and r.user_id = ${q.userId}::uuid or r.id = any(${cvs}::uuid[]))
       and r.revoked_reason = 'staff' and r.revoked_by is not null and r.user_id is not null
    union all
    select 'record_revocation', e.id::text, e.user_id::text, e.revoked_by::text, e.revoked_at,
           jsonb_build_object('code', e.code, 'title', e.title, 'issuer', e.issuer_name, 'category', e.revoked_category, 'reason', e.revoked_reason)
      from credentials.record_entries e
     where (${all} and e.user_id = ${q.userId}::uuid or e.id = any(${entries}::uuid[]))
       and e.status = 'revoked' and e.user_id is not null and e.code is not null`;
}

export const TRUST_EVENTS = ["appeal.overturned"] as const;
export const TRUST_CONSUMER = "credentials.trust";
const Overturned = z.object({ decision_type: z.string(), decision_id: z.uuid(), staff_id: z.uuid().nullable().optional() });

/** `overturn_decision` for record_revocation: the same entry issued again (it is signed by the job as any other). */
export async function applyTrustEvent(tx: Tx, event: Pick<LoggedEvent, "type" | "producer" | "payload" | "version">): Promise<"applied" | "ignored" | "wrong_producer" | "invalid_payload"> {
  if (event.version !== 1) return "invalid_payload";
  if (event.producer !== "svc_trust") return "wrong_producer";
  const r = Overturned.safeParse(event.payload);
  if (!r.success) return "invalid_payload";
  if (r.data.decision_type !== "record_revocation") return "ignored";
  const [e] = await tx<{ user_id: string; kind: string; issuer_type: "society" | "skilient"; issuer_id: string | null; issuer_name: string; source: string; source_id: string; title: string; evidence: unknown; occurred_on: string; status: string }[]>`
    select user_id::text, kind, issuer_type, issuer_id::text, issuer_name, source, source_id::text, title, evidence, occurred_on::text, status
      from credentials.record_entries where id = ${r.data.decision_id}`;
  if (!e || e.status !== "revoked") return "ignored";
  await issueEntry(tx, {
    userId: e.user_id,
    draft: { kind: e.kind, title: e.title, evidence: e.evidence, occurredOn: e.occurred_on } as Draft,
    issuerType: e.issuer_type,
    issuerId: e.issuer_id,
    issuerName: e.issuer_name,
    source: e.source as "event",
    sourceId: e.source_id,
    issuedBy: r.data.staff_id ?? null,
  });
  return "applied";
}

export function trustConsumer(options: { sql: postgres.Sql; logger?: Logger; pollMs?: number }): Consumer {
  return createConsumer({
    sql: options.sql,
    name: TRUST_CONSUMER,
    types: TRUST_EVENTS,
    pollMs: options.pollMs,
    logger: options.logger,
    handle: async (tx, event) => {
      const outcome = await applyTrustEvent(tx, event);
      if (outcome !== "applied" && outcome !== "ignored") options.logger?.warn("trust_events.skipped", { action: `consume.${event.type}`, outcome: "skipped", error_code: outcome });
    },
  });
}
