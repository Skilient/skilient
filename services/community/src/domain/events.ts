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
  university_id: string | null;
  registration_opens_at: Date | null;
  registration_closes_at: Date | null;
  eligibility: { scope?: string; departments?: string[]; batches?: number[]; universities?: string[] };
}

const sha = (s: string) => createHash("sha256").update(s, "utf8").digest("hex");

const block = (reason: RefusalReason, text: string, ...values: (string | number)[]): EventBlock => ({ reason, values, text });

/** The event's status and registration window: what blocks students and guests alike. */
export function eventWindowBlock(e: BlockEvent, now: Date): EventBlock | null {
  if (e.status === "cancelled") return block("block_cancelled", "This event was cancelled.");
  if (e.status === "ended" || e.ends_at < now) return block("block_ended", "This event has ended.");
  if (e.status === "draft") return block("block_draft", "This event isn't published yet.");
  if (e.registration_opens_at && now < e.registration_opens_at) {
    const at = pktShort(e.registration_opens_at);
    return block("block_opens", `Registration opens ${at}.`, at);
  }
  if (e.registration_closes_at && now > e.registration_closes_at) return block("block_closed", "Registration has closed.");
  return null;
}

/**
 * Pure registration-eligibility check shared by event_page, register_event, and event cards (UX-065).
 * Returns why a viewer can't register, or null when they can.
 */
export function computeEventBlockReason(e: BlockEvent, m: BlockViewer | null, now: Date): EventBlock | null {
  if (e.status === "cancelled" || e.status === "ended" || e.ends_at < now || e.status === "draft") return eventWindowBlock(e, now);
  if (m?.role !== null && m?.role !== undefined && (m.role !== "student" || m.status !== "active")) {
    return block("block_students_only", "Only students register for society events.");
  }
  const w = eventWindowBlock(e, now);
  if (w) return w;
  const scope = e.eligibility.scope ?? "university";
  if ((scope === "university" || scope === "groups") && m?.university_id !== e.university_id) {
    return block("block_university", `For students at $university:${e.university_id} only.`, e.university_id ?? "");
  }
  if (scope === "universities" && !(m?.university_id && (e.eligibility.universities ?? []).includes(m.university_id))) {
    return block("block_universities", "For students at the universities the host chose.");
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

// ---------------------------------------------------------------------------
// Guests (December 2026 rework, part 3.2)
// ---------------------------------------------------------------------------
/**
 * Which addresses an event takes from guests, people without an account (Ahmed, Q41): a public event takes any
 * address; an event for all students, any university's address; a campus event or one for chosen universities, the
 * addresses of those universities. An event for departments or batches takes no guests: it needs a profile.
 */
export type GuestRule = { kind: "any" } | { kind: "any_university" } | { kind: "universities"; ids: string[] } | { kind: "none" };

export function guestRule(e: Pick<BlockEvent, "university_id" | "eligibility">): GuestRule {
  const scope = e.eligibility.scope ?? "university";
  if (scope === "public") return { kind: "any" };
  if (scope === "all") return { kind: "any_university" };
  if (scope === "universities") return { kind: "universities", ids: [...(e.eligibility.universities ?? [])] };
  if (scope === "university" && e.university_id) return { kind: "universities", ids: [e.university_id] };
  return { kind: "none" };
}

/**
 * Why a guest can't register with this address, or null when they can. `universities` are those owning the
 * address's domain (identity's ResolveEmails). Teams and paid tickets need an account until part 3b.
 */
export function guestBlockReason(e: BlockEvent & { team_max: number | null; paid: boolean }, universities: readonly string[], now: Date): EventBlock | null {
  const w = eventWindowBlock(e, now);
  if (w) return w;
  const rule = guestRule(e);
  if (rule.kind === "none" || e.team_max !== null || e.paid) return block("guests_sign_up", "Sign up to register for this event.");
  if (rule.kind === "any_university" && universities.length === 0) return block("guest_university_email", "Use your university email to register.");
  if (rule.kind === "universities" && !universities.some((u) => rule.ids.includes(u))) {
    return rule.ids.length === 1
      ? block("guest_email_of", `Use your $university:${rule.ids[0]} email to register.`, rule.ids[0]!)
      : block("guest_university_email", "Use your university email to register.");
  }
  return null;
}

// ---------------------------------------------------------------------------
// Audiences (December 2026 rework, part 3)
// ---------------------------------------------------------------------------
export const SCOPES = ["university", "groups", "universities", "all", "public"] as const;
export type Scope = (typeof SCOPES)[number];

/** The universities an audience reaches: null for every university (all students, public). */
function reach(scope: string, universities: readonly string[], hostUniversity: string | null): Set<string> | null {
  if (scope === "all" || scope === "public") return null;
  if (scope === "universities") return new Set(universities);
  return new Set(hostUniversity ? [hostUniversity] : []);
}

/**
 * Whether changing an event's audience from `was` to `now` would shut out someone who could register before
 * (refused after the first registration): fewer universities, or a whole university narrowed to groups.
 */
export function narrowsAudience(
  was: { scope?: string; universities?: string[] },
  now: { scope: string; universities: string[] },
  hostUniversity: string | null,
): boolean {
  const before = reach(was.scope ?? "university", was.universities ?? [], hostUniversity);
  const after = reach(now.scope, now.universities, hostUniversity);
  if (before === null) return after !== null || (was.scope === "public" && now.scope !== "public");
  if (after === null) return false;
  if ([...before].some((u) => !after.has(u))) return true;
  return now.scope === "groups" && was.scope !== "groups" && hostUniversity !== null && before.has(hostUniversity);
}

/** The event post's feed: an event for the host's own university stays there; one open beyond it goes Global. */
export function postAudience(scope: string): "university" | "global" {
  return scope === "university" || scope === "groups" ? "university" : "global";
}
