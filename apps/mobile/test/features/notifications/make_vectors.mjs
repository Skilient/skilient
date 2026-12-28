// Writes notice_vectors.json: what notify's own code says for every type of notice. Run it from the repository root when
// services/notify/src/domain/describe.ts changes: node apps/mobile/test/features/notifications/make_vectors.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { describeNotification } from "../../../../../services/notify/src/domain/describe.ts";

const source = readFileSync(new URL("../../../../../services/notify/src/domain/describe.ts", import.meta.url), "utf8");
const body = source.slice(source.indexOf("export function describeNotification"));
const types = [...body.matchAll(/^ {4}case "([a-z_]+)":/gm)].map((m) => m[1]);

/** Every fact any notice reads, so that each type has all of its own. */
const full = {
  venture_title: "Campus Rides", venture_id: "v1", post_id: "p1", excerpt: `Loved this. ${"It reads well and it is long. ".repeat(4)}`, thread_id: "t1",
  target_type: "comment", delete_after: "2027-01-11T20:30:00Z", until: "2027-02-03T19:30:00Z", viewed_at: "2026-12-20T09:00:00Z", reason: "it needs a source",
  org_name: "Systems Ltd", per_day: 5, skills: ["Flutter", "SQL"], username: "ayesha", title: "Ideathon 2026", role_title: "Backend intern", count: 3, name: "Lahore juniors",
  job_title: "Junior engineer", stage: "interview", team: "Team Chai", domain: "nutech.edu.pk", university: "NUTECH", award: "Dean's list", prompt: "Which hall?",
  company: "Systems Ltd", fair: "Spring fair", amount: 1234567.5, currency: "USD", plan: "Student Pro", ends: "12 Jan 2027", days: 3, due: "31 Jan 2027", to: "Free",
  society: "IEEE NUTECH", slug: "ieee-nutech", round: "Spring round", kind: "volunteer", issuer: "IEEE NUTECH", date: "12 Dec 2026", note: "The list is right.", event: "Ideathon",
  body: "Bring your student card.", reference_code: "IDEA-1042", position: 4,
};
const only = (...values) => values.map(([key, value]) => ({ ...full, [key]: value }));
/** The branches the two sets above don't reach. */
const more = {
  application_decided: only(["status", "accepted"], ["status", "closed"], ["status", "rejected"]),
  invite_answered: only(["status", "accepted"], ["status", "declined"]),
  ownership_transferred: only(["role", "old_owner"], ["role", "new_owner"]),
  comment_received: [{ post_id: "p1", excerpt: "Short one" }],
  content_removed: [...only(["action", "cleared"], ["action", "unlisted"]), ...["post", "message", "venture", "profile"].map((target_type) => ({ target_type }))],
  feedback_update: ["received", "reviewing", "planned", "shipped", "wont_do", "else"].flatMap((status) => [{ status }, { status, replied: true }]),
  account_restricted: ["ban", "suspend", "warn"].flatMap((kind) => [{ kind }, { kind, until: full.until }]),
  restriction_lifted: only(["kind", "ban"], ["kind", "suspend"]),
  org_sanctioned: ["suspend", "throttle", "warn"].flatMap((kind) => [{ kind }, { ...full, kind }]),
  appeal_decided: only(["outcome", "overturned"], ["outcome", "upheld"]),
  credential_reviewed: only(["approved", true], ["approved", false]),
  cv_revoked: [{ count: 1 }, { count: 2 }],
  saved_search_matches: [{ count: 1, name: "Lahore juniors" }],
  org_decided: ["verified", "suspended", "rejected"].flatMap((status) => [{ status }, { ...full, status }]),
  application_stage: ["rejected", "hired", "offer"].flatMap((stage) => [{ stage }, { ...full, stage }]),
  competition_decided: only(["approved", true], ["approved", false]),
  competition_result: only(["winner", true], ["winner", false]),
  uni_claim_decided: only(["approved", true], ["approved", false]),
  uni_domain_decided: only(["approved", true], ["approved", false]),
  uni_batch_decided: only(["approved", true], ["approved", false]),
  content_hidden_by_university: only(["kind", "comment"], ["kind", "post"]),
  content_restored: only(["kind", "comment"], ["kind", "post"]),
  billing_payment_succeeded: [{ amount: 1500, live: false }, { amount: "250", title: "Student Pro", subject: "org" }, { amount: 999.99, subject: "university" }],
  billing_payment_failed: only(["renewal", true], ["renewal", false]),
  billing_renewal_reminder: only(["days", 1]),
  billing_subscription_ended: only(["reason", "payment_failed"]),
  billing_hire_fee: only(["kind", "intern"], ["kind", "full_time"]),
  billing_sponsorship_started: only(["paying", true]),
  society_decided: ["verified", "more_info", "suspended", "rejected", "active"].flatMap((status) => [{ status }, { ...full, status }]),
  society_invite: only(["kind", "handover"], ["kind", "officer"]),
  society_invite_answered: [{ ...full, accepted: true, kind: "handover" }, { ...full, accepted: false, kind: "officer" }],
  induction_decided: [{ shortlisted: true }, { ...full, status: "shortlisted" }, { ...full, accepted: true }, { ...full, expired: true }],
  record_entry: [...["attended", "completed", "result", "office_bearer", "organised", "venture_completed", "else"].map((kind) => ({ ...full, kind })), { ...full, corrected: true }],
  event_registration: ["confirmed", "held", "waitlisted", "pending"].map((status) => ({ ...full, status })),
  event_promoted: only(["paid", true], ["paid", false]),
  event_decided: ["declined", "held", "waitlisted", "confirmed"].map((status) => ({ ...full, status })),
  event_reminder: only(["when", "1h"], ["when", "1d"]),
  event_cancelled: [...only(["paid", true]), { event: "Ideathon", paid: true }],
  event_cohost: [{ society: null, event: "Ideathon", you: true }, { ...full, you: true }],
  payment_review: only(["issue", true]),
  payment_decided: only(["approved", true], ["approved", false]),
  refund_answered: only(["received", true], ["received", false]),
  payment_details_confirmed: only(["accepted", true], ["accepted", false]),
};

const vectors = [];
for (const type of [...types, "something_newer_than_this_app"]) {
  for (const data of [full, {}, ...(more[type] ?? [])]) {
    for (const actor of data === full ? ["Hira Malik", ""] : ["Hira Malik"]) {
      const { text, href } = describeNotification({ type, actorName: actor || null, entityType: "", entityId: "e1", data });
      // Only what differs from `full`, which the file holds once.
      const own = "body" in data ? Object.fromEntries(Object.entries(data).filter(([key, value]) => full[key] !== value)) : data;
      vectors.push({ type, actor, full: "body" in data, data: own, text, href });
    }
  }
}
writeFileSync(new URL("./notice_vectors.json", import.meta.url), `${JSON.stringify({ types, full, vectors })}\n`);
console.log(`${types.length} types, ${vectors.length} notices`);
