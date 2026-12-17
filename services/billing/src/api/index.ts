import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import * as B from "@skilient/contracts/billing/v1/billing_pb";
import { callOf } from "@skilient/platform";
import { z } from "zod";
import type { Subject } from "../domain/entitlements";
import { adapterFor, gatewayFor, readiness, simulatedAllowed } from "../domain/gateways/config";
import { newSimulatedPaymentId, simulatedWebhook } from "../domain/gateways/simulated";
import type { Currency } from "../domain/gateways/types";
import { refused } from "../refusals";
import * as A from "../store/account";
import * as C from "../store/checkout";
import { config, keyOf } from "../store/db";
import * as E from "../store/entitlements";
import * as O from "../store/ops";
import * as P from "../store/pages";
import { billTo, subjectName, type Parties } from "../store/parties";
import * as T from "../store/tickets";
import { apply, receive } from "../store/webhooks";
import { id, isReader, isStaffCaller, json, me, obj, onward, optId, partiesFor, staff, subjectOf, subjectType, userOf, write, type ApiDeps } from "./util";

export type { ApiDeps } from "./util";

const Amount = z.number().int().min(-100000).max(100000);
const time = (s: string) => (s === "" ? null : parse(z.iso.datetime({ offset: true }).or(z.iso.date()), s));
function parse<T>(schema: z.ZodType<T>, v: unknown): T {
  const r = schema.safeParse(v);
  if (!r.success) throw refused("invalid_input");
  return r.data;
}

/** May this caller use the simulated gateway here (the stack's simulated-in-production rule and `may_use_simulated`)? */
async function maySimulate(deps: ApiDeps, ctx: HandlerContext): Promise<boolean> {
  if (!deps.production) return true;
  if (await isStaffCaller(deps, ctx, null)) return true;
  const testers = await config<string[]>(deps.sql, "billing.simulated_testers");
  return Array.isArray(testers) && testers.includes(userOf(ctx)?.id ?? "");
}

/** The gateway for a currency, or the stack's refusal (no gateway configured; simulated refused for this person). */
async function chooseGateway(deps: ApiDeps, ctx: HandlerContext, currency: Currency): Promise<string> {
  const g = await deps.gateways();
  const choice = gatewayFor(g, currency);
  if (!choice.ok) throw refused(choice.reason === "not_configured" ? "not_configured" : "simulated_refused");
  if (choice.gateway === "simulated" && !(await maySimulate(deps, ctx))) throw refused("simulated_refused");
  return choice.gateway;
}

/** Opens the gateway's page for a session just made (the simulated one is our own page; web builds its URL). */
async function redirectFor(deps: ApiDeps, gateway: string, s: C.Opened, origin: string, home: string, recurring: boolean, description: string): Promise<string> {
  const adapter = adapterFor(await deps.gateways(), gateway);
  if (!adapter) throw refused("not_configured");
  try {
    const opened = await adapter.createSession({
      sessionId: s.session_id,
      amount: s.amount,
      currency: s.currency,
      description,
      returnUrl: `${origin}/billing/return/${s.session_id}`,
      cancelUrl: `${origin}${home}`,
      recurring,
    });
    return opened.redirectUrl;
  } catch {
    throw refused("gateway_error");
  }
}
const HOME: Record<Subject, string> = { user: "/settings/billing", org: "/org/billing", university: "/uni/billing" };
const ORIGIN = z.url().max(200);

/** Names for `$name:` placeholders in staff documents (one ProfileCards call). */
async function fillNames<T>(deps: ApiDeps, ctx: HandlerContext, doc: T): Promise<T> {
  const ids = new Set<string>();
  const walk = (v: unknown) => {
    if (typeof v === "string" && v.startsWith("$name:")) ids.add(v.slice(6));
    else if (Array.isArray(v)) v.forEach(walk);
    else if (v && typeof v === "object") Object.values(v).forEach(walk);
  };
  walk(doc);
  if (ids.size === 0) return doc;
  const cards = await deps.ports.cards([...ids], onward(ctx)).catch(() => new Map());
  const fill = (v: unknown): unknown =>
    typeof v === "string" && v.startsWith("$name:") ? ((cards.get(v.slice(6)) as { name?: string } | undefined)?.name ?? null) : Array.isArray(v) ? v.map(fill) : v && typeof v === "object" ? Object.fromEntries(Object.entries(v).map(([k, x]) => [k, fill(x)])) : v;
  return fill(doc) as T;
}

