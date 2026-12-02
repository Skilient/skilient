"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { proofAction } from "@/lib/actions/proof-run";
import { fail, type ActionResult } from "@/lib/actions/result";
import { prepareProof, PROOF_MESSAGES, ProofRejected } from "@/lib/images/proof-file";
import { serviceAction } from "@/lib/services/action";
import { community } from "@/lib/services/community";
import { uploadFile } from "@/lib/services/media";

/**
 * Paid tickets, paid directly to the society (PRD 5.31). Skilient never holds money: the student pays the
 * society's account with a reference code, uploads the receipt, and an officer checks it. Payment details need
 * a second officer's confirmation. Receipts sit in the private event-receipts bucket, readable by the student,
 * the event's officers and (once reported) moderators, and are deleted 90 days after the event.
 */

const uuid = z.uuid();

const methodSchema = z
  .object({
    societyId: uuid,
    action: z.enum(["add", "replace", "remove"]),
    replacesId: uuid.nullable().default(null),
    kind: z.enum(["bank", "jazzcash", "easypaisa"]).default("bank"),
    bankName: z.string().trim().max(80).default(""),
    accountTitle: z.string().trim().max(80).default(""),
    accountNumber: z
      .string()
      .trim()
      .toUpperCase()
      .max(34)
      .default(""),
  })
  .refine((v) => v.action === "add" || v.replacesId !== null, { message: "Pick the account to change.", path: ["replacesId"] })
  .refine((v) => v.action === "remove" || v.accountTitle.length >= 3, { message: "Give the account title exactly as the bank shows it.", path: ["accountTitle"] })
  .refine((v) => v.action === "remove" || /^[A-Z0-9 -]{6,34}$/.test(v.accountNumber), {
    message: "Use the IBAN, account or wallet number (letters, digits, spaces).",
    path: ["accountNumber"],
  })
  .refine((v) => v.action === "remove" || v.kind !== "bank" || v.bankName.length >= 2, { message: "Name the bank.", path: ["bankName"] });

export async function proposePaymentMethod(input: unknown) {
  return proofAction<typeof methodSchema, string>({
    name: "payments.propose_method",
    schema: methodSchema,
    input,
    run: async (v) =>
      (
        await (await community()).proposePaymentMethod({
          societyId: v.societyId,
          action: v.action,
          replacesId: v.replacesId ?? "",
          kind: v.kind,
          bankName: v.kind === "bank" ? v.bankName : "",
          accountTitle: v.accountTitle,
          accountNumber: v.accountNumber,
        })
      ).methodId,
  });
}

/** A second officer confirms (or rejects) a change; the proposer can't (community refuses). */
export async function confirmPaymentMethod(input: unknown) {
  return proofAction({
    name: "payments.confirm_method",
    schema: z.object({ methodId: uuid, accept: z.boolean() }),
    input,
    run: async (v) => {
      await (await community()).confirmPaymentMethod({ methodId: v.methodId, accept: v.accept });
      return null;
    },
  });
}

/** The student's receipt: checked and re-encoded here, stored through media at {event}/{registration}/{uuid}, then submitted. */
export async function submitReceipt(form: FormData): Promise<ActionResult> {
  const ctx = await actionContext("payments.receipt");
  const parsed = z
    .object({ eventId: uuid, registrationId: uuid, transactionId: z.string().trim().max(60).default("") })
    .safeParse({ eventId: form.get("eventId"), registrationId: form.get("registrationId"), transactionId: form.get("transactionId") ?? "" });
  const file = form.get("receipt");
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Something's missing. Reload the page and try again.");
  }
  if (!(file instanceof File) || file.size === 0) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose the receipt (a screenshot or a PDF).", { fields: { receipt: "Choose the receipt (a screenshot or a PDF)." } });
  }
  let proof;
  try {
    proof = await prepareProof(file);
  } catch (err) {
    const message = err instanceof ProofRejected ? PROOF_MESSAGES[err.reason] : PROOF_MESSAGES.unreadable;
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", message, { fields: { receipt: message } });
  }
  let path: string;
  try {
    path = await uploadFile("event-receipts", proof.data, proof.contentType as "image/webp" | "application/pdf", `${parsed.data.eventId}/${parsed.data.registrationId}`);
  } catch {
    ctx.done("refused", { error_code: "upload_refused" });
    return fail("not_now", "This ticket isn't waiting for a receipt any more. Reload the page.");
  }
  return serviceAction(ctx, async () => {
    await (await community()).submitReceipt({
      registrationId: parsed.data.registrationId,
      path,
      hash: proof.sha256,
      phash: proof.phash ?? "",
      transactionId: parsed.data.transactionId,
    });
    return null;
  });
}

export async function reviewPayment(input: unknown) {
  return proofAction({
    name: "payments.review",
    schema: z
      .object({ paymentId: uuid, approve: z.boolean(), reason: z.string().trim().max(300).default("") })
      .refine((v) => v.approve || v.reason.length >= 5, { message: "Tell the student what's wrong with the receipt.", path: ["reason"] }),
    input,
    run: async (v) => {
      await (await community()).reviewPayment({ paymentId: v.paymentId, approve: v.approve, reason: v.reason });
      return null;
    },
  });
}

/** No decision after 72 hours: the student raises it; it reaches Skilient as a report. */
export async function raisePaymentIssue(input: unknown) {
  return proofAction({
    name: "payments.raise",
    schema: z.object({ registrationId: uuid }),
    input,
    run: async (v) => {
      await (await community()).raisePaymentIssue({ registrationId: v.registrationId });
      return null;
    },
  });
}

export async function markRefundSent(input: unknown) {
  return proofAction({
    name: "payments.refund_sent",
    schema: z.object({ paymentId: uuid, note: z.string().trim().max(300).default("") }),
    input,
    run: async (v) => {
      await (await community()).markRefundSent({ paymentId: v.paymentId, note: v.note });
      return null;
    },
  });
}

export async function confirmRefund(input: unknown) {
  return proofAction({
    name: "payments.refund_confirm",
    schema: z.object({ paymentId: uuid, received: z.boolean() }),
    input,
    run: async (v) => {
      await (await community()).confirmRefund({ paymentId: v.paymentId, received: v.received });
      return null;
    },
  });
}
