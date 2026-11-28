import { uuidv7 } from "@skilient/platform";
import { refused } from "../refusals";
import { audit, publish, type Tx } from "./db";

/**
 * View-as (ported from 20261028000000_users_view_as.sql): a session of one hour with a reason the user reads
 * (account_viewed), the pages opened recorded. Never chats: the page list has none.
 */
export const VIEW_PAGES = ["profile", "me", "cv", "opportunities", "privacy", "notifications"] as const;

export async function startView(tx: Tx, p: { me: string; userId: string; reason: string; exists: boolean }): Promise<{ id: string; expiresAt: Date }> {
  const reason = p.reason.trim();
  const n = Array.from(reason).length;
  if (n < 3 || n > 500) throw refused("view_reason");
  if (p.userId === p.me) throw refused("view_self");
  if (!p.exists) throw refused("account_not_found");
  const id = uuidv7();
  const [s] = await tx<{ started_at: Date; expires_at: Date }[]>`
    insert into trust.view_sessions (id, staff_id, user_id, reason) values (${id}, ${p.me}, ${p.userId}, ${reason}) returning started_at, expires_at`;
  await audit(tx, { staffId: p.me, action: "view_as.start", targetType: "user", targetId: p.userId, reason, before: null, after: { session: id, expires_at: s!.expires_at.toISOString() } });
  await publish(tx, [{ type: "view_as.started", subjects: [id, p.userId], payload: { session_id: id, user_id: p.userId, viewed_at: s!.started_at.toISOString() } }]);
  return { id, expiresAt: s!.expires_at };
}

/** Records one page in the staff member's live session for this user. */
export async function viewPage(tx: Tx, p: { me: string; userId: string; page: string }): Promise<{ id: string; expiresAt: Date }> {
  if (!(VIEW_PAGES as readonly string[]).includes(p.page)) throw refused("view_page");
  const [s] = await tx<{ id: string; expires_at: Date }[]>`
    select id::text, expires_at from trust.view_sessions
     where staff_id = ${p.me} and user_id = ${p.userId} and expires_at > now() order by started_at desc limit 1 for update`;
  if (!s) throw refused("view_start_first");
  await tx`update trust.view_sessions set pages = array_append(pages, ${p.page}) where id = ${s.id}`;
  return { id: s.id, expiresAt: s.expires_at };
}

export async function viewReasons(tx: Tx | import("postgres").Sql, ids: string[]): Promise<{ id: string; reason: string }[]> {
  if (ids.length === 0) return [];
  return tx<{ id: string; reason: string }[]>`select id::text, reason from trust.view_sessions where id = any(${ids}::uuid[])`.then((r) => [...r]);
}
