"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { work } from "@/lib/services/work";

/**
 * Trust reviewer actions (PRD 5.19, 5.26). Each work method re-checks the role and the two-factor level,
 * requires the item to be claimed by the caller, and writes the change and its audit rows (with the reason).
 */

const uuid = z.uuid();
const reason = z.string().trim().min(3, "Give a reason.").max(2000, "Keep the reason under 2,000 characters.");

async function run(name: string, paths: string[], f: (w: Awaited<ReturnType<typeof work>>) => Promise<unknown>): Promise<ActionResult> {
  const ctx = await actionContext(name);
  return serviceAction(
    ctx,
    async () => {
      await f(await work());
      return null;
    },
    { revalidate: paths },
  );
}

export async function claimCredential(id: string, claim: boolean): Promise<ActionResult> {
  if (!z.object({ id: uuid, claim: z.boolean() }).safeParse({ id, claim }).success) return invalid("ops.credential_claim", "That credential doesn't exist.");
  return run("ops.credential_claim", [`/ops/evidence/credentials/${id}`, "/ops/evidence"], (w) => w.opsClaimCredential({ id, claim }));
}

async function invalid(name: string, message: string): Promise<ActionResult> {
  const ctx = await actionContext(name);
  ctx.done("refused", { error_code: "invalid_input" });
  return fail("invalid_input", message);
}

export async function reviewCredential(id: string, approve: boolean, why: string, issuer: string | null): Promise<ActionResult> {
  const parsed = z
    .object({ id: uuid, approve: z.boolean(), why: reason, issuer: z.string().regex(/^[a-z0-9][a-z0-9-]{1,40}$/).nullable() })
    .safeParse({ id, approve, why, issuer: issuer || null });
  if (!parsed.success) return invalid("ops.credential_review", parsed.error.issues[0]?.message ?? "Choose a decision and give a reason.");
  return run("ops.credential_review", [`/ops/evidence/credentials/${id}`, "/ops/evidence"], (w) =>
    w.opsReviewCredential({ credentialId: id, approve, reason: parsed.data.why, issuerId: approve ? (parsed.data.issuer ?? "") : "" }),
  );
}

export async function claimReviewFlag(id: number, claim: boolean): Promise<ActionResult> {
  if (!z.object({ id: z.number().int().positive(), claim: z.boolean() }).safeParse({ id, claim }).success) return invalid("ops.flag_claim", "That flag doesn't exist.");
  return run("ops.flag_claim", [`/ops/evidence/flags/${id}`, "/ops/evidence"], (w) => w.opsClaimReviewFlag({ id: String(id), claim }));
}

export async function resolveReviewFlag(id: number, upheld: boolean, why: string): Promise<ActionResult> {
  const parsed = z.object({ id: z.number().int().positive(), upheld: z.boolean(), why: reason }).safeParse({ id, upheld, why });
  if (!parsed.success) return invalid("ops.flag_resolve", parsed.error.issues[0]?.message ?? "Choose a decision and give a reason.");
  return run("ops.flag_resolve", [`/ops/evidence/flags/${id}`, "/ops/evidence"], (w) => w.opsResolveReviewFlag({ flagId: String(id), upheld, note: parsed.data.why }));
}

