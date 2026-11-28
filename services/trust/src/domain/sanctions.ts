import type { Role } from "../authorize";
import { refused } from "../refusals";

const DAY_MS = 24 * 3600 * 1000;
export const SANCTION_KINDS = ["warn", "suspend", "ban"] as const;

/**
 * `sanction_user`'s checks and the `sanctions_role_limits` trigger, in the stack's order: a reason, a kind, never
 * oneself, a known account, a warning without an end, a suspension that ends (moderators at most 7 days), bans for
 * super admins only and ending in the future (or never).
 */
export function checkUserSanction(p: { me: string; roles: readonly Role[]; userId: string; kind: string; until: Date | null; reason: string; now: Date; exists: boolean }): void {
  const superAdmin = p.roles.includes("super_admin");
  if (Array.from(p.reason).length < 3) throw refused("give_reason");
  if (!(SANCTION_KINDS as readonly string[]).includes(p.kind)) throw refused("choose_kind");
  if (p.userId === p.me) throw refused("self_sanction");
  if (!p.exists) throw refused("account_not_found");
  if (p.kind === "warn" && p.until !== null) throw refused("warn_no_end");
  if (p.kind === "suspend" && (p.until === null || p.until <= p.now)) throw refused("suspend_end");
  if (p.kind === "suspend" && p.until !== null && p.until.getTime() > p.now.getTime() + 7 * DAY_MS && !superAdmin) throw refused("suspend_limit");
  if (p.kind === "ban") {
    if (!superAdmin) throw refused("ban_super");
    if (p.until !== null && p.until <= p.now) throw refused("ban_end");
  }
}
