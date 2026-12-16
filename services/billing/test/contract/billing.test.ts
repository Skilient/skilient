/**
 * Billing's contract on both transports: every method classified (staff writes with their audit action, staff reads,
 * service calls, the gateway webhook, the rest for signed-in people), the caller rules (and market's new
 * BillingSubjects refusing anyone but billing), staff refusals without the role or two-factor, and the rule "every
 * staff method checks role and two-factor level and writes the audit log before and after" (a row per write with its
 * state before and after, copied to trust's /ops audit view).
 */
import { ConnectError } from "@connectrpc/connect";
import { appendEvents, refusalReason } from "@skilient/platform";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { callers } from "../../src/authorize";
import { auditRowsOf } from "../../../trust/test/world";
import { billingAudit, setBeta } from "../world";
import { helpers } from "./helpers";
import { billingWorld, HOSTED, NU, stopWorlds, type BillingWorld } from "./world";

const worlds: BillingWorld[] = [];
let w: BillingWorld;
afterAll(() => stopWorlds(worlds));

/** Staff writes and the audit action each writes (the stack's ops_audit_log actions). */
const STAFF_WRITES: Record<string, string> = {
  opsGrant: "billing.grant",
  opsRevokeGrant: "billing.revoke_grant",
  opsQuotaOverride: "billing.quota_override",
  opsCompPlan: "billing.comp_plan",
  opsEndSubscription: "billing.end_subscription",
  opsIssueLicence: "billing.issue_licence",
  opsVoidInvoice: "billing.void_invoice",
  opsMarkInvoicePaid: "billing.mark_paid",
  opsRefund: "billing.refund",
  opsResolveHireFee: "billing.resolve_hire_fee",
  opsSetTaxRate: "billing.tax_rate",
  opsSimulate: "billing.simulate",
  opsCloseTask: "billing.close_task",
  opsSetPlanPrice: "plan.price",
  opsDecideTicketPayout: "billing.ticket_payout_pause_host",
};
const STAFF_READS = ["opsBillingSearch", "opsBillingSubject", "opsBillingTasks", "opsRevenue", "opsGatewayActivity", "opsPlans", "opsPlanHistory", "opsTicketPayouts"];
const SERVICE_CALLS = ["consumeQuota", "releaseQuota", "noticeFacts", "opsInboxQueues", "createTicketCheckout", "refundTicketsBatch"];
const WEBHOOK = ["recordGatewayEvent"];
const all = BillingService.methods.map((x) => x.localName);
const OPEN = all.filter((x) => !(x in STAFF_WRITES) && !STAFF_READS.includes(x) && !SERVICE_CALLS.includes(x) && !WEBHOOK.includes(x));

async function reason(p: Promise<unknown>): Promise<string | null> {
  try {
    await p;
    return null;
  } catch (e) {
    if (e instanceof ConnectError) return refusalReason(e) ?? `code:${e.code}`;
    throw e;
  }
}

