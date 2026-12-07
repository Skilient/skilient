import { createHash } from "node:crypto";
import { pktShort } from "./names";
import type { RefusalReason } from "../refusals";

export interface EventBlock {
  reason: RefusalReason;
  values: (string | number)[];
  /** The page's wording, with the university as a placeholder. */
  text: string;
}

export interface BlockViewer {
  role: string | null;
  status: string | null;
  university_id: string | null;
  department_hash: string | null;
  graduation_year: number | null;
}

export interface BlockEvent {
  status: string;
  ends_at: Date;
  university_id: string;
  registration_opens_at: Date | null;
  registration_closes_at: Date | null;
  eligibility: { scope?: string; departments?: string[]; batches?: number[] };
}

const sha = (s: string) => createHash("sha256").update(s, "utf8").digest("hex");

/**
 * Pure registration-eligibility check shared by event_page, register_event, and event cards (UX-065).
 * Returns why a viewer can't register, or null when they can.
 */
export function computeEventBlockReason(e: BlockEvent, m: BlockViewer | null, now: Date): EventBlock | null {
  const block = (reason: RefusalReason, text: string, ...values: (string | number)[]): EventBlock => ({ reason, values, text });
  if (e.status === "cancelled") return block("block_cancelled", "This event was cancelled.");
  if (e.status === "ended" || e.ends_at < now) return block("block_ended", "This event has ended.");
  if (e.status === "draft") return block("block_draft", "This event isn't published yet.");
  if (m?.role !== null && m?.role !== undefined && (m.role !== "student" || m.status !== "active")) {
    return block("block_students_only", "Only students register for society events.");
  }
  if (e.registration_opens_at && now < e.registration_opens_at) {
    const at = pktShort(e.registration_opens_at);
    return block("block_opens", `Registration opens ${at}.`, at);
  }
  if (e.registration_closes_at && now > e.registration_closes_at) return block("block_closed", "Registration has closed.");
  const scope = e.eligibility.scope ?? "university";
  if ((scope === "university" || scope === "groups") && m?.university_id !== e.university_id) {
    return block("block_university", `For students at $university:${e.university_id} only.`, e.university_id);
  }
  if (scope === "groups") {
    const batches = e.eligibility.batches ?? [];
    const departments = e.eligibility.departments ?? [];
    const batchOk = batches.length === 0 || batches.includes(m?.graduation_year ?? 0);
    const deptOk = departments.length === 0 || departments.some((d) => sha(d) === (m?.department_hash ?? sha("")));
    if (!batchOk || !deptOk) {
      const what = [departments.join(", ") || null, batches.length ? batches.join(", ") : null].filter((x) => x !== null).join(" ");
      return block("block_groups", `For ${what} only.`, what);
    }
  }
  return null;
}
