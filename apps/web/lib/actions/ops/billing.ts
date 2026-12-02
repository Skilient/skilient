"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import type { ActionResult } from "@/lib/actions/result";
import { billing } from "@/lib/services/billing";

/**
 * /ops/billing (PRD 4b.11): accounts staff on a two-factor session only. Billing re-checks that, requires a
 * reason and audits before and after.
 */

const uuid = z.uuid();
const reason = z.string().trim().min(3, "Give a reason (it goes in the audit log).").max(2000);
const subject = z.enum(["user", "org", "university"]);
const PAGES = ["/ops/billing"];
const subjectPage = (type: string, id: string) => [...PAGES, `/ops/billing/${type}/${id}`];

const grantSchema = z.object({
  type: subject,
  id: uuid,
  key: z.string().regex(/^[a-z][a-z_]*(\.[a-z_]+)+$/, "Choose an entitlement."),
  value: z.string().trim().min(1, "Enter a value.").max(40),
  endsAt: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Pick the expiry date."),
  reason,
});
/** The value is typed as text: true/false, a whole number, or an enum level; billing checks it against the key. */
function parseValue(v: string): unknown {
  if (v === "true" || v === "false") return v === "true";
  if (/^\d+$/.test(v)) return Number(v);
  return v;
}
export async function opsGrant(input: z.input<typeof grantSchema>): Promise<ActionResult<string>> {
  return rpcAction<typeof grantSchema, string>({
    name: "ops.billing_grant",
    schema: grantSchema,
    input,
    run: async (v) => {
      return (await (await billing()).opsGrant({ subjectType: v.type, subjectId: v.id, key: v.key, valueJson: JSON.stringify(parseValue(v.value)), endsAt: `${v.endsAt}T23:59:59+05:00`, reason: v.reason })).grantId;
    },
    revalidate: subjectPage(input.type ?? "", input.id ?? ""),
  });
}

export async function opsRevokeGrant(input: { id: string; reason: string; type: string; subjectId: string }): Promise<ActionResult> {
  return rpcAction({
    name: "ops.billing_revoke_grant",
    schema: z.object({ id: uuid, reason, type: subject, subjectId: uuid }),
    input,
    run: async (v) => {
      await (await billing()).opsRevokeGrant({ grantId: v.id, reason: v.reason });
    },
    revalidate: subjectPage(input.type, input.subjectId),
  });
}

const quotaSchema = z.object({ type: subject, id: uuid, key: z.string().min(3).max(60), used: z.coerce.number().int().min(0).max(100000), reason });
export async function opsQuotaOverride(input: z.input<typeof quotaSchema>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.billing_quota",
    schema: quotaSchema,
    input,
    run: async (v) => {
      await (await billing()).opsQuotaOverride({ subjectType: v.type, subjectId: v.id, key: v.key, used: v.used, reason: v.reason });
    },
    revalidate: subjectPage(input.type ?? "", input.id ?? ""),
  });
}

const compSchema = z.object({ type: subject, id: uuid, planId: z.string().regex(/^[a-z0-9_]{3,60}$/), months: z.coerce.number().int().min(1).max(36), po: z.string().trim().max(60).optional(), reason });
export async function opsCompPlan(input: z.input<typeof compSchema>): Promise<ActionResult<string>> {
  return rpcAction<typeof compSchema, string>({
    name: "ops.billing_comp",
    schema: compSchema,
    input,
    run: async (v) => {
      return (await (await billing()).opsCompPlan({ subjectType: v.type, subjectId: v.id, planId: v.planId, months: v.months, reason: v.reason, poNumber: v.po ?? "" })).subscriptionId;
    },
    revalidate: subjectPage(input.type ?? "", input.id ?? ""),
  });
}

export async function opsEndSubscription(input: { id: string; reason: string; type: string; subjectId: string }): Promise<ActionResult> {
  return rpcAction({
    name: "ops.billing_end_subscription",
    schema: z.object({ id: uuid, reason, type: subject, subjectId: uuid }),
    input,
    run: async (v) => {
      await (await billing()).opsEndSubscription({ subscriptionId: v.id, reason: v.reason });
    },
    revalidate: subjectPage(input.type, input.subjectId),
  });
}

