import { uuidv7 } from "@skilient/platform";
import { refused } from "../refusals";
import { audit, publish, type Db, type Doc, type Tx } from "./db";

/** Feedback (ported from 20261010000000_student_portal.sql's feedback part). */

export const FEEDBACK_TYPES = ["bug", "idea", "confusing", "praise"] as const;
export const FEEDBACK_STATUSES = ["received", "reviewing", "planned", "shipped", "wont_do"] as const;

const len = (s: string) => Array.from(s).length;
const cut = (s: string, n: number) => (s === "" ? null : Array.from(s).slice(0, n).join(""));

/** `submit_feedback`: the screenshot must be the caller's own, stored in media and not used by other feedback. */
export async function submitFeedback(
  tx: Tx,
  p: { me: string; type: string; body: string; screenshot: string | null; screenshotOk: boolean; page: string; device: string; version: string },
): Promise<string> {
  const n = len(p.body.trim());
  if (n < 3 || n > 2000) throw refused("feedback_length");
  const [c] = await tx<{ n: number }[]>`select count(*)::int as n from trust.feedback where user_id = ${p.me} and created_at > now() - interval '1 day'`;
  if (c!.n >= 10) throw refused("feedback_daily");
  if (p.screenshot !== null) {
    const [used] = await tx`select 1 from trust.feedback where screenshot_path = ${p.screenshot}`;
    if (!p.screenshotOk || used) throw refused("screenshot_unavailable");
  }
  const id = uuidv7();
  await tx`
    insert into trust.feedback (id, user_id, type, body, screenshot_path, page, device, app_version)
    values (${id}, ${p.me}, ${p.type}, ${p.body.trim()}, ${p.screenshot}, ${cut(p.page, 200)}, ${cut(p.device, 200)}, ${cut(p.version, 40)})`;
  return id;
}

export async function myFeedback(db: Db, me: string): Promise<Doc[]> {
  return db<Doc[]>`
    select f.id, f.type, f.body, f.status, f.staff_reply, f.created_at, f.replied_at, f.screenshot_path is not null as has_screenshot
      from trust.feedback f where f.user_id = ${me} order by f.created_at desc limit 50`.then((r) => [...r]);
}

export async function feedbackQueue(db: Db, me: string, open: boolean): Promise<Doc[]> {
  return db<Doc[]>`
    select f.id, f.type, f.body, f.status, '$name:' || f.user_id as student_name, '$username:' || f.user_id as student_username,
           case when f.claimed_by is not null then '$name:' || f.claimed_by end as claimed_by_name, f.claimed_by = ${me}::uuid as claimed_by_me, f.created_at
      from trust.feedback f
     where case when ${open} then f.status in ('received', 'reviewing', 'planned') else f.status in ('shipped', 'wont_do') end
     order by f.created_at limit 100`.then((r) => [...r]);
}

export async function feedbackCase(db: Db, me: string, id: string): Promise<Doc[]> {
  return db<Doc[]>`
    select f.id, f.type, f.body, f.status, f.staff_reply, '$name:' || f.user_id as student_name, '$username:' || f.user_id as student_username,
           f.page, f.device, f.app_version, f.screenshot_path,
           case when f.claimed_by is not null then '$name:' || f.claimed_by end as claimed_by_name, f.claimed_by = ${me}::uuid as claimed_by_me, f.created_at
      from trust.feedback f where f.id = ${id}`.then((r) => [...r]);
}

interface Row {
  id: string;
  user_id: string;
  status: string;
  staff_reply: string | null;
  claimed_by: string | null;
}
const lock = (tx: Tx, id: string) =>
  tx<Row[]>`select id::text, user_id::text, status, staff_reply, claimed_by::text from trust.feedback where id = ${id} for update`.then((r) => r[0] ?? null);

export async function claimFeedback(tx: Tx, me: string, id: string, claim: boolean): Promise<void> {
  const f = await lock(tx, id);
  if (!f) throw refused("feedback_not_found");
  if (claim) {
    if (f.claimed_by !== null && f.claimed_by !== me) throw refused("feedback_taken");
    await tx`update trust.feedback set claimed_by = ${me}, claimed_at = now() where id = ${id}`;
  } else {
    if (f.claimed_by !== me) throw refused("feedback_not_claimed");
    await tx`update trust.feedback set claimed_by = null, claimed_at = null where id = ${id}`;
  }
  await audit(tx, {
    staffId: me,
    action: claim ? "feedback.claim" : "feedback.release",
    targetType: "feedback",
    targetId: id,
    reason: claim ? "claimed to triage" : "released",
    before: { claimed_by: f.claimed_by },
    after: { claimed_by: claim ? me : null },
  });
}

/** `respond_feedback`: a status and an optional reply; feedback.updated for the student's notice. */
export async function respondFeedback(tx: Tx, me: string, id: string, status: string, replyIn: string): Promise<void> {
  const f = await lock(tx, id);
  if (!f) throw refused("feedback_not_found");
  if (f.claimed_by !== me) throw refused("claim_feedback_first");
  const reply = replyIn.trim() === "" ? null : replyIn.trim();
  if (reply !== null && len(reply) > 2000) throw refused("reply_length");
  if (status === f.status && (reply === null || reply === f.staff_reply)) throw refused("nothing_changed");
  const newReply = reply !== null && reply !== f.staff_reply;
  await tx`
    update trust.feedback set status = ${status}, staff_reply = coalesce(${reply}, staff_reply),
           replied_at = case when ${newReply} then now() else replied_at end
     where id = ${id}`;
  await audit(tx, {
    staffId: me,
    action: "feedback.respond",
    targetType: "feedback",
    targetId: id,
    reason: reply ?? "status change",
    before: { status: f.status, reply: f.staff_reply },
    after: { status, reply: reply ?? f.staff_reply },
  });
  await publish(tx, [{ type: "feedback.updated", subjects: [id, f.user_id], payload: { feedback_id: id, user_id: f.user_id, status, replied: reply !== null } }]);
}

/** A deleted account's feedback goes; its screenshots are released to media. */
export async function deleteUserFeedback(tx: Tx, userId: string): Promise<void> {
  const gone = await tx<{ screenshot_path: string | null }[]>`delete from trust.feedback where user_id = ${userId} returning screenshot_path`;
  await publish(
    tx,
    gone
      .filter((g) => g.screenshot_path)
      .map((g) => ({ type: "feedback_file.released", subjects: [userId], payload: { bucket: "feedback", path: g.screenshot_path!, owner_id: userId } })),
  );
}
