import type { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import type { CallerPolicy, User } from "@skilient/platform";
import { refused, type RefusalReason } from "./refusals";

const WEB = ["web"] as const;
/** Every service may read config (each also keeps its own copy from config.changed). */
const SERVICES = ["web", "identity", "people", "content", "messaging", "work", "ranking", "community", "credentials", "notify", "market", "billing", "media"] as const;

/**
 * Which callers may use each method; the gate refuses anyone else before the body is read. Web calls the pages;
 * services read config and record signals; notify reads what trust's notices quote.
 */
export const callers: CallerPolicy<typeof TrustService> = {
  submitReport: WEB,
  opsQueue: WEB,
  opsCase: WEB,
  opsCaseOwner: WEB,
  claimCase: WEB,
  resolveCase: WEB,
  myModerationNotice: WEB,
  sanctionUser: WEB,
  sanctionOrg: WEB,
  liftSanction: WEB,
  opsSanctions: WEB,
  opsFindAccount: WEB,
  myRestriction: WEB,
  myAppealable: WEB,
  myAppeals: WEB,
  submitAppeal: WEB,
  opsFileAppeal: WEB,
  opsAppeals: WEB,
  opsAppealCase: WEB,
  claimAppeal: WEB,
  decideAppeal: WEB,
  opsAuditSearch: WEB,
  opsAuditFilters: WEB,
  opsAuditExport: WEB,
  opsInbox: WEB,
  opsUserSearch: WEB,
  opsUserRecord: WEB,
  opsViewAsStart: WEB,
  opsViewAsPage: WEB,
  opsConfigKeys: WEB,
  opsConfigHistory: WEB,
  opsSetConfig: WEB,
  configValues: SERVICES,
  submitFeedback: WEB,
  myFeedback: WEB,
  feedbackQueue: WEB,
  feedbackCase: WEB,
  claimFeedback: WEB,
  respondFeedback: WEB,
  opsMetrics: WEB,
  recordServiceSignal: ["web", "work", "billing", "market"],
  recordWebVitals: WEB,
  recordEmailSignal: WEB,
  noticeFacts: ["notify"],
  openUniversityCase: ["market"],
};

/** Staff roles (identity's). */
export type Role = "moderator" | "trust_reviewer" | "accounts" | "super_admin";

/** `private.is_staff(role)`: a two-factor session and the role or super_admin (any role when none is named). */
export function isStaff(user: User | null, roles: readonly Role[], role: Role | null = null): boolean {
  return Boolean(user && user.aal === "aal2" && roles.some((r) => role == null || r === role || r === "super_admin"));
}

const MESSAGE: Record<Role | "any", RefusalReason> = {
  moderator: "moderators_only",
  trust_reviewer: "staff_only",
  accounts: "accounts_only",
  super_admin: "super_admins_only",
  any: "staff_only",
};

/** `private.require_<role>()`: the staff member's id, or the stack's refusal. */
export function requireStaff(user: User | null, roles: readonly Role[], role: Role | null): string {
  if (!user || !isStaff(user, roles, role)) throw refused(MESSAGE[role ?? "any"]);
  return user.id;
}

/** `private.require_user()`. */
export function requireUser(user: User | null): string {
  if (!user) throw refused("not_signed_in");
  return user.id;
}
