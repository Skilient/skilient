"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { rpcAction } from "@/lib/actions/recruit-run";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { billing } from "@/lib/services/billing";
import { doc } from "@/lib/services/doc";
import { market } from "@/lib/services/market";

/**
 * Billing actions for students (/settings/billing), organisations (/org/billing: admin and billing members on
 * two-factor) and universities (/uni/billing: the owner on two-factor). Zod input, then billing, which
 * re-checks who is asking, picks the gateway, prices everything from `plans` and config, and never takes an
 * amount, a user id or an entitlement from the browser.
 */

const uuid = z.uuid();
const subject = z.enum(["user", "org", "university"]);
const key = z.string().regex(/^[A-Za-z0-9_-]{16,80}$/, "Reload the page and try again.");
const currency = z.enum(["PKR", "USD"]);
const HOMES = ["/settings/billing", "/org/billing", "/uni/billing"];

type Started = { redirectUrl: string };

/** Billing opens the gateway's page and answers with where to send the browser. */
async function checkout(name: string, open: (origin: string) => Promise<{ redirectUrl: string }>): Promise<ActionResult<Started>> {
  const ctx = await actionContext(name);
  return serviceAction(ctx, async () => open(ctx.origin), {
    wording: { not_configured: "Payments aren't available yet. Write to the Skilient team." },
  });
}

const planSchema = z.object({ subject: subject.exclude(["university"]), planId: z.string().regex(/^[a-z0-9_]{3,60}$/), currency, key });
export async function startPlanCheckout(input: z.input<typeof planSchema>): Promise<ActionResult<{ redirectUrl: string }>> {
  const v = planSchema.safeParse(input);
  if (!v.success) return fail("invalid_input", v.error.issues[0]?.message ?? "Check the form.");
  return checkout("billing.checkout_plan", async (origin) => ({
    redirectUrl: (await (await billing()).createCheckout({ subject: v.data.subject, planId: v.data.planId, currency: v.data.currency, key: v.data.key, origin })).redirectUrl,
  }));
}

const addOnSchema = z.object({
  kind: z.enum(["contact_credits", "sponsored_post"]),
  quantity: z.coerce.number().int().min(1).max(100),
  jobId: z.union([uuid, z.literal(""), z.null()]).optional().transform((x) => x || null),
  currency,
  key,
});
export async function startAddOnCheckout(input: z.input<typeof addOnSchema>): Promise<ActionResult<{ redirectUrl: string }>> {
  const v = addOnSchema.safeParse(input);
  if (!v.success) return fail("invalid_input", v.error.issues[0]?.message ?? "Check the form.");
  if (v.data.kind === "sponsored_post" && !v.data.jobId) return fail("invalid_input", "Choose the post to sponsor.");
  return checkout("billing.checkout_add_on", async (origin) => ({
    redirectUrl: (
      await (await billing()).createAddOnCheckout({ kind: v.data.kind, quantity: v.data.quantity, jobId: v.data.jobId ?? "", currency: v.data.currency, key: v.data.key, origin })
    ).redirectUrl,
  }));
}

const invoiceSchema = z.object({ subject: subject.exclude(["user"]), invoiceId: uuid, key });
export async function startInvoiceCheckout(input: z.input<typeof invoiceSchema>): Promise<ActionResult<{ redirectUrl: string }>> {
  const v = invoiceSchema.safeParse(input);
  if (!v.success) return fail("invalid_input", v.error.issues[0]?.message ?? "Check the form.");
  return checkout("billing.checkout_invoice", async (origin) => ({
    redirectUrl: (await (await billing()).createInvoiceCheckout({ subject: v.data.subject, invoiceId: v.data.invoiceId, key: v.data.key, origin })).redirectUrl,
  }));
}

// ---------------------------------------------------------------------------
// The simulated gateway's buttons: billing signs the gateway's result and stores it through the same pipeline a
// real gateway's webhook takes (CompleteSimulatedCheckout refuses outside test mode and for anyone not invited).
// ---------------------------------------------------------------------------

const simulateSchema = z.object({ sessionId: uuid, outcome: z.enum(["card", "wallet", "fail", "cancel"]) });

const SIM_OUTCOME = { card: "paid", wallet: "paid", fail: "failed", cancel: "cancelled" } as const;

export async function simulatePayment(input: z.input<typeof simulateSchema>): Promise<ActionResult<{ next: string }>> {
  const ctx = await actionContext("billing.simulate_payment");
  const v = simulateSchema.safeParse(input);
  if (!v.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Reload the page and try again.");
  }
  return serviceAction(ctx, async () => {
    await (await billing()).completeSimulatedCheckout({ sessionId: v.data.sessionId, outcome: SIM_OUTCOME[v.data.outcome] });
    return { next: `/billing/return/${v.data.sessionId}` };
  });
}

