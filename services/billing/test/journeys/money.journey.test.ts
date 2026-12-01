/**
 * Billing journeys on both transports, mirroring the stack's tests/e2e/billing.spec.ts and tests/worker/billing-
 * webhooks.test.ts with the simulated gateway (the W12 done-when: entitlement checks, the simulated gateway and
 * invoices; the webhook concurrency is test/journeys/concurrency.journey.test.ts):
 *
 * - a student tries Pro, pays on the simulated checkout and gets a receipt; Student Pro reaches content, credentials
 *   and market through entitlement.changed; a failed payment charges nothing;
 * - an organisation is refused paid actions on Explore, buys Starter with Sindh's sales tax and contact credits, and
 *   the paid actions it was refused now succeed; market counts credits from billing's period;
 * - the saved card renews at the period end; a declined renewal goes past due and its retry succeeds; a staff refund
 *   ends what it bought, with a credit note;
 * - staff issue a university licence (market's university keys, the licence year), revenue never counts test money;
 * - a hire market records invoices the fee; an overdue fee stops contact credits until it is paid;
 * - a sponsoring licence gives the university's students Student Pro;
 * - a deleted account's grants go, its documents stay with the id cleared, and billing confirms the deletion.
 */
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { ConnectError } from "@connectrpc/connect";
import { appendEvents, refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { contentEntitlementsOf } from "../../../content/test/contract/world";
import { credentialsEntitlementsOf } from "../../../credentials/test/contract/world";
import { marketEntitlementsOf, marketPeriodOf } from "../../../market/test/world";
import { capturesOf, signalsOf } from "../../../trust/test/world";
import { signSimulated, simulatedWebhook } from "../../src/domain/gateways/simulated";
import { helpers } from "../contract/helpers";
import { billingWorld, HOSTED, NU, stopWorlds, type BillingWorld } from "../contract/world";
import { grantsOf, hireFeesOf, invoicesOf, publishedOf, runBillingJob, subscriptionsOf, takeQueued } from "../world";

const worlds: BillingWorld[] = [];
let w: BillingWorld;
afterAll(() => stopWorlds(worlds));

async function reason(p: Promise<unknown>): Promise<string | null> {
  try {
    await p;
    return null;
  } catch (e) {
    if (e instanceof ConnectError) return refusalReason(e) ?? `code:${e.code}`;
    throw e;
  }
}

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const b = () => env().client(BillingService);
    const notices = async (token: string) =>
      (await env().client(NotifyService).myNotifications({ before: "", limit: 50 }, h.read(token))).notifications.map((n) => ({ type: n.type, data: JSON.parse(n.dataJson) as Record<string, unknown> }));
    const job = async (kind: string, payload: Record<string, unknown> = {}) => {
      await runBillingJob(w, env().host, kind, payload);
      await h.settle();
    };
    const pastPeriod = (subjectId: string) => w.billing`
      update billing.subscriptions set current_period_start = now() - interval '31 days', current_period_end = now() - interval '1 minute'
       where subject_id = ${subjectId} and status in ('active', 'trialing')`;

    describe("students", () => {
      it("a student tries Pro, pays on the simulated checkout and gets a receipt; Student Pro reaches every copy", async () => {
        const s = await h.student("Amna Payer");
        expect(await contentEntitlementsOf(w.content, s.id)).toEqual({});
        const { subscriptionId } = await b().startTrial({}, h.as(s.token));
        await h.settle();
        expect(subscriptionId).not.toBe("");
        expect(await contentEntitlementsOf(w.content, s.id)).toMatchObject({ "insights.post_survey": true });
        expect(await credentialsEntitlementsOf(w.credentials, s.id)).toMatchObject({ "cv.pdf_export": true, "cv.templates": 5, "cv.refresh_on_demand": true });
        expect(await marketEntitlementsOf(w, s.id)).toMatchObject({ "privacy.viewer_names": true, "privacy.record_viewers": true });
        expect(await reason(b().startTrial({}, h.as(s.token)))).toBe("you_already_have_student_pro");
        // Cancelling the trial ends it now: every copy goes back to free.
        await b().cancelSubscription({ subject: "user", resume: false }, h.as(s.token));
        await h.settle();
        expect(await contentEntitlementsOf(w.content, s.id)).toEqual({});
        expect(await credentialsEntitlementsOf(w.credentials, s.id)).toEqual({});
        expect(await reason(b().startTrial({}, h.as(s.token)))).toBe("you_ve_already_used_your_free_trial");

        const c = await h.checkout(s, "user", "student_pro_monthly");
        expect(c).toMatchObject({ amount: 399, currency: "PKR", quote: { total: 399, tax_total: 0, document: "receipt" } });
        expect(c.redirect).toBe(`http://localhost:3000/billing/checkout/${c.session_id}`);
        expect(h.json(await b().checkoutSession({ sessionId: c.session_id }, h.read(s.token)))).toMatchObject({ status: "open", title: "Student Pro · monthly", return_to: "/settings/billing" });
        expect(await h.complete(s, c.session_id)).toBe("paid");
        const overview = h.json<{ subscription: { status: string; saved_card: boolean }; invoices: { number: string; kind: string; live: boolean }[]; payments: unknown[] }>(
          await b().billingOverview({ subject: "user" }, h.read(s.token)),
        );
        expect(overview.subscription).toMatchObject({ status: "active", saved_card: true });
        expect(overview.invoices).toEqual([expect.objectContaining({ kind: "receipt", live: false, number: expect.stringMatching(/^TEST-\d{4}-\d{6}$/) })]);
        const doc = h.json<{ bill_to: Record<string, unknown>; draft_reasons: string[] }>(await b().invoiceDocument({ invoiceId: (overview.invoices[0] as unknown as { id: string }).id }, h.read(s.token)));
        expect(doc.bill_to).toEqual({ name: "Amna Payer", email: s.email });
        expect(doc.draft_reasons).toEqual(["test_mode", "company_details_missing"]);
        expect(await contentEntitlementsOf(w.content, s.id)).toMatchObject({ "insights.post_survey": true });
        expect((await notices(s.token)).map((n) => n.type)).toEqual(expect.arrayContaining(["billing_trial_started", "billing_subscription_ended", "billing_payment_succeeded"]));
        expect((await notices(s.token)).find((n) => n.type === "billing_payment_succeeded")!.data).toMatchObject({ amount: 399, currency: "PKR", title: "Student Pro", live: false, subject: "user" });
        // Analytics: the trial and the plan started (trust's subscription_started; a trial that ends is expired, not
        // cancelled, so the stack captured no subscription_cancelled for it).
        const captured = (await capturesOf(w)).map((c) => String(c.message["event"]));
        expect(captured.filter((e) => e === "subscription_started").length).toBeGreaterThanOrEqual(2);
      });

      it("a failed simulated payment charges nothing", async () => {
        const s = await h.student("Bilal Declined");
        const c = await h.checkout(s, "user", "student_pro_yearly");
        expect(await h.complete(s, c.session_id, "failed")).toBe("checkout_failed");
        expect(h.json(await b().checkoutSession({ sessionId: c.session_id }, h.read(s.token)))).toMatchObject({ status: "failed", failure_reason: "card_declined" });
        expect(await invoicesOf(w, s.id)).toEqual([]);
        expect(await grantsOf(w, s.id)).toEqual([]);
        expect((await notices(s.token)).map((n) => n.type)).toContain("billing_payment_failed");
        // Another student can neither see nor pay someone else's session.
        const other = await h.student("Sana Other");
        expect(await reason(b().checkoutSession({ sessionId: c.session_id }, h.read(other.token)))).toBe("checkout_not_found");
        expect(await reason(b().completeSimulatedCheckout({ sessionId: c.session_id, outcome: "paid" }, h.as(other.token)))).toBe("checkout_not_found");
      });
    });

    describe("organisations", () => {
      it("Explore is refused paid actions; Starter with Sindh's tax and contact credits unlock them; market counts from billing's period", async () => {
        const boss = await h.staff("Sara Orgs", ["super_admin", "accounts"]);
        await h.portalsOn(boss);
        await b().opsSetTaxRate({ province: "Sindh", label: "Sindh sales tax on services", rate: 0.13, effectiveFrom: new Date().toISOString().slice(0, 10), reason: "Accountant advice" }, h.as(boss.token));
        const { orgId, admin } = await h.organisation("Kestrel Pay", "kestrel-pay-journey.test", boss);
        const save = () => h.m().saveSearch({ name: "Python interns", filtersJson: JSON.stringify({ skills: [{ skill: "python", min_level: 2 }] }), frequency: "weekly" }, h.as(admin.token));
        expect(await reason(save())).not.toBeNull();
        expect(await reason(b().requireEntitlement({ key: "recruit.saved_searches" }, h.read(admin.token)))).toBe("not_included_in_your_plan");

        const c = await h.buy(admin, "org", "recruiter_starter_monthly");
        expect(c.quote).toMatchObject({ subtotal: 15000, tax_total: 1950, total: 16950, tax_lines: [{ province: "Sindh", rate: 0.13, amount: 1950 }] });
        expect(await reason(b().requireEntitlement({ key: "recruit.saved_searches" }, h.read(admin.token)))).toBeNull();
        expect(await reason(save())).toBeNull();
        expect(await marketEntitlementsOf(w, orgId)).toMatchObject({ "org.plan": "starter", saved_searches: true, "talent.full_profile": true, "contact.credits": 25, "jobs.active_posts": 3 });
        const [sub] = await subscriptionsOf(w, orgId);
        expect((await marketPeriodOf(w, orgId, "contact.credits"))?.getTime()).toBe((await w.billing<{ s: Date }[]>`select current_period_start as s from billing.subscriptions where id = ${sub!.id}`)[0]!.s.getTime());
        const [invoice] = await invoicesOf(w, orgId);
        expect(invoice).toMatchObject({ kind: "invoice", purpose: "subscription", total: "16950.00", status: "paid", live: false });

        const credits = await b().createAddOnCheckout({ kind: "contact_credits", quantity: 10, jobId: "", currency: "PKR", key: `credits-${crypto.randomUUID()}`, origin: "https://app.test" }, h.as(admin.token));
        expect(await h.complete(admin, h.json<{ session_id: string }>(credits).session_id)).toBe("paid");
        expect(await marketEntitlementsOf(w, orgId)).toMatchObject({ "contact.credits": 35 });
        expect(h.json(await b().orgPlan({}, h.read(admin.token)))).toMatchObject({ plan: "starter", contact_credits_limit: 35, contact_credits_used: 0, entitlements: { saved_searches: true, "api.access": false } });

        // Upgrading is paid now with the unused time credited; a downgrade waits for the renewal.
        const up = await h.checkout(admin, "org", "recruiter_growth_monthly");
        expect((up.quote["lines"] as { description: string }[]).map((l) => l.description)).toEqual(["Growth (monthly)", "Unused time on your current plan"]);
        expect(await reason(b().schedulePlanChange({ subject: "org", planId: "recruiter_growth_monthly" }, h.as(admin.token)))).toBe("upgrades_are_paid_now_at_checkout");
        await b().schedulePlanChange({ subject: "org", planId: "free" }, h.as(admin.token));
        await h.settle();
        expect((await capturesOf(w)).map((c) => String(c.message["event"]))).toContain("subscription_cancelled");
        expect(h.json<{ subscription: { cancel_at_period_end: boolean } }>(await b().billingOverview({ subject: "org" }, h.read(admin.token))).subscription.cancel_at_period_end).toBe(true);
      });

      it("the saved card renews at the period end; a declined renewal goes past due and the retry succeeds; a refund ends it", async () => {
        const boss = await h.staff("Sara Renew", ["super_admin", "accounts"]);
        await h.portalsOn(boss);
        const { orgId, admin } = await h.organisation("Kestrel Renew", "kestrel-renew.test", boss);
        const bought = await h.buy(admin, "org", "recruiter_starter_monthly");
        await pastPeriod(orgId);
        await job("billing-tick");
        const [charge] = await takeQueued(w, "billing-charge");
        // The renewal charges what the plan costs with today's tax, as the first payment did.
        expect(charge).toMatchObject({ kind: "charge", gateway: "simulated", amount: bought.amount, currency: "PKR", simulate_fail: false });
        await job("billing-charge", charge!);
        expect((await subscriptionsOf(w, orgId))[0]).toMatchObject({ status: "active" });
        expect((await invoicesOf(w, orgId)).length).toBe(2);

        const [sub] = await subscriptionsOf(w, orgId);
        await b().opsSimulate({ subscriptionId: sub!.id, action: "fail_next", reason: "Testing renewals" }, h.as(boss.token));
        await b().opsSimulate({ subscriptionId: sub!.id, action: "renew_now", reason: "Testing renewals" }, h.as(boss.token));
        const [failing] = await takeQueued(w, "billing-charge");
        expect(failing).toMatchObject({ simulate_fail: true });
        await job("billing-charge", failing!);
        expect((await subscriptionsOf(w, orgId))[0]).toMatchObject({ status: "past_due" });
        expect((await notices(admin.token)).find((n) => n.type === "billing_payment_failed")?.data).toMatchObject({ renewal: true, reason: "card_declined" });
        // Still entitled through the grace period.
        expect(await marketEntitlementsOf(w, orgId)).toMatchObject({ saved_searches: true });
        // The card works again (the test switch stays on after a failed charge, as on the stack, until a renewal succeeds).
        await w.billing`update billing.subscriptions set simulate_fail_next = false where id = ${sub!.id}`;
        await b().opsSimulate({ subscriptionId: sub!.id, action: "retry_now", reason: "Testing renewals" }, h.as(boss.token));
        const [retry] = await takeQueued(w, "billing-charge");
        await job("billing-charge", retry!);
        expect((await subscriptionsOf(w, orgId))[0]).toMatchObject({ status: "active" });

        const subject = h.json<{ payments: { id: string; gateway: string }[] }>(await b().opsBillingSubject({ subjectType: "org", subjectId: orgId }, h.read(boss.token)));
        const last = subject.payments[0]!;
        await b().opsRefund({ paymentId: last.id, reason: "Customer asked" }, h.as(boss.token));
        const [refund] = await takeQueued(w, "billing-refund");
        expect(refund).toMatchObject({ kind: "refund", gateway: "simulated", amount: bought.amount });
        await job("billing-refund", refund!);
        expect((await subscriptionsOf(w, orgId))[0]).toMatchObject({ status: "expired", ended_reason: "refunded" });
        expect((await invoicesOf(w, orgId)).filter((i) => i.kind === "credit_note")).toEqual([expect.objectContaining({ total: (-bought.amount).toFixed(2), number: expect.stringMatching(/^TEST-CN-/) })]);
        expect(await marketEntitlementsOf(w, orgId)).toEqual({});
      });

      it("a hire market records invoices the fee; an overdue fee stops contact credits until it is paid", async () => {
        const boss = await h.staff("Sara Fees", ["super_admin", "accounts"]);
        await h.portalsOn(boss);
        const { orgId, admin } = await h.organisation("Kestrel Fees", "kestrel-fees.test", boss);
        await b().opsGrant({ subjectType: "org", subjectId: orgId, key: "contact.credits", valueJson: "20", endsAt: new Date(Date.now() + 30 * 86_400_000).toISOString(), reason: "Launch partner" }, h.as(boss.token));
        await h.settle();
        expect(await marketEntitlementsOf(w, orgId)).toMatchObject({ "contact.credits": 20 });
        await w.market.begin((tx) =>
          appendEvents(tx, [{ type: "hire.recorded", subjects: [orgId], payload: { hire_id: crypto.randomUUID(), org_id: orgId, student_id: crypto.randomUUID(), job_id: crypto.randomUUID(), job_type: "full_time", kind: "full_time", hired_by: admin.id, hired_at: new Date().toISOString() } }]),
        );
        await h.settle();
        expect(await hireFeesOf(w, orgId)).toEqual([{ kind: "full_time", amount: "30000.00", status: "invoiced" }]);
        const fee = (await notices(admin.token)).find((n) => n.type === "billing_hire_fee");
        expect(fee?.data).toMatchObject({ amount: 30000, kind: "full_time", subject: "org" });

        await w.billing`update billing.hire_fees set due_at = now() - interval '1 day' where org_id = ${orgId}`;
        await job("billing-tick");
        expect(await marketEntitlementsOf(w, orgId)).not.toHaveProperty("contact.credits");
        expect((await notices(admin.token)).map((n) => n.type)).toContain("billing_hire_fee_overdue");
        const [inv] = await invoicesOf(w, orgId);
        const id = h.json<{ invoices: { id: string; number: string }[] }>(await b().billingOverview({ subject: "org" }, h.read(admin.token))).invoices.find((i) => i.number === inv!.number)!.id;
        await b().opsMarkInvoicePaid({ invoiceId: id, reference: "MCB-0099", reason: "Transfer arrived" }, h.as(boss.token));
        await h.settle();
        expect(await marketEntitlementsOf(w, orgId)).toMatchObject({ "contact.credits": 20 });
        expect(await hireFeesOf(w, orgId)).toEqual([{ kind: "full_time", amount: "30000.00", status: "paid" }]);
        // A plan that waives fees: the next hire is waived.
        await b().opsGrant({ subjectType: "org", subjectId: orgId, key: "hire_fee.waived", valueJson: "true", endsAt: new Date(Date.now() + 30 * 86_400_000).toISOString(), reason: "Growth contract" }, h.as(boss.token));
        await w.market.begin((tx) =>
          appendEvents(tx, [{ type: "hire.recorded", subjects: [orgId], payload: { hire_id: crypto.randomUUID(), org_id: orgId, student_id: crypto.randomUUID(), job_id: crypto.randomUUID(), job_type: "internship", kind: "intern", hired_by: admin.id, hired_at: new Date().toISOString() } }]),
        );
        await h.settle();
        expect((await hireFeesOf(w, orgId)).map((f) => f.status)).toEqual(["paid", "waived"]);
      });
    });

    describe("universities and staff", () => {
      it("a licence gives market the university's keys from its licence year; sponsorship gives students Pro; revenue ignores test money", async () => {
        const boss = await h.staff("Sara Licence", ["super_admin", "accounts"]);
        await h.portalsOn(boss);
        const finalYear = new Date().getUTCFullYear() + (new Date().getUTCMonth() >= 8 ? 1 : 0);
        const senior = await h.student("Zara Final", { year: finalYear });
        const junior = await h.student("Omar Second", { year: finalYear + 2 });
        const owner = await h.owner("Uma Licence", boss);
        await b().requestLicence({ level: "campus", note: "Every student" }, h.as(owner.token));
        const { invoiceId } = await b().opsIssueLicence({ universityId: NU.id, level: "growth", starts: "", poNumber: "PO-2026-01", reason: "Signed contract" }, h.as(boss.token));
        await h.settle();
        expect(await marketEntitlementsOf(w, NU.id)).toMatchObject({ "uni.plan": "growth", "uni.dashboard": "full", "uni.dashboard_full": true, "uni.job_fairs": 1, "uni.hackathons": 2, "uni.admin_seats": 5 });
        expect(await marketPeriodOf(w, NU.id, "uni.job_fairs")).not.toBeNull();
        expect(h.json<{ subscription: { gateway: string; payment_method: string } }>(await b().billingOverview({ subject: "university" }, h.read(owner.token))).subscription).toMatchObject({ gateway: "manual", payment_method: "bank_transfer" });
        expect(h.json<{ po_number: string; pay_by_bank: boolean; status: string }>(await b().invoiceDocument({ invoiceId }, h.read(owner.token)))).toMatchObject({ po_number: "PO-2026-01", pay_by_bank: true, status: "issued" });
        expect(await reason(b().invoiceDocument({ invoiceId }, h.read(senior.token)))).toBe("invoice_not_found");

        // Growth sponsors the final year only.
        await job("sponsorship-sync");
        expect(await grantsOf(w, senior.id)).toEqual(expect.arrayContaining([{ key: "student.plan", value: "pro", source: "sponsorship" }]));
        expect(await grantsOf(w, junior.id)).toEqual([]);
        expect(await credentialsEntitlementsOf(w.credentials, senior.id)).toMatchObject({ "cv.pdf_export": true });
        expect((await notices(senior.token)).find((n) => n.type === "billing_sponsorship_started")?.data).toMatchObject({ university: NU.name, paying: false });
        expect(h.json<{ sponsored: { university: string } | null }>(await b().billingOverview({ subject: "user" }, h.read(senior.token))).sponsored).toMatchObject({ university: NU.name });
        expect(h.json(await b().uniSponsorship({}, h.read(owner.token)))).toMatchObject({ plan: "growth", final_year: finalYear, sponsored_level: "final_year" });

        // Revenue counts live money only; staff readiness never prints a secret.
        const revenue = h.json<{ mrr: Record<string, unknown>; test_payments_30_days: number }>(await b().opsRevenue({}, h.read(boss.token)));
        expect(revenue.mrr).toEqual({});
        const activity = await b().opsGatewayActivity({}, h.read(boss.token));
        expect(h.json<{ readiness: { id: string; configured: boolean }[] }>(activity).readiness.map((r) => [r.id, r.configured])).toEqual([
          ["simulated", true],
          ["safepay", false],
          ["paddle", false],
        ]);
        expect(activity.json).not.toContain(w.simulatedSecret);
        expect(h.json<{ kind: string }[]>(await b().opsBillingTasks({}, h.read(boss.token))).map((t) => t.kind)).not.toContain("licence_request");
      });

      it("a deleted account's grants go; its documents stay with the id cleared; billing confirms the deletion", async () => {
        const s = await h.student("Dana Deleted");
        await h.buy(s, "user", "student_pro_monthly");
        expect((await invoicesOf(w, s.id)).length).toBe(1);
        await w.sql.begin((tx) => appendEvents(tx, [{ type: "user.deleted", subjects: [s.id], payload: { user_id: s.id } }]));
        await h.settle();
        expect(await grantsOf(w, s.id)).toEqual([]);
        expect(await publishedOf(w, s.id)).toEqual({});
        expect(await invoicesOf(w, s.id)).toEqual([]);
        const [kept] = await w.billing<{ n: number }[]>`select count(*)::int as n from billing.invoices where subject_id is null and bill_to->>'email' = ${s.email}`;
        expect(kept!.n).toBe(1);
        const [confirmed] = await w.billing<{ n: number }[]>`select count(*)::int as n from platform.events where type = 'user.deletion_confirmed' and ${s.id}::uuid = any(subjects)`;
        expect(confirmed!.n).toBeGreaterThan(0);
      });
    });

    describe("gateway webhooks (web forwards the raw body and headers)", () => {
      it("a signed event is stored and applied once; a replay changes nothing; tampered, unsigned or stale ones are refused and signalled", async () => {
        const s = await h.student("Webhook Payer");
        const c = await h.checkout(s, "user", "student_pro_monthly");
        const hook = await simulatedWebhook(w.simulatedSecret, "payment.succeeded", { session_id: c.session_id, payment_id: "pay_hook_1", amount: 399, currency: "PKR", method: "card", saved_method_ref: "pm_hook" });
        const send = (body: string, headers: Headers, gateway = "simulated") =>
          b().recordGatewayEvent({ gateway, rawBody: new TextEncoder().encode(body), headersJson: JSON.stringify(Object.fromEntries(headers)) }, h.as(s.token));
        expect(await send(hook.body, hook.headers)).toMatchObject({ status: 200, outcome: "ok", stored: 1, duplicates: 0 });
        expect(await send(hook.body, hook.headers)).toMatchObject({ status: 200, outcome: "ok", stored: 0, duplicates: 1 });
        await h.settle();
        expect((await subscriptionsOf(w, s.id))[0]).toMatchObject({ status: "active", plan_id: "student_pro_monthly" });
        const before = await signalsOf(w, "billing_webhook_rejected");
        const tampered = new Headers(hook.headers);
        tampered.set("x-simulated-signature", await signSimulated("z".repeat(48), hook.body, Math.floor(Date.now() / 1000)));
        expect(await send(hook.body, tampered)).toMatchObject({ status: 401, outcome: "refused", errorCode: "bad_signature" });
        expect(await send(hook.body, new Headers())).toMatchObject({ status: 401, errorCode: "missing_signature" });
        const stale = await simulatedWebhook(w.simulatedSecret, "payment.failed", { session_id: c.session_id }, Date.now() - 10 * 60_000);
        expect(await send(stale.body, stale.headers)).toMatchObject({ status: 401, errorCode: "stale" });
        expect(await send(hook.body, hook.headers, "safepay")).toMatchObject({ status: 404, errorCode: "gateway_disabled" });
        expect(await send(hook.body, hook.headers, "stripe")).toMatchObject({ status: 404, errorCode: "unknown_gateway" });
        await h.settle();
        expect(await signalsOf(w, "billing_webhook_rejected")).toBe(before + 5);
        expect((await invoicesOf(w, s.id)).length).toBe(1);
      });
    });

    describe("what only the web can check (W13)", () => {
      it.todo("W13: /billing/checkout/[session] (the simulated gateway's page) and /billing/return/[session] polling the session, never the redirect");
      it.todo("W13: the upgrade sheet on a payment_required refusal (PT402), and no checkout link anywhere while the portals and billing are off");
      it.todo("W13: /settings/billing, /org/billing and /uni/billing from BillingOverview (members, live and paused posts from market's pages)");
      it.todo("W13: /ops/billing (search, subject, grants, comp plans, licences, refunds, tasks, revenue, gateway readiness) and /ops/config/plans");
      it.todo("W13: the invoice, receipt and credit-note PDF rendered from InvoiceDocument (DRAFT while a test or while company details are missing)");
      it.todo("W13: /api/billing/webhook/[gateway] forwarding the raw body and headers to RecordGatewayEvent and answering with its status");
    });
  },
  billingWorld((x) => (w = x), worlds),
);

