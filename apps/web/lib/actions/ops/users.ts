"use server";

import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { identity } from "@/lib/services/identity";
import { trust } from "@/lib/services/trust";
import { work } from "@/lib/services/owners";

/**
 * Staff actions on one account (PRD 5.26). SQL checks each role on a two-factor session and writes
 * ops_audit_log with the reason and the before/after.
 */

const reason = z.string().trim().min(3, "Give a reason.").max(500, "Keep the reason under 500 characters.");

export async function forceGithubResync(userId: string, why: string): Promise<ActionResult<number>> {
  const ctx = await actionContext("ops.user_github_resync");
  const parsed = z.object({ userId: z.uuid(), why: reason }).safeParse({ userId, why });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  return serviceAction(ctx, async () => Number((await (await work()).opsGithubResync({ userId, reason: parsed.data.why })).queued), { revalidate: [`/ops/users/${userId}`] });
}

export async function recomputeSkills(userId: string, why: string): Promise<ActionResult> {
  const ctx = await actionContext("ops.user_recompute_skills");
  const parsed = z.object({ userId: z.uuid(), why: reason }).safeParse({ userId, why });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  return serviceAction(ctx, async () => {
    await (await work()).opsRecomputeSkills({ userId, reason: parsed.data.why });
    return null;
  }, { revalidate: [`/ops/users/${userId}`] });
}

/** Starts a logged, read-only view (the user is told) and opens its first page. */
export async function startViewAs(userId: string, why: string): Promise<ActionResult> {
  const ctx = await actionContext("ops.view_as_start");
  const parsed = z.object({ userId: z.uuid(), why: reason }).safeParse({ userId, why });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  const result = await serviceAction(ctx, async () => (await (await trust()).opsViewAsStart({ userId, reason: parsed.data.why })).sessionId);
  if (!result.ok) return result;
  redirect(`/ops/users/${userId}/view/profile`);
}

/** Last resort (decisions 2026-09-28): super admins only, with how identity was checked; emails the user. */
export async function resetTwoFactor(userId: string, note: string): Promise<ActionResult> {
  const ctx = await actionContext("ops.user_mfa_reset");
  const parsed = z
    .object({
      userId: z.uuid(),
      note: z.string().trim().min(20, "Write down how you checked who they are (at least 20 characters).").max(2000, "Keep the note under 2,000 characters."),
    })
    .safeParse({ userId, note });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  // Identity removes the factors, signs the account out and tells the user (notify's mfa_reset notice).
  return serviceAction(ctx, async () => {
    await (await identity()).opsResetMfa({ userId, identityNote: parsed.data.note });
    return null;
  }, { revalidate: [`/ops/users/${userId}`] });
}