const licenceSchema = z.object({
  universityId: uuid,
  level: z.enum(["basic", "growth", "campus"]),
  startsOn: z.union([z.string().regex(/^\d{4}-\d{2}-\d{2}$/), z.literal("")]).optional(),
  po: z.string().trim().min(1, "Enter the PO number.").max(60),
  reason,
});
export async function opsIssueLicence(input: z.input<typeof licenceSchema>): Promise<ActionResult<string>> {
  return rpcAction<typeof licenceSchema, string>({
    name: "ops.billing_licence",
    schema: licenceSchema,
    input,
    run: async (v) => {
      return (await (await billing()).opsIssueLicence({ universityId: v.universityId, level: v.level, starts: v.startsOn || "", poNumber: v.po, reason: v.reason })).invoiceId;
    },
    revalidate: subjectPage("university", input.universityId ?? ""),
  });
}

export async function opsVoidInvoice(input: { id: string; reason: string }): Promise<ActionResult> {
  return rpcAction({ name: "ops.billing_void", schema: z.object({ id: uuid, reason }), input, run: async (v) => {
      await (await billing()).opsVoidInvoice({ invoiceId: v.id, reason: v.reason });
    }, revalidate: PAGES });
}

const paidSchema = z.object({ id: uuid, reference: z.string().trim().min(3, "Enter the bank reference.").max(100), reason });
export async function opsMarkPaid(input: z.input<typeof paidSchema>): Promise<ActionResult> {
  return rpcAction({ name: "ops.billing_mark_paid", schema: paidSchema, input, run: async (v) => {
      await (await billing()).opsMarkInvoicePaid({ invoiceId: v.id, reference: v.reference, reason: v.reason });
    }, revalidate: PAGES });
}

const refundSchema = z.object({ id: uuid, amount: z.union([z.coerce.number().positive(), z.literal("")]).optional(), reason });
export async function opsRefund(input: z.input<typeof refundSchema>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.billing_refund",
    schema: refundSchema,
    input,
    run: async (v) => {
      await (await billing()).opsRefund({ paymentId: v.id, ...(v.amount === "" || v.amount === undefined ? {} : { amount: v.amount }), reason: v.reason });
    },
    revalidate: PAGES,
  });
}

const feeSchema = z.object({ id: uuid, outcome: z.enum(["paid", "void", "waived"]), reason });
export async function opsResolveHireFee(input: z.input<typeof feeSchema>): Promise<ActionResult> {
  return rpcAction({ name: "ops.billing_hire_fee", schema: feeSchema, input, run: async (v) => {
      await (await billing()).opsResolveHireFee({ feeId: v.id, outcome: v.outcome, reason: v.reason });
    }, revalidate: PAGES });
}

const taxSchema = z.object({
  province: z.enum(["Punjab", "Sindh", "KP", "Balochistan", "ICT", "AJK", "GB"]),
  label: z.string().trim().min(3).max(60),
  ratePercent: z.coerce.number().min(0).max(50),
  from: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Pick the date it applies from."),
  reason,
});
export async function opsSetTaxRate(input: z.input<typeof taxSchema>): Promise<ActionResult<string>> {
  return rpcAction<typeof taxSchema, string>({
    name: "ops.billing_tax",
    schema: taxSchema,
    input,
    run: async (v) => {
      return (await (await billing()).opsSetTaxRate({ province: v.province, label: v.label, rate: Math.round(v.ratePercent * 100) / 10000, effectiveFrom: v.from, reason: v.reason })).taxRateId;
    },
    revalidate: PAGES,
  });
}

const simulateSchema = z.object({ id: uuid, action: z.enum(["renew_now", "fail_next", "end_grace", "retry_now"]), reason, type: subject, subjectId: uuid });
export async function opsSimulate(input: z.input<typeof simulateSchema>): Promise<ActionResult> {
  return rpcAction({
    name: "ops.billing_simulate",
    schema: simulateSchema,
    input,
    run: async (v) => {
      await (await billing()).opsSimulate({ subscriptionId: v.id, action: v.action, reason: v.reason });
    },
    revalidate: subjectPage(input.type ?? "", input.subjectId ?? ""),
  });
}

export async function opsCloseTask(input: { id: string; note: string }): Promise<ActionResult> {
  return rpcAction({ name: "ops.billing_close_task", schema: z.object({ id: uuid, note: reason }), input, run: async (v) => {
      await (await billing()).opsCloseTask({ taskId: v.id, note: v.note });
    }, revalidate: PAGES });
}
