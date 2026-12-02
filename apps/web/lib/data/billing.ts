import "server-only";

import type { SubjectKind } from "@/lib/billing/constants";
import { billing } from "@/lib/services/billing";
import { doc } from "@/lib/services/doc";

/**
 * Billing reads (PRD 5.24), from billing (W13): one method per page, which checks who is asking and prices
 * everything itself; the gateways live in billing, not here.
 */

export interface Plan {
  id: string;
  tier: string;
  label: string;
  interval: "month" | "year";
  price_pkr: number | null;
  price_usd: number | null;
  grants: Record<string, unknown>;
  self_serve: boolean;
  rank: number;
}

export interface Subscription {
  id: string;
  plan_id: string;
  plan: string;
  tier: string;
  interval: "month" | "year";
  status: "trialing" | "active" | "past_due" | "expired" | "cancelled";
  gateway: string;
  live: boolean;
  payment_method: "card" | "wallet" | "bank_transfer" | "none";
  currency: "PKR" | "USD";
  current_period_start: string;
  current_period_end: string;
  cancel_at_period_end: boolean;
  next_period_paid: boolean;
  next_plan_id: string | null;
  next_plan: string | null;
  trial_ends_at: string | null;
  grace_ends_at: string | null;
  po_number: string | null;
  saved_card: boolean;
  ended_at?: string | null;
  ended_reason?: string | null;
  created_at?: string;
  simulate_fail_next?: boolean;
}

export interface Quota {
  key: string;
  limit: number;
  used: number;
  extras: number;
  remaining: number;
  period_start: string;
}

export interface PaymentRow {
  id: string;
  kind: string;
  amount: number;
  currency: string;
  method: string;
  status: string;
  refunded_amount: number;
  live: boolean;
  gateway: string;
  invoice_id: string | null;
  created_at: string;
}

export interface InvoiceRow {
  id: string;
  number: string;
  kind: "invoice" | "receipt" | "credit_note";
  purpose: string;
  total: number;
  currency: string;
  status: "issued" | "paid" | "void";
  issued_at: string;
  due_at: string | null;
  live: boolean;
  draft: boolean;
}

export interface HireFeeRow {
  id: string;
  kind: "intern" | "full_time";
  amount: number;
  status: string;
  invoice_id: string | null;
  due_at: string | null;
  created_at: string;
  dispute_kind: string | null;
  resolution_reason: string | null;
  can_dispute: boolean;
}

/** The beta that gives Student Pro free (config `billing.beta`): the message and what a student gets. */
export interface BetaBlock {
  free_pro: boolean;
  message: string | null;
  features: { key: string; label: string; value: unknown }[];
}

export interface BillingOverview {
  beta: BetaBlock;
  subject_type: SubjectKind;
  subject_id: string;
  name: string;
  subscription: Subscription | null;
  entitlements: { values: Record<string, unknown>; quotas: Record<string, Quota | null> };
  plans: Plan[];
  trial_available: boolean;
  sponsored: { university: string; ends_at: string | null } | null;
  details: { province: string | null; ntn: string | null; address: string | null } | null;
  hire_fees: HireFeeRow[] | null;
  paused_posts: { id: string; title: string; paused_at: string }[] | null;
  members: { user_id: string; name: string | null; role: string; status: string; seat_keep: boolean }[] | null;
  live_posts: number | null;
  live_jobs: { id: string; title: string; sponsored_until: string | null }[] | null;
  company_complete: boolean;
  live_mode: boolean;
  payments: PaymentRow[];
  invoices: InvoiceRow[];
}

export async function getBillingOverview(subject: SubjectKind): Promise<BillingOverview> {
  return (await billing()).billingOverview({ subject }).then((r) => doc<BillingOverview>(r.json));
}

export interface CheckoutSession {
  id: string;
  subject_type: SubjectKind;
  purpose: "subscription" | "add_on" | "invoice";
  change: "new" | "upgrade" | "renew_prepaid" | null;
  status: "open" | "paid" | "failed" | "cancelled" | "expired";
  amount: number;
  currency: "PKR" | "USD";
  gateway: string;
  live: boolean;
  quote: {
    lines: { description: string; quantity: number; unit_amount: number; amount: number }[];
    subtotal: number;
    tax_lines: { label: string; province: string; rate: number; amount: number }[];
    tax_total: number;
    total: number;
    document: string;
  };
  failure_reason: string | null;
  expires_at: string;
  title: string;
  recurring_allowed: boolean;
  return_to: string;
}

