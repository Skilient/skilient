"use server";

import { headers } from "next/headers";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { billing } from "@/lib/services/billing";
import { community } from "@/lib/services/community";
import { serviceAction } from "@/lib/services/action";

const uuid = z.uuid();

async function requestOrigin(): Promise<string> {
  const h = await headers();
  const host = h.get("x-forwarded-host") ?? h.get("host") ?? "localhost:3000";
  const proto = h.get("x-forwarded-proto") ?? "http";
  return `${proto}://${host}`;
}

export async function saveHostPayoutAccount(input: {
  hostType: "user" | "society" | "org";
  hostId: string;
  method: "bank" | "jazzcash" | "easypaisa" | "raast";
  bankName?: string;
  accountTitle: string;
  accountLast4: string;
  providerRef: string;
}): Promise<ActionResult<{ accountId: string; status: string }>> {
  const ctx = await actionContext("ticket_payments.save_payout_account");
  const parsed = z
    .object({
      hostType: z.enum(["user", "society", "org"]),
      hostId: uuid,
      method: z.enum(["bank", "jazzcash", "easypaisa", "raast"]),
      bankName: z.string().trim().max(120).optional().default(""),
      accountTitle: z.string().trim().min(2, "Enter the account holder's name.").max(120),
      accountLast4: z.string().trim().regex(/^[0-9]{4}$/, "Enter only the last 4 digits."),
      providerRef: z.string().trim().min(3, "Enter the provider verification reference.").max(160),
    })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the payout details.");
  }
  return serviceAction(ctx, async () => {
    const r = await (await billing()).saveHostPayoutAccount(parsed.data);
    return { accountId: r.accountId, status: r.status };
  });
}

export async function confirmHostPayoutAccount(input: { accountId: string; accept: boolean }): Promise<ActionResult> {
  const ctx = await actionContext("ticket_payments.confirm_payout_account");
  const parsed = z.object({ accountId: uuid, accept: z.boolean() }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid payout account.");
  }
  return serviceAction(ctx, async () => {
    await (await billing()).confirmHostPayoutAccount(parsed.data);
    return null;
  });
}

export async function startPaidTicketCheckout(registrationId: string): Promise<ActionResult<{ checkoutId: string; redirectUrl: string }>> {
  const ctx = await actionContext("ticket_payments.start_checkout");
  if (!uuid.safeParse(registrationId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid registration.");
  }
  const origin = await requestOrigin();
  return serviceAction(ctx, async () => {
    const r = await (await community()).startPaidTicketCheckout({ registrationId, origin });
    return { checkoutId: r.checkoutId, redirectUrl: r.redirectUrl };
  });
}

export async function completeSimulatedTicketCheckout(input: {
  checkoutId: string;
  outcome: "paid" | "failed" | "cancelled";
  method: "jazzcash" | "easypaisa" | "card" | "raast";
}): Promise<ActionResult<{ status: string }>> {
  const ctx = await actionContext("ticket_payments.complete_simulated");
  const parsed = z
    .object({
      checkoutId: uuid,
      outcome: z.enum(["paid", "failed", "cancelled"]),
      method: z.enum(["jazzcash", "easypaisa", "card", "raast"]),
    })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid checkout action.");
  }
  return serviceAction(ctx, async () => {
    const r = await (await billing()).completeSimulatedTicketCheckout(parsed.data);
    return { status: r.status };
  });
}

export async function opsDecideTicketPayout(input: {
  action: "approve_batch" | "release_batch" | "pause_host" | "resume_host";
  batchId?: string;
  hostType?: string;
  hostId?: string;
  reason: string;
}): Promise<ActionResult> {
  const ctx = await actionContext("ops.billing.decide_ticket_payout");
  const parsed = z
    .object({
      action: z.enum(["approve_batch", "release_batch", "pause_host", "resume_host"]),
      batchId: z.union([z.literal(""), uuid]).optional().default(""),
      hostType: z.enum(["", "user", "society", "org"]).optional().default(""),
      hostId: z.union([z.literal(""), uuid]).optional().default(""),
      reason: z.string().trim().min(3, "Give a reason for the audit log.").max(500),
    })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check your input.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await billing()).opsDecideTicketPayout(parsed.data);
      return null;
    },
    { revalidate: ["/ops/billing"] },
  );
}
