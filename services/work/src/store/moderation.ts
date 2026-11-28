import { createConsumer, type Consumer, type LoggedEvent, type Logger } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import { credentialChanged, credentialFacts } from "./credentials";
import { publish, ventureRow, ventureUpdated } from "./publish";
import { recomputeUserSkills } from "./skills";
import type { Tx } from "./db";

/**
 * Trust's decisions on work's data (W10; resolve_case's unlist and overturn_decision's credential and code-check
 * branches on the stack):
 *
 * | Event (v1)          | Effect                                                                              |
 * | ------------------- | ----------------------------------------------------------------------------------- |
 * | moderation.removed  | a venture unlisted (its visibility kept to restore)                                  |
 * | moderation.restored | an unlisted venture back to what it was                                              |
 * | appeal.overturned   | a rejected credential approved, or a failed code check passed (skills recomputed)    |
 */
export const TRUST_EVENTS = ["moderation.removed", "moderation.restored", "appeal.overturned"] as const;
export type TrustOutcome = "applied" | "ignored" | "wrong_producer" | "invalid_payload";

const target = z.object({ target_type: z.string(), target_id: z.uuid(), staff_id: z.uuid().nullable().optional() });
const overturned = z.object({ decision_type: z.string(), decision_id: z.uuid(), staff_id: z.uuid().nullable().optional() });

export async function applyTrustEvent(tx: Tx, event: Pick<LoggedEvent, "type" | "producer" | "payload" | "version">): Promise<TrustOutcome> {
  if (event.version !== 1) return "invalid_payload";
  if (event.producer !== "svc_trust") return "wrong_producer";
  if (event.type === "appeal.overturned") {
    const r = overturned.safeParse(event.payload);
    if (!r.success) return "invalid_payload";
    const p = r.data;
    if (p.decision_type === "credential") {
      const [c] = await tx<{ user_id: string }[]>`
        update work.credentials set status = 'approved', reviewer_id = ${p.staff_id ?? null}, reviewed_at = now(), review_reason = 'Approved on appeal'
         where id = ${p.decision_id} and status = 'rejected' returning user_id::text`;
      if (!c) return "ignored";
      await publish(tx, [credentialChanged(p.decision_id, c.user_id, "approved", null, await credentialFacts(tx, p.decision_id))]);
      return "applied";
    }
    if (p.decision_type === "code_check") {
      const [c] = await tx<{ user_id: string }[]>`
        update work.code_checks set status = 'passed', feedback = left(coalesce(feedback || E'\n\n', '') || 'Passed on appeal.', 2000)
         where id = ${p.decision_id} and status = 'failed' returning user_id::text`;
      if (!c) return "ignored";
      await recomputeUserSkills(tx, [c.user_id]);
      return "applied";
    }
    return "ignored";
  }
  const r = target.safeParse(event.payload);
  if (!r.success) return "invalid_payload";
  if (r.data.target_type !== "venture") return "ignored";
  const id = r.data.target_id;
  if (event.type === "moderation.removed") {
    const n = await tx`
      update work.ventures set unlisted_from = visibility, visibility = 'unlisted', updated_at = now() where id = ${id} and visibility <> 'unlisted'`;
    if (n.count === 0) return "ignored";
  } else {
    const n = await tx`
      update work.ventures set visibility = unlisted_from, unlisted_from = null, updated_at = now()
       where id = ${id} and visibility = 'unlisted' and unlisted_from is not null`;
    if (n.count === 0) return "ignored";
  }
  const v = await ventureRow(tx, id);
  if (v) await publish(tx, [ventureUpdated(v, { previous_status: v.status, actor_id: r.data.staff_id ?? null })]);
  return "applied";
}

export const TRUST_CONSUMER = "work.trust";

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