export async function getCheckoutSession(id: string): Promise<CheckoutSession> {
  return doc<CheckoutSession>((await (await billing()).checkoutSession({ sessionId: id })).json);
}

/**
 * Which payment options a checkout form may offer. Billing picks the gateway and prices everything; web only
 * knows whether this caller may pay at all: while payments are closed (no real gateway yet, and the simulated one
 * only for invited testers and non-production runs) no page links to a checkout.
 */
export async function paymentOptions(): Promise<{ pkr: boolean; usd: boolean; testMode: boolean }> {
  const allowed = await (await billing()).mayUseSimulated({}).then((r) => r.allowed, () => false);
  return { pkr: allowed, usd: allowed, testMode: allowed };
}

// ---------------------------------------------------------------------------
// Staff
// ---------------------------------------------------------------------------
export interface OpsSubjectHit {
  type: SubjectKind;
  id: string;
  name: string;
  detail: string;
  plan: string | null;
}

export async function opsBillingSearch(q: string): Promise<OpsSubjectHit[]> {
  return (await billing()).opsBillingSearch({ q }).then((r) => doc<OpsSubjectHit[]>(r.json));
}

export interface OpsGrant {
  id: string;
  key: string;
  value: unknown;
  source: string;
  source_id: string | null;
  starts_at: string;
  ends_at: string | null;
  reason: string | null;
  consumed: number;
  revoked_at: string | null;
  revoked_reason: string | null;
  active: boolean;
}

export interface OpsSubject {
  type: SubjectKind;
  id: string;
  name: string;
  entitlements: { values: Record<string, unknown>; quotas: Record<string, Quota | null> };
  subscriptions: Subscription[];
  grants: OpsGrant[];
  counters: { key: string; period_start: string; used: number }[];
  hire_fees: (HireFeeRow & { dispute_reason: string | null })[];
  add_ons: { id: string; kind: string; quantity: number; amount: number; currency: string; status: string; live: boolean; created_at: string }[];
  payments: PaymentRow[];
  invoices: InvoiceRow[];
}

export async function opsBillingSubject(type: SubjectKind, id: string): Promise<OpsSubject> {
  return (await billing()).opsBillingSubject({ subjectType: type, subjectId: id }).then((r) => doc<OpsSubject>(r.json));
}

export interface OpsTask {
  id: string;
  kind: string;
  subject_type: SubjectKind | null;
  subject_id: string | null;
  name: string | null;
  detail: Record<string, unknown>;
  created_at: string;
}

export async function opsBillingTasks(): Promise<OpsTask[]> {
  return (await billing()).opsBillingTasks({}).then((r) => doc<OpsTask[]>(r.json));
}

export interface OpsRevenue {
  mrr: Record<string, number>;
  active_by_plan: { plan: string; interval: string; audience: string; count: number }[];
  comp_count: number;
  last_30_days: Record<string, number>;
  churn_30_days: { ended: number; active_at_start: number };
  hire_fees_open: number;
  test_payments_30_days: number;
}

export async function opsRevenue(): Promise<OpsRevenue> {
  return (await billing()).opsRevenue({}).then((r) => doc<OpsRevenue>(r.json));
}

export interface GatewayReadiness {
  id: string;
  role: "local" | "mor" | "test";
  configured: boolean;
  selected: boolean;
  mode: string;
  usable: boolean;
  missing: string[];
}

export interface GatewayActivity {
  readiness: GatewayReadiness[];
  queue: { events: number; jobs: number };
  tax_rates: { province: string; label: string; rate: number; effective_from: string }[];
  company_complete: boolean;
  live_mode: boolean;
  [gateway: string]: unknown;
}

export async function opsGatewayReadiness(): Promise<{ adapters: (GatewayReadiness & { last_received_at: string | null; events_24h: number; failed: number })[]; activity: GatewayActivity; simulatedAllowed: boolean }> {
  const activity = doc<GatewayActivity>((await (await billing()).opsGatewayActivity({})).json);
  const adapters = activity.readiness.map((a) => {
    const act = (activity[a.id] ?? {}) as { last_received_at?: string; events_24h?: number; failed?: number };
    return { ...a, last_received_at: act.last_received_at ?? null, events_24h: act.events_24h ?? 0, failed: act.failed ?? 0 };
  });
  return { adapters, activity, simulatedAllowed: activity.readiness.some((a) => a.id === "simulated" && a.usable) };
}