describe("every method is classified", () => {
  it("staff writes, staff reads, service calls, the webhook and the rest cover the contract exactly once", () => {
    const listed = [...Object.keys(STAFF_WRITES), ...STAFF_READS, ...SERVICE_CALLS, ...WEBHOOK, ...OPEN].sort();
    expect(new Set(listed).size).toBe(listed.length);
    expect(listed).toEqual([...all].sort());
    expect(Object.keys(callers).sort()).toEqual([...all].sort());
    expect(OPEN.sort()).toEqual(
      [
        "billingOverview",
        "cancelCheckout",
        "cancelSubscription",
        "checkoutSession",
        "completeSimulatedCheckout",
        "completeSimulatedTicketCheckout",
        "confirmHostPayoutAccount",
        "createAddOnCheckout",
        "createCheckout",
        "createInvoiceCheckout",
        "disputeHireFee",
        "eventPayoutStatement",
        "hostPayoutAccount",
        "invoiceDocument",
        "mayUseSimulated",
        "myEntitlements",
        "orgPlan",
        "publicPlans",
        "publicPricingExtras",
        "requestLicence",
        "requireEntitlement",
        "saveBillingDetails",
        "saveHostPayoutAccount",
        "schedulePlanChange",
        "startTrial",
        "ticketCheckoutSession",
        "uniSponsorship",
      ].sort(),
    );
  });
});

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const b = () => env().client(BillingService);

    describe("callers", () => {
      it("service calls are their caller's; market's BillingSubjects is billing's alone", async () => {
        expect(await reason(b().consumeQuota({ subjectId: crypto.randomUUID(), key: "contact.credits", amount: 1 }, env().call()))).toBe("caller_not_allowed");
        expect(await reason(b().noticeFacts({ subjectsJson: "[]" }, env().call()))).not.toBeNull();
        expect(await reason(b().opsInboxQueues({}, env().call()))).not.toBeNull();
        expect(JSON.parse((await env().client(BillingService, "notify").noticeFacts({ subjectsJson: JSON.stringify([{ subject_type: "user", subject_id: NU.id }]) }, env().call())).json)).toEqual({ readers: { [NU.id]: [NU.id] } });
        expect(await reason(env().client(MarketService).billingSubjects({ orgIds: [], universityIds: [], userId: "", query: "" }, env().call()))).not.toBeNull();
        expect(JSON.parse((await env().client(MarketService, "billing").billingSubjects({ orgIds: [], universityIds: [], userId: "", query: "" }, env().call())).json)).toMatchObject({ seat: { org: null, university: null } });
      });
    });

    describe("staff methods", () => {
      it("students and staff without two-factor are refused every staff method", async () => {
        const s = await h.student("Sami Refused");
        const acc = await h.account({ role: "student", fullName: "Asma Nofactor", staffRoles: ["accounts"], aal2: false });
        const accounts = await h.staff("Aliya Accounts", ["accounts"]);
        for (const token of [s.token, acc.token]) {
          expect(await reason(b().opsRevenue({}, h.read(token)))).toBe("accounts_staff_only_with_two_factor_on");
          expect(await reason(b().opsGrant({ subjectType: "user", subjectId: s.id, key: "cv.pdf_export", valueJson: "true", endsAt: "", reason: "Test" }, h.as(token)))).toBe("accounts_staff_only_with_two_factor_on");
          expect(await reason(b().opsBillingTasks({}, h.read(token)))).toBe("accounts_staff_only_with_two_factor_on");
          expect(await reason(b().opsPlans({}, h.read(token)))).toBe("staff_only_with_two_factor_on");
          expect(await reason(b().opsSetPlanPrice({ planId: "student_pro_monthly", pricePkr: 449, reason: "Test price" }, h.as(token)))).toBe("super_admins_only_with_two_factor_on");
        }
        // Accounts staff are not super admins: plan prices stay refused.
        expect(await reason(b().opsSetPlanPrice({ planId: "student_pro_monthly", pricePkr: 449, reason: "Test price" }, h.as(accounts.token)))).toBe("super_admins_only_with_two_factor_on");
        expect(await reason(b().opsPlans({}, h.read(accounts.token)))).toBeNull();
      });

      it("each staff write leaves an audit row with the state before and after, in its transaction, copied to trust", async () => {
        const boss = await h.staff("Sara Audit", ["super_admin", "accounts"]);
        await h.portalsOn(boss);
        const { orgId, admin } = await h.organisation("Kestrel Audit Pay", "kestrel-audit-pay.test", boss);
        const as = (p = boss) => h.as(p.token);
        const ends = new Date(Date.now() + 90 * 86_400_000).toISOString();

        const { grantId } = await b().opsGrant({ subjectType: "org", subjectId: orgId, key: "api.access", valueJson: "true", endsAt: ends, reason: "Launch partner" }, as());
        await b().opsRevokeGrant({ grantId, reason: "Partner ended" }, as());
        await b().opsQuotaOverride({ subjectType: "org", subjectId: orgId, key: "contact.credits", used: 3, reason: "Goodwill reset" }, as());
        const { subscriptionId } = await b().opsCompPlan({ subjectType: "org", subjectId: orgId, planId: "recruiter_growth_yearly", months: 6, reason: "Launch partner", poNumber: "PO-1" }, as());
        await b().opsEndSubscription({ subscriptionId, reason: "Contract ended" }, as());

        const owner = await h.owner("Uma Audit", boss);
        await b().requestLicence({ level: "growth", note: "For the careers office" }, as(owner));
        const tasks = h.json<{ id: string; kind: string }[]>(await b().opsBillingTasks({}, h.read(boss.token)));
        await b().opsCloseTask({ taskId: tasks.find((t) => t.kind === "licence_request")!.id, note: "Talked to them" }, as());
        const { invoiceId } = await b().opsIssueLicence({ universityId: NU.id, level: "growth", starts: "", poNumber: "PO-77", reason: "Signed contract" }, as());
        await b().opsMarkInvoicePaid({ invoiceId, reference: "HBL-0001", reason: "Transfer arrived" }, as());
        const uni = h.json<{ payments: { id: string }[] }>(await b().opsBillingSubject({ subjectType: "university", subjectId: NU.id }, h.read(boss.token)));
        await b().opsRefund({ paymentId: uni.payments[0]!.id, amount: 1000, reason: "Goodwill" }, as());

        // Two hires market recorded: one fee voided by staff, one resolved.
        for (const kind of ["intern", "full_time"])
          await w.market.begin((tx) =>
            appendEvents(tx, [{ type: "hire.recorded", subjects: [orgId], payload: { hire_id: crypto.randomUUID(), org_id: orgId, student_id: crypto.randomUUID(), job_id: crypto.randomUUID(), job_type: kind, kind, hired_by: admin.id, hired_at: new Date().toISOString() } }]),
          );
        await h.settle();
        const org = h.json<{ hire_fees: { id: string; invoice_id: string; kind: string }[] }>(await b().opsBillingSubject({ subjectType: "org", subjectId: orgId }, h.read(boss.token)));
        await b().opsVoidInvoice({ invoiceId: org.hire_fees.find((f) => f.kind === "intern")!.invoice_id, reason: "Issued in error" }, as());
        await b().opsResolveHireFee({ feeId: org.hire_fees.find((f) => f.kind === "full_time")!.id, outcome: "waived", reason: "Agreed, waived" }, as());
        await b().opsSetTaxRate({ province: "Punjab", label: "Punjab sales tax on services", rate: 0.16, effectiveFrom: new Date().toISOString().slice(0, 10), reason: "Accountant advice" }, as());

        await setBeta(w, false);
        const s = await h.student("Bilal Simulated");
        await h.buy(s, "user", "student_pro_monthly");
        const sub = h.json<{ subscriptions: { id: string }[] }>(await b().opsBillingSubject({ subjectType: "user", subjectId: s.id }, h.read(boss.token)));
        await b().opsSimulate({ subscriptionId: sub.subscriptions[0]!.id, action: "fail_next", reason: "Testing renewals" }, as());
        await b().opsSetPlanPrice({ planId: "student_pro_monthly", pricePkr: 449, reason: "New price" }, as());
        await b().opsDecideTicketPayout({ action: "pause_host", batchId: "", hostType: "org", hostId: orgId, reason: "Audit check" }, as());
        await h.settle();

        const rows = await billingAudit(w);
        for (const [method, action] of Object.entries(STAFF_WRITES)) {
          const row = rows.find((r) => r.action === action);
          expect([method, Boolean(row), row && "before" in row, row?.after != null]).toEqual([method, true, true, true]);
        }
        const copied = await auditRowsOf(w, "billing");
        expect(new Set(copied.map((r) => r.action))).toEqual(new Set(rows.map((r) => r.action)));
        // A refused staff write leaves no row.
        const before = rows.length;
        expect(await reason(b().opsRevokeGrant({ grantId, reason: "Again" }, as()))).toBe("grant_not_found");
        expect((await billingAudit(w)).length).toBe(before);
      });
    });
  },
  billingWorld((x) => (w = x), worlds),
);