// ---------------------------------------------------------------------------
// Plans
// ---------------------------------------------------------------------------
export async function startTrial(): Promise<ActionResult<string>> {
  return rpcAction<z.ZodUndefined, string>({ name: "billing.start_trial", schema: z.undefined(), input: undefined, run: async () => (await (await billing()).startTrial({})).subscriptionId, revalidate: ["/settings/billing"] });
}

const changeSchema = z.object({ subject: subject.exclude(["university"]), planId: z.string().regex(/^(free|[a-z0-9_]{3,60})$/) });
export async function schedulePlanChange(input: z.input<typeof changeSchema>): Promise<ActionResult> {
  return rpcAction({ name: "billing.schedule_change", schema: changeSchema, input, run: async (v) => {
      await (await billing()).schedulePlanChange({ subject: v.subject, planId: v.planId });
    }, revalidate: HOMES });
}

const cancelSchema = z.object({ subject: subject.exclude(["university"]), resume: z.boolean().default(false) });
export async function cancelSubscription(input: z.input<typeof cancelSchema>): Promise<ActionResult> {
  return rpcAction({ name: "billing.cancel", schema: cancelSchema, input, run: async (v) => {
      await (await billing()).cancelSubscription({ subject: v.subject, resume: v.resume });
    }, revalidate: HOMES });
}

const seatsSchema = z.object({ keep: z.array(uuid).max(500) });
export async function chooseSeats(input: z.input<typeof seatsSchema>): Promise<ActionResult> {
  return rpcAction({ name: "billing.choose_seats", schema: seatsSchema, input, run: async (v) => {
      await (await market()).chooseSeats({ keepUserIds: v.keep });
    }, revalidate: ["/org/billing"] });
}

export async function reopenPausedJob(input: { id: string }): Promise<ActionResult> {
  return rpcAction({ name: "billing.reopen_job", schema: z.object({ id: uuid }), input, run: async (v) => {
      await (await market()).reopenPausedJob({ jobId: v.id });
    }, revalidate: ["/org/billing", "/recruit/jobs"] });
}

const detailsSchema = z.object({
  subject: subject.exclude(["user"]),
  province: z.enum(["Punjab", "Sindh", "KP", "Balochistan", "ICT", "AJK", "GB", ""]).optional(),
  ntn: z.string().trim().max(30).optional(),
  address: z.string().trim().max(300).optional(),
});
export async function saveBillingDetails(input: z.input<typeof detailsSchema>): Promise<ActionResult> {
  return rpcAction({
    name: "billing.save_details",
    schema: detailsSchema,
    input,
    run: async (v) => {
      await (await billing()).saveBillingDetails({ subject: v.subject, json: JSON.stringify({ province: v.province ?? "", ntn: v.ntn ?? "", address: v.address ?? "" }) });
    },
    revalidate: HOMES,
  });
}

const licenceSchema = z.object({ level: z.enum(["basic", "growth", "campus"]), note: z.string().trim().max(1000).optional() });
export async function requestLicence(input: z.input<typeof licenceSchema>): Promise<ActionResult> {
  return rpcAction({ name: "billing.request_licence", schema: licenceSchema, input, run: async (v) => {
      await (await billing()).requestLicence({ level: v.level, note: v.note ?? "" });
    }, revalidate: ["/uni/billing"] });
}

const disputeSchema = z.object({
  id: uuid,
  kind: z.enum(["candidate_withdrew", "marked_in_error"]),
  reason: z.string().trim().min(10, "Say what happened (at least 10 characters).").max(1000),
});
export async function disputeHireFee(input: z.input<typeof disputeSchema>): Promise<ActionResult> {
  return rpcAction({ name: "billing.dispute_fee", schema: disputeSchema, input, run: async (v) => {
      await (await billing()).disputeHireFee({ feeId: v.id, kind: v.kind, reason: v.reason });
    }, revalidate: ["/org/billing"] });
}

export async function cancelCheckout(input: { id: string }): Promise<ActionResult> {
  return rpcAction({ name: "billing.cancel_checkout", schema: z.object({ id: uuid }), input, run: async (v) => {
      await (await billing()).cancelCheckout({ sessionId: v.id });
    }, });
}

/** The return page's poll: the session's state as billing has it (never the gateway's redirect). */
export async function checkoutStatus(id: string): Promise<ActionResult<string>> {
  const parsed = uuid.safeParse(id);
  if (!parsed.success) return fail("invalid_input", "Unknown checkout.");
  const ctx = await actionContext("billing.checkout_status");
  return serviceAction(
    ctx,
    async () => String(doc<{ status?: string }>((await (await billing()).checkoutSession({ sessionId: parsed.data })).json).status ?? "open"),
    { wording: { checkout_not_found: "Unknown checkout." } },
  );
}
