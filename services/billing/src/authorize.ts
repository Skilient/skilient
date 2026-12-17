import type { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import type { CallerPolicy, User } from "@skilient/platform";
import type { Seat } from "./ports";
import { refused } from "./refusals";

const WEB = ["web"] as const;

/**
 * Which callers may use each method; the gate refuses anyone else before the body is read. Web calls the pages, the
 * staff tools and forwards gateway webhooks; market spends and gives back contact credits; trust reads the billing
 * tasks for its inbox; notify reads who a billing notice goes to.
 */
export const callers: CallerPolicy<typeof BillingService> = {
  myEntitlements: WEB,
  requireEntitlement: WEB,
  orgPlan: WEB,
  uniSponsorship: WEB,
  consumeQuota: ["market"],
  releaseQuota: ["market"],
  createCheckout: WEB,
  createAddOnCheckout: WEB,
  createInvoiceCheckout: WEB,
  checkoutSession: WEB,
  cancelCheckout: WEB,
  completeSimulatedCheckout: WEB,
  startTrial: WEB,
  schedulePlanChange: WEB,
  cancelSubscription: WEB,
  saveBillingDetails: WEB,
  requestLicence: WEB,
  disputeHireFee: WEB,
  billingOverview: WEB,
  invoiceDocument: WEB,
  mayUseSimulated: WEB,
  publicPlans: WEB,
  publicPricingExtras: WEB,
  recordGatewayEvent: WEB,
  opsBillingSearch: WEB,
  opsBillingSubject: WEB,
  opsGrant: WEB,
  opsRevokeGrant: WEB,
  opsQuotaOverride: WEB,
  opsCompPlan: WEB,
  opsEndSubscription: WEB,
  opsIssueLicence: WEB,
  opsVoidInvoice: WEB,
  opsMarkInvoicePaid: WEB,
  opsRefund: WEB,
  opsResolveHireFee: WEB,
  opsSetTaxRate: WEB,
  opsSimulate: WEB,
  opsBillingTasks: WEB,
  opsCloseTask: WEB,
  opsRevenue: WEB,
  opsGatewayActivity: WEB,
  opsPlans: WEB,
  opsSetPlanPrice: WEB,
  opsPlanHistory: WEB,
  opsInboxQueues: ["trust"],
  noticeFacts: ["notify"],
  saveHostPayoutAccount: WEB,
  confirmHostPayoutAccount: WEB,
  hostPayoutAccount: ["web", "community"],
  createTicketCheckout: ["community"],
  ticketCheckoutSession: WEB,
  completeSimulatedTicketCheckout: WEB,
  refundTicketsBatch: ["community"],
  eventPayoutStatement: WEB,
  opsTicketPayouts: WEB,
  opsDecideTicketPayout: WEB,
};

/** Staff roles (identity's). */
export type Role = "moderator" | "trust_reviewer" | "accounts" | "super_admin";

/** `private.is_staff(role)`: a two-factor session and the role or super_admin (any role when none is named). */
export function isStaff(user: User | null, roles: readonly Role[], role: Role | null = null): boolean {
  return Boolean(user && user.aal === "aal2" && roles.some((r) => role == null || r === role || r === "super_admin"));
}

/** `require_accounts()`, `require_super_admin()`, `require_any_staff()` with the stack's wording. */
export function requireStaff(user: User | null, roles: readonly Role[], role: "accounts" | "super_admin" | null): string {
  if (!user || !isStaff(user, roles, role))
    throw refused(role === "accounts" ? "accounts_staff_only_with_two_factor_on" : role === "super_admin" ? "super_admins_only_with_two_factor_on" : "staff_only_with_two_factor_on");
  return user.id;
}

export type OrgRole = "admin" | "recruiter" | "billing";

/** `require_org(roles, need_verified)`: two-factor, an active seat with one of the roles (market's facts), verified when asked. */
export function requireOrg(user: User | null, seat: Seat, roles: readonly OrgRole[], needVerified: boolean): string {
  if (!user) throw refused("not_signed_in");
  if (user.aal !== "aal2") throw refused("turn_on_two_factor_sign_in_to_use");
  const o = seat.org;
  if (!o || o.status !== "active" || !roles.includes(o.role as OrgRole)) throw refused("you_don_t_have_access_to_this_organisation");
  if (needVerified && !o.verified) throw refused("your_organisation_isn_t_verified_yet");
  return o.org_id;
}

export type UniRole = "owner" | "admin" | "career" | "coordinator" | "comms";

/** `require_uni(roles)`: two-factor and a seat with one of the roles (market's facts). */
export function requireUni(user: User | null, seat: Seat, roles: readonly UniRole[]): string {
  if (!user) throw refused("not_signed_in");
  if (user.aal !== "aal2") throw refused("turn_on_two_factor_sign_in_to_use_require_uni");
  const u = seat.university;
  if (!u || !roles.includes(u.role as UniRole)) throw refused("you_don_t_have_access_to_this_part");
  return u.university_id;
}