export function createApi(deps: ApiDeps): ServiceImpl<typeof B.BillingService> {
  const { sql } = deps;
  const known = (p: Parties, type: Subject, sid: string) => subjectName(p, type, sid) !== null;
  return {
    // ---- Entitlements ----
    async myEntitlements(req, ctx) {
      const s = await subjectOf(deps, ctx, req.subject, "read");
      return { json: json({ ...(await E.effective(sql, s.type, s.id)), subject_type: s.type, subject_id: s.id }) };
    },
    async requireEntitlement(req, ctx) {
      const k = await keyOf(sql, req.key);
      if (!k) throw refused("this_isn_t_included_in_any_plan");
      const s = await subjectOf(deps, ctx, k.subject, "read");
      if (k.subject === "org" && !s.parties.subjects.seat.org?.verified) throw refused("your_organisation_isn_t_verified_yet");
      await E.requireEntitlement(sql, s.type, s.id, k.key);
      return {};
    },
    async orgPlan(_req, ctx) {
      const s = await subjectOf(deps, ctx, "org", "read");
      return { json: json(await P.orgPlan(sql, s.id, s.parties.subjects.orgs[s.id] ?? null)) };
    },
    async uniSponsorship(_req, ctx) {
      const user = userOf(ctx);
      const first = await partiesFor(deps, ctx, {});
      const s = await subjectOf(deps, ctx, "university", "read", first);
      void user;
      const facts = await deps.ports.universityFacts([s.id], onward(ctx)).catch(() => new Map());
      const u = first.subjects.universities[s.id];
      return { json: json(await P.uniSponsorship(sql, s.id, { claimed: u?.claimed ?? true, facts: facts.get(s.id) ?? null, requests: u?.final_year_requests ?? [] })) };
    },

    // ---- Quotas (market) ----
    async consumeQuota(req, ctx) {
      const subject = id(req.subjectId);
      const k = await keyOf(sql, req.key);
      return write(deps, ctx, B.ConsumeQuotaRequestSchema, B.ConsumeQuotaResponseSchema, req, async (tx) => {
        if (k?.key === "contact.credits") {
          const [late] = await tx`select 1 from billing.hire_fees where org_id = ${subject} and status = 'invoiced' and due_at < now()`;
          if (late) throw refused("pay_the_overdue_hiring_fee_invoice_before_sendin");
        }
        return { remaining: await E.consume(tx, k?.subject ?? "org", subject, req.key, req.amount) };
      });
    },
    async releaseQuota(req, ctx) {
      const subject = id(req.subjectId);
      const k = await keyOf(sql, req.key);
      return write(deps, ctx, B.ReleaseQuotaRequestSchema, B.ReleaseQuotaResponseSchema, req, async (tx) => {
        if (k) await E.release(tx, k.subject, subject, k.key, req.amount);
        return {};
      });
    },

    // ---- Checkout and plans ----
    async createCheckout(req, ctx) {
      const s = await subjectOf(deps, ctx, req.subject, "pay");
      const origin = parse(ORIGIN, req.origin);
      const currency = (req.currency === "USD" ? "USD" : "PKR") as Currency;
      const gateway = await chooseGateway(deps, ctx, currency);
      const card = s.type === "user" ? s.parties.cards.get(s.id) : undefined;
      const state: C.SubjectState = { role: card?.role, verified: s.type === "org" ? s.parties.subjects.seat.org?.verified : undefined };
      return write(
        deps,
        ctx,
        B.CreateCheckoutRequestSchema,
        B.CreateCheckoutResponseSchema,
        req,
        async (tx) => {
          const opened = await C.createCheckout(tx, me(ctx), s.type, s.id, state, { plan: req.planId, currency: req.currency, gateway, key: req.key });
          const redirect = await redirectFor(deps, gateway, opened, origin, HOME[s.type], true, `Skilient ${req.planId.replace(/_/g, " ")}`);
          await tx`update billing.checkout_sessions set gateway_session_ref = coalesce(gateway_session_ref, ${opened.session_id}) where id = ${opened.session_id}`;
          return { json: json(opened), redirectUrl: redirect };
        },
        { storeReply: false },
      );
    },
    async createAddOnCheckout(req, ctx) {
      const s = await subjectOf(deps, ctx, "org", "pay");
      const origin = parse(ORIGIN, req.origin);
      const currency = (req.currency === "USD" ? "USD" : "PKR") as Currency;
      const gateway = await chooseGateway(deps, ctx, currency);
      const org = s.parties.subjects.orgs[s.id];
      const jobs = ((org as unknown as { live_jobs?: { id: string }[] })?.live_jobs ?? []).map((j) => j.id);
      return write(
        deps,
        ctx,
        B.CreateAddOnCheckoutRequestSchema,
        B.CreateAddOnCheckoutResponseSchema,
        req,
        async (tx) => {
          const opened = await C.createAddOnCheckout(tx, me(ctx), s.id, Boolean(s.parties.subjects.seat.org?.verified), jobs, {
            kind: req.kind,
            quantity: req.quantity,
            job: req.jobId === "" ? null : id(req.jobId),
            currency: req.currency,
            gateway,
            key: req.key,
          });
          return { json: json(opened), redirectUrl: await redirectFor(deps, gateway, opened, origin, HOME.org, false, `Skilient ${req.kind.replace(/_/g, " ")}`) };
        },
        { storeReply: false },
      );
    },
    async createInvoiceCheckout(req, ctx) {
      const s = await subjectOf(deps, ctx, req.subject, "pay");
      const origin = parse(ORIGIN, req.origin);
      const gateway = await chooseGateway(deps, ctx, "PKR");
      const invoice = id(req.invoiceId);
      return write(
        deps,
        ctx,
        B.CreateInvoiceCheckoutRequestSchema,
        B.CreateInvoiceCheckoutResponseSchema,
        req,
        async (tx) => {
          const opened = await C.createInvoiceCheckout(tx, me(ctx), s.type, s.id, { invoice, gateway, key: req.key });
          return { json: json(opened), redirectUrl: await redirectFor(deps, gateway, opened, origin, HOME[s.type], false, "Skilient invoice") };
        },
        { storeReply: false },
      );
    },
    async checkoutSession(req, ctx) {
      const sid = id(req.sessionId);
      const row = await C.checkoutSessionRow(sql, sid);
      const type = row?.["subject_type"] as Subject | undefined;
      const sub = String(row?.["subject_id"] ?? "");
      const p = await partiesFor(deps, ctx, type && type !== "user" ? { [type === "org" ? "orgs" : "universities"]: [sub] } : {});
      const user = userOf(ctx);
      return { json: json(C.checkoutSession(row, user?.id ?? null, user?.aal ?? null, (t, x) => isReader(p, user?.id ?? null, t, x))) };
    },
    async cancelCheckout(req, ctx) {
      const sid = id(req.sessionId);
      return write(deps, ctx, B.CancelCheckoutRequestSchema, B.CancelCheckoutResponseSchema, req, async (tx) => {
        await C.cancelCheckout(tx, me(ctx), sid);
        return {};
      });
    },
    async completeSimulatedCheckout(req, ctx) {
      const sid = id(req.sessionId);
      const who = me(ctx);
      const outcome = parse(z.enum(["paid", "failed", "cancelled"]), req.outcome);
      const g = await deps.gateways();
      if (!simulatedAllowed(g) || !(await maySimulate(deps, ctx))) throw refused("simulated_refused");
      const [c] = await sql<{ amount: string; currency: Currency; gateway: string; status: string; purpose: string; created_by: string | null }[]>`
        select amount::text, currency, gateway, status, purpose, created_by::text from billing.checkout_sessions where id = ${sid}`;
      if (!c || c.created_by !== who || c.gateway !== "simulated") throw refused("checkout_not_found");
      const secret = deps.simulatedSecret();
      if (!secret) throw refused("not_configured");
      const data =
        outcome === "paid"
          ? { session_id: sid, payment_id: newSimulatedPaymentId(), amount: Number(c.amount), currency: c.currency, method: "card" as const, ...(c.purpose === "subscription" ? { saved_method_ref: `pm_sim_${sid.slice(0, 8)}` } : {}) }
          : { session_id: sid, ...(outcome === "failed" ? { reason: "card_declined" } : {}) };
      const hook = await simulatedWebhook(secret, outcome === "paid" ? "payment.succeeded" : outcome === "failed" ? "payment.failed" : "checkout.cancelled", data);
      const r = await receive(sql, g, "simulated", hook.body, hook.headers);
      let applied = r.outcome;
      for (const e of r.ids) applied = (await apply(sql, deps.ports, e, onward(ctx))) as typeof applied;
      return { outcome: applied };
    },
    async startTrial(req, ctx) {
      const who = me(ctx);
      const cards = await deps.ports.cards([who], onward(ctx)).catch(() => new Map());
      const card = cards.get(who);
      if (!card?.onboardingComplete) throw refused("finish_onboarding_first");
      return write(deps, ctx, B.StartTrialRequestSchema, B.StartTrialResponseSchema, req, async (tx) => ({ subscriptionId: await A.startTrial(tx, who, card) }));
    },
    async schedulePlanChange(req, ctx) {
      const s = await subjectOf(deps, ctx, req.subject, "pay");
      return write(deps, ctx, B.SchedulePlanChangeRequestSchema, B.SchedulePlanChangeResponseSchema, req, async (tx) => {
        await A.schedulePlanChange(tx, s.type, s.id, req.planId);
        return {};
      });
    },
    async cancelSubscription(req, ctx) {
      const s = await subjectOf(deps, ctx, req.subject, "pay");
      return write(deps, ctx, B.CancelSubscriptionRequestSchema, B.CancelSubscriptionResponseSchema, req, async (tx) => {
        await A.cancelSubscription(tx, s.type, s.id, req.resume);
        return {};
      });
    },
    async saveBillingDetails(req, ctx) {
      const s = await subjectOf(deps, ctx, req.subject, "pay");
      const p = obj(req.json);
      return write(deps, ctx, B.SaveBillingDetailsRequestSchema, B.SaveBillingDetailsResponseSchema, req, async (tx) => {
        await A.saveDetails(tx, s.type, s.id, p);
        return {};
      });
    },
    async requestLicence(req, ctx) {
      const s = await subjectOf(deps, ctx, "university", "pay");
      return write(deps, ctx, B.RequestLicenceRequestSchema, B.RequestLicenceResponseSchema, req, async (tx) => {
        await A.requestLicence(tx, me(ctx), s.id, req.level, req.note);
        return {};
      });
    },
    async disputeHireFee(req, ctx) {
      const s = await subjectOf(deps, ctx, "org", "pay");
      const fee = id(req.feeId);
      return write(deps, ctx, B.DisputeHireFeeRequestSchema, B.DisputeHireFeeResponseSchema, req, async (tx) => {
        await A.disputeHireFee(tx, s.id, fee, req.kind, req.reason);
        return {};
      });
    },
    async billingOverview(req, ctx) {
      const type = subjectType(req.subject);
      const s = await subjectOf(deps, ctx, req.subject, "pay");
      const [sp] = type === "user" ? await sql<{ id: string }[]>`select source_id::text as id from billing.entitlement_grants where subject_id = ${s.id} and source = 'sponsorship' and revoked_at is null limit 1` : [];
      const unis = await (sp || type === "university" ? deps.ports.universityFacts([...(sp ? [sp.id] : []), ...(type === "university" ? [s.id] : [])], onward(ctx)).catch(() => new Map()) : Promise.resolve(new Map()));
      const p = { ...s.parties, unis };
      return { json: json(await P.overview(sql, s.type, s.id, { name: subjectName(p, s.type, s.id), org: p.subjects.orgs[s.id] ?? null, uniName: (u) => unis.get(u)?.name ?? null })) };
    },
    async invoiceDocument(req, ctx) {
      const inv = id(req.invoiceId);
      const user = userOf(ctx);
      const row = await P.invoiceRow(sql, inv);
      const accounts = await isStaffCaller(deps, ctx, "accounts");
      const type = row?.["subject_type"] as Subject | undefined;
      const subject = (row?.["subject_id"] as string | null | undefined) ?? null;
      // Its readers and accounts staff only (the stack's billing_readers, then require_org / require_uni for the rest).
      const p = type && type !== "user" && subject && !accounts ? await partiesFor(deps, ctx, { [type === "org" ? "orgs" : "universities"]: [subject] }) : null;
      const reader = Boolean(type && subject && (type === "user" ? subject === user?.id : p && isReader(p, user?.id ?? null, type, subject)));
      if (!row || !(reader || accounts)) throw refused("invoice_not_found");
      if (!accounts && type !== "user") await subjectOf(deps, ctx, type!, "pay", p ?? undefined);
      return { json: json(P.invoiceDocument(row, true)) };
    },
    async mayUseSimulated(_req, ctx) {
      // Outside production the simulated gateway is open to everyone; in production to staff and invited testers.
      return { allowed: await maySimulate(deps, ctx) };
    },
    async publicPlans() {
      return { json: json(await P.publicPlans(sql)) };
    },
    async publicPricingExtras() {
      const rows = await sql<{ key: string; value: unknown }[]>`
        select key, value from billing.config where key in ('billing.add_ons', 'billing.hire_fees', 'billing.lifecycle')`;
      const byKey = new Map(rows.map((r) => [r.key, r.value]));
      const lifecycle = (byKey.get("billing.lifecycle") as { trial_days?: number } | null | undefined) ?? null;
      return {
        json: json({
          add_ons: byKey.get("billing.add_ons") ?? null,
          hire_fees: byKey.get("billing.hire_fees") ?? null,
          trial_days: lifecycle?.trial_days ?? null,
        }),
      };
    },

    // ---- Gateway webhooks ----
    async recordGatewayEvent(req, ctx) {
      let headers: Headers;
      try {
        headers = new Headers(JSON.parse(req.headersJson || "{}") as Record<string, string>);
      } catch {
        throw refused("invalid_input");
      }
      const r = await receive(sql, await deps.gateways(), req.gateway, new TextDecoder().decode(req.rawBody), headers);
      if (r.outcome !== "ok") {
        const kind = r.outcome === "refused" ? "billing_webhook_rejected" : "billing_webhook_error";
        await deps.ports.signal(kind, onward(ctx)).catch(() => undefined);
        deps.logger.warn("billing.webhook", { action: req.gateway, outcome: r.errorCode });
      }
      for (const e of r.ids) await apply(sql, deps.ports, e, onward(ctx));
      return { status: r.status, outcome: r.outcome, errorCode: r.errorCode, stored: r.stored, duplicates: r.duplicates };
    },

    // ---- Staff ----
    async opsBillingSearch(req, ctx) {
      await staff(deps, ctx, "accounts");
      const q = req.q.trim().toLowerCase();
      if (q.length < 2) return { json: "[]" };
      const uuid = Uuid.safeParse(q).success ? q : null;
      const [matches, p] = await Promise.all([
        deps.ports.studentsByName(q, onward(ctx)).catch(() => [] as string[]),
        partiesFor(deps, ctx, { query: q, ...(uuid ? { users: [uuid], orgs: [uuid], universities: [uuid] } : {}) }),
      ]);
      const users = [...new Set([...matches, ...(uuid && p.cards.has(uuid) ? [uuid] : [])])].slice(0, 40);
      const cards = users.length ? await deps.ports.cards(users, onward(ctx)).catch(() => new Map()) : new Map();
      const out: Record<string, unknown>[] = [];
      for (const u of users) {
        const c = cards.get(u);
        if (c && c.role === "student") out.push({ type: "user", id: u, name: c.name || c.username, detail: `@${c.username}`, plan: await E.value(sql, "user", u, "student.plan") });
      }
      for (const o of p.subjects.matches) out.push({ type: "org", id: o.id, name: o.name, detail: o.domain, plan: await E.value(sql, "org", o.id, "org.plan") });
      for (const [u, f] of p.unis) out.push({ type: "university", id: u, name: f.name, detail: f.city ?? "", plan: p.subjects.universities[u]?.claimed ? ((await E.value(sql, "university", u, "uni.plan")) ?? "free") : "free" });
      return { json: json(out.sort((a, b) => String(a["name"]).localeCompare(String(b["name"]))).slice(0, 40)) };
    },
    async opsBillingSubject(req, ctx) {
      await staff(deps, ctx, "accounts");
      const type = subjectType(req.subjectType);
      const sid = id(req.subjectId);
      const p = await partiesFor(deps, ctx, { [type === "user" ? "users" : type === "org" ? "orgs" : "universities"]: [sid] });
      const name = subjectName(p, type, sid);
      if (!name) throw refused("not_found");
      return { json: json({ ...(await O.subjectView(sql, type, sid)), name }) };
    },
    async opsGrant(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const type = req.subjectType;
      const sid = id(req.subjectId);
      let value: unknown;
      try {
        value = JSON.parse(req.valueJson);
      } catch {
        throw refused("invalid_input");
      }
      const p = ["user", "org", "university"].includes(type) ? await partiesFor(deps, ctx, { [type === "user" ? "users" : type === "org" ? "orgs" : "universities"]: [sid] }) : null;
      const endsAt = time(req.endsAt);
      return write(deps, ctx, B.OpsGrantRequestSchema, B.OpsGrantResponseSchema, req, async (tx) => ({
        grantId: await O.grant(tx, who, { type, id: sid, key: req.key, value, endsAt, reason: req.reason, known: p ? known(p, type as Subject, sid) : false }),
      }));
    },
    async opsRevokeGrant(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const g = id(req.grantId);
      return write(deps, ctx, B.OpsRevokeGrantRequestSchema, B.OpsRevokeGrantResponseSchema, req, async (tx) => {
        await O.revokeGrant(tx, who, g, req.reason);
        return {};
      });
    },
    async opsQuotaOverride(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const sid = id(req.subjectId);
      return write(deps, ctx, B.OpsQuotaOverrideRequestSchema, B.OpsQuotaOverrideResponseSchema, req, async (tx) => {
        await O.quotaOverride(tx, who, { type: req.subjectType, id: sid, key: req.key, used: parse(Amount, req.used), reason: req.reason });
        return {};
      });
    },
    async opsCompPlan(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const sid = id(req.subjectId);
      const type = req.subjectType;
      const p = ["user", "org", "university"].includes(type) ? await partiesFor(deps, ctx, { [type === "user" ? "users" : type === "org" ? "orgs" : "universities"]: [sid] }) : null;
      return write(deps, ctx, B.OpsCompPlanRequestSchema, B.OpsCompPlanResponseSchema, req, async (tx) => ({
        subscriptionId: await O.compPlan(tx, who, { type, id: sid, plan: req.planId, months: req.months, reason: req.reason, po: req.poNumber, known: p ? known(p, type as Subject, sid) : false }),
      }));
    },
    async opsEndSubscription(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const sub = id(req.subscriptionId);
      return write(deps, ctx, B.OpsEndSubscriptionRequestSchema, B.OpsEndSubscriptionResponseSchema, req, async (tx) => {
        await O.endSubscription(tx, who, sub, req.reason);
        return {};
      });
    },
    async opsIssueLicence(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const uni = id(req.universityId);
      const p = await partiesFor(deps, ctx, { universities: [uni] });
      const starts = req.starts === "" ? null : parse(z.iso.date(), req.starts);
      return write(deps, ctx, B.OpsIssueLicenceRequestSchema, B.OpsIssueLicenceResponseSchema, req, async (tx) => ({
        invoiceId: await O.issueLicence(tx, who, { university: uni, level: req.level, starts, po: req.poNumber, reason: req.reason, claimed: p.subjects.universities[uni]?.claimed ?? false, billTo: await billTo(tx, p, "university", uni) }),
      }));
    },
    async opsVoidInvoice(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const inv = id(req.invoiceId);
      return write(deps, ctx, B.OpsVoidInvoiceRequestSchema, B.OpsVoidInvoiceResponseSchema, req, async (tx) => {
        await O.voidByStaff(tx, who, inv, req.reason);
        return {};
      });
    },
    async opsMarkInvoicePaid(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const inv = id(req.invoiceId);
      return write(deps, ctx, B.OpsMarkInvoicePaidRequestSchema, B.OpsMarkInvoicePaidResponseSchema, req, async (tx) => {
        await O.markPaid(tx, who, inv, req.reference, req.reason);
        return {};
      });
    },
    async opsRefund(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const pay = id(req.paymentId);
      return write(deps, ctx, B.OpsRefundRequestSchema, B.OpsRefundResponseSchema, req, async (tx) => {
        await O.refund(tx, who, pay, req.amount ?? null, req.reason);
        return {};
      });
    },
    async opsResolveHireFee(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const fee = id(req.feeId);
      return write(deps, ctx, B.OpsResolveHireFeeRequestSchema, B.OpsResolveHireFeeResponseSchema, req, async (tx) => {
        await O.resolveHireFee(tx, who, fee, req.outcome, req.reason);
        return {};
      });
    },
    async opsSetTaxRate(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const from = parse(z.iso.date(), req.effectiveFrom);
      return write(deps, ctx, B.OpsSetTaxRateRequestSchema, B.OpsSetTaxRateResponseSchema, req, async (tx) => ({
        taxRateId: await O.setTaxRate(tx, who, { province: req.province, label: req.label, rate: req.rate, from, reason: req.reason }),
      }));
    },
    async opsSimulate(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const sub = id(req.subscriptionId);
      return write(deps, ctx, B.OpsSimulateRequestSchema, B.OpsSimulateResponseSchema, req, async (tx) => ({ json: json(await O.simulate(tx, who, sub, req.action, req.reason)) }));
    },
    async opsBillingTasks(_req, ctx) {
      await staff(deps, ctx, "accounts");
      const rows = await O.tasks(sql);
      const of = (t: string) => rows.filter((r) => r["subject_type"] === t && r["subject_id"]).map((r) => String(r["subject_id"]));
      const p = await partiesFor(deps, ctx, { users: of("user"), orgs: of("org"), universities: of("university") });
      return { json: json(rows.map((r) => ({ ...r, name: r["name"] ?? (r["subject_id"] ? subjectName(p, r["subject_type"] as Subject, String(r["subject_id"])) : null) }))) };
    },
    async opsCloseTask(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const t = id(req.taskId);
      return write(deps, ctx, B.OpsCloseTaskRequestSchema, B.OpsCloseTaskResponseSchema, req, async (tx) => {
        await O.closeTask(tx, who, t, req.note);
        return {};
      });
    },
    async opsRevenue(_req, ctx) {
      await staff(deps, ctx, "accounts");
      return { json: json(await O.revenue(sql)) };
    },
    async opsGatewayActivity(_req, ctx) {
      await staff(deps, ctx, "accounts");
      const g = await deps.gateways();
      return { json: json({ ...(await O.gatewayActivity(sql)), readiness: readiness(g, deps.env) }) };
    },
    async opsPlans(_req, ctx) {
      await staff(deps, ctx, null);
      return { json: json(await O.plans(sql)) };
    },
    async opsSetPlanPrice(req, ctx) {
      const who = await staff(deps, ctx, "super_admin");
      return write(deps, ctx, B.OpsSetPlanPriceRequestSchema, B.OpsSetPlanPriceResponseSchema, req, async (tx) => {
        await O.setPlanPrice(tx, who, { plan: req.planId, pkr: req.pricePkr ?? null, usd: req.priceUsd ?? null, reason: req.reason });
        return {};
      });
    },
    async opsPlanHistory(req, ctx) {
      await staff(deps, ctx, null);
      return { json: json(await fillNames(deps, ctx, await O.planHistory(sql, req.planId))) };
    },

    // ---- Other services ----
    async noticeFacts(req) {
      let subjects: { subject_type?: string; subject_id?: string }[];
      try {
        subjects = JSON.parse(req.subjectsJson || "[]") as typeof subjects;
      } catch {
        throw refused("invalid_input");
      }
      const valid = subjects.filter((s) => ["user", "org", "university"].includes(String(s.subject_type)) && Uuid.safeParse(s.subject_id).success).slice(0, 500);
      const of = (t: string) => valid.filter((s) => s.subject_type === t).map((s) => s.subject_id!);
      const p = await deps.ports
        .subjects({ orgIds: of("org"), universityIds: of("university") }, undefined)
        .catch(() => ({ orgs: {}, universities: {} }) as unknown as Awaited<ReturnType<typeof deps.ports.subjects>>);
      const readers: Record<string, string[]> = {};
      for (const s of valid)
        readers[s.subject_id!] = s.subject_type === "user" ? [s.subject_id!] : s.subject_type === "org" ? (p.orgs[s.subject_id!]?.readers ?? []) : (p.universities[s.subject_id!]?.readers ?? []);
      return { json: json({ readers }) };
    },
    async opsInboxQueues(_req, ctx) {
      if (callOf(ctx).caller !== "trust") await staff(deps, ctx, "accounts");
      const rows = await sql<{ id: string; kind: string; subject_type: string; created_at: Date }[]>`
        select id::text, kind, subject_type::text, created_at from billing.tasks where done_at is null order by created_at`;
      return { json: json(rows.map((r) => ({ queue: "billing_tasks", id: r.id, title: r.kind, detail: r.subject_type, waiting_since: r.created_at.toISOString(), href: "/ops/billing#tasks-h" }))) };
    },

    // ---- Paid event tickets (December 2026 rework, part 3b) ----
    async saveHostPayoutAccount(req, ctx) {
      const who = me(ctx);
      const hostType = parse(HostTypeSchema, req.hostType);
      const hostId = id(req.hostId);
      const method = parse(PayoutMethodSchema, req.method);
      const bankName = req.bankName.trim() ? parse(z.string().trim().max(100), req.bankName) : null;
      const accountTitle = parse(z.string().trim().min(2).max(120), req.accountTitle);
      const accountLast4 = parse(z.string().regex(/^\d{4}$/), req.accountLast4);
      const providerRef = parse(z.string().trim().min(3).max(200), req.providerRef);

      let immediateVerify = false;
      if (hostType === "user") {
        if (hostId !== who) throw refused("you_don_t_have_access_to_this_part");
        immediateVerify = true;
      } else if (hostType === "org") {
        const p = await partiesFor(deps, ctx, { orgs: [hostId] });
        const seat = p.subjects.seat.org;
        if (!seat || seat.org_id !== hostId || seat.status !== "active" || !["admin", "billing"].includes(seat.role)) {
          throw refused("you_don_t_have_access_to_this_organisation");
        }
        immediateVerify = Boolean(seat.verified);
      }

      return write(deps, ctx, B.SaveHostPayoutAccountRequestSchema, B.SaveHostPayoutAccountResponseSchema, req, async (tx) =>
        T.saveHostPayoutAccount(tx, who, {
          hostType,
          hostId,
          method,
          bankName,
          accountTitle,
          accountLast4,
          providerRef,
          immediateVerify,
        }),
      );
    },
    async confirmHostPayoutAccount(req, ctx) {
      const who = me(ctx);
      const accountId = id(req.accountId);
      return write(deps, ctx, B.ConfirmHostPayoutAccountRequestSchema, B.ConfirmHostPayoutAccountResponseSchema, req, async (tx) => {
        await T.confirmHostPayoutAccount(tx, who, accountId, req.accept);
        return {};
      });
    },
    async hostPayoutAccount(req, ctx) {
      const hostType = parse(HostTypeSchema, req.hostType);
      const hostId = id(req.hostId);
      if (callOf(ctx).caller === "web") {
        const who = me(ctx);
        const accounts = await isStaffCaller(deps, ctx, "accounts");
        if (!accounts) {
          if (hostType === "user" && hostId !== who) throw refused("payout_account_not_found");
          if (hostType === "org") {
            const p = await partiesFor(deps, ctx, { orgs: [hostId] });
            if (!isReader(p, who, "org", hostId)) throw refused("you_don_t_have_access_to_this_organisation");
          }
        }
      }
      const res = await T.hostPayoutAccount(sql, hostType, hostId);
      return { json: json(res.doc), ready: res.ready };
    },
    async createTicketCheckout(req, ctx) {
      const registrationId = id(req.registrationId);
      const eventId = id(req.eventId);
      const hostType = parse(HostTypeSchema, req.hostType);
      const hostId = id(req.hostId);
      const buyerUserId = optId(req.buyerUserId);
      const buyerEmailHash = req.buyerEmailHash.trim() ? parse(z.string().trim().max(128), req.buyerEmailHash) : null;
      const pricePkr = parse(z.number().int().min(1).max(10_000_000), req.pricePkr);
      const feeBearer = req.feeBearer === "" ? "buyer" : parse(z.enum(["buyer", "host"]), req.feeBearer);
      const eventEndsAtStr = parse(z.iso.datetime({ offset: true }), req.eventEndsAt);
      const origin = parse(ORIGIN, req.origin);
      return write(deps, ctx, B.CreateTicketCheckoutRequestSchema, B.CreateTicketCheckoutResponseSchema, req, async (tx) =>
        T.createTicketCheckout(tx, {
          registrationId,
          eventId,
          hostType,
          hostId,
          hostVerified: req.hostVerified,
          buyerUserId,
          buyerEmailHash,
          pricePkr,
          feeBearer,
          eventEndsAt: new Date(eventEndsAtStr),
          origin,
        }),
      );
    },
    async ticketCheckoutSession(req, ctx) {
      const checkoutId = id(req.checkoutId);
      const user = userOf(ctx);
      const accounts = user ? await isStaffCaller(deps, ctx, "accounts") : false;
      return { json: json(await T.ticketCheckoutSession(sql, checkoutId, user?.id ?? null, accounts)) };
    },
    async completeSimulatedTicketCheckout(req, ctx) {
      const checkoutId = id(req.checkoutId);
      const outcome = parse(z.enum(["paid", "failed", "cancelled"]), req.outcome);
      const method = req.method === "" ? null : parse(z.enum(["jazzcash", "easypaisa", "card", "raast"]), req.method);
      if (deps.production && !(await maySimulate(deps, ctx))) throw refused("simulated_refused");
      const user = userOf(ctx);
      const accounts = user ? await isStaffCaller(deps, ctx, "accounts") : false;
      return write(deps, ctx, B.CompleteSimulatedTicketCheckoutRequestSchema, B.CompleteSimulatedTicketCheckoutResponseSchema, req, async (tx) =>
        T.completeSimulatedTicketCheckout(tx, {
          checkoutId,
          outcome,
          method,
          callerUserId: user?.id ?? null,
          isAccountsStaff: accounts,
        }),
      );
    },
    async refundTicketsBatch(req, ctx) {
      const eventId = id(req.eventId);
      const registrationIds = parse(z.array(Uuid).max(5000), req.registrationIds);
      const cancelledBy = parse(z.enum(["host", "buyer"]), req.cancelledBy);
      const reason = parse(z.string().max(500), req.reason);
      return write(deps, ctx, B.RefundTicketsBatchRequestSchema, B.RefundTicketsBatchResponseSchema, req, async (tx) =>
        T.refundTicketsBatch(tx, { eventId, registrationIds, cancelledBy, reason }),
      );
    },
    async eventPayoutStatement(req, ctx) {
      const who = me(ctx);
      const eventId = id(req.eventId);
      const hostType = parse(HostTypeSchema, req.hostType);
      const hostId = id(req.hostId);
      const accounts = await isStaffCaller(deps, ctx, "accounts");
      if (!accounts) {
        if (hostType === "user" && hostId !== who) throw refused("not_found");
        if (hostType === "org") {
          const p = await partiesFor(deps, ctx, { orgs: [hostId] });
          if (!isReader(p, who, "org", hostId)) throw refused("you_don_t_have_access_to_this_organisation");
        }
      }
      return { json: json(await T.eventPayoutStatement(sql, eventId, hostType, hostId)) };
    },
    async opsTicketPayouts(req, ctx) {
      await staff(deps, ctx, "accounts");
      const status = parse(z.enum(["", "all", "pending_review", "held", "approved", "paused", "paid"]), req.status);
      return { json: json(await T.opsTicketPayouts(sql, status)) };
    },
    async opsDecideTicketPayout(req, ctx) {
      const who = await staff(deps, ctx, "accounts");
      const action = parse(z.enum(["approve_batch", "release_batch", "pause_host", "resume_host"]), req.action);
      const batchId = optId(req.batchId);
      const hostType = req.hostType === "" ? null : parse(HostTypeSchema, req.hostType);
      const hostId = optId(req.hostId);
      return write(deps, ctx, B.OpsDecideTicketPayoutRequestSchema, B.OpsDecideTicketPayoutResponseSchema, req, async (tx) => {
        await T.opsDecideTicketPayout(tx, who, { action, batchId, hostType, hostId, reason: req.reason });
        return {};
      });
    },
  };
}

const Uuid = z.uuid();
const HostTypeSchema = z.enum(["user", "society", "org"]);
const PayoutMethodSchema = z.enum(["bank", "jazzcash", "easypaisa", "raast"]);
