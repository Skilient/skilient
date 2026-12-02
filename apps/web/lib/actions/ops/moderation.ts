"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { trust } from "@/lib/services/trust";

/**
 * Moderator actions (PRD 5.12, 5.26). Each SQL function re-checks the staff role and the
 * two-factor session, requires the case to be claimed by the caller, and writes the
 * change and its ops_audit_log row in one transaction.
 */

const uuid = z.uuid();

export async function claimCase(caseId: string, claim: boolean): Promise<ActionResult> {
  const ctx = await actionContext("ops.claim");
  const parsed = z.object({ id: uuid, claim: z.boolean() }).safeParse({ id: caseId, claim });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That case doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await trust()).claimCase({ caseId: parsed.data.id, claim: parsed.data.claim });
    return null;
  }, { revalidate: [`/ops/reports/${parsed.data.id}`, "/ops", "/ops/reports"] });
}

export type CaseAction = "dismiss" | "remove" | "clear_profile" | "unlist" | "warn";
export type Severity = "low" | "medium" | "high";

/**
 * Remove and Warn need a severity: the owner loses 50, 150 or 300 ranking points for 12
 * months (PRD 5.13). Clear and Unlist cost nothing; a severity there adds a Warn alongside.
 */
export async function resolveCase(caseId: string, action: CaseAction, reason: string, severity: Severity | null): Promise<ActionResult> {
  const ctx = await actionContext("ops.resolve");
  const parsed = z
    .object({
      id: uuid,
      action: z.enum(["dismiss", "remove", "clear_profile", "unlist", "warn"]),
      reason: z.string().trim().min(3, "Give a reason.").max(2000),
      severity: z.enum(["low", "medium", "high"]).nullable(),
    })
    .refine((v) => !["remove", "warn"].includes(v.action) || v.severity !== null, { message: "Choose a severity.", path: ["severity"] })
    .safeParse({ id: caseId, action, reason, severity });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Choose an action and give a reason.");
  }
  return serviceAction(ctx, async () => {
    await (await trust()).resolveCase({
      caseId: parsed.data.id,
      action: parsed.data.action,
      reason: parsed.data.reason,
      severity: parsed.data.action === "dismiss" ? "" : (parsed.data.severity ?? ""),
    });
    return null;
  }, { revalidate: [`/ops/reports/${parsed.data.id}`, "/ops", "/ops/reports"] });
}
