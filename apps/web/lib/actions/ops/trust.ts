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

export async function claimCodeCheck(id: string, claim: boolean): Promise<ActionResult> {
  if (!z.object({ id: uuid, claim: z.boolean() }).safeParse({ id, claim }).success) return invalid("ops.code_check_claim", "That code check doesn't exist.");
  return run("ops.code_check_claim", [`/ops/evidence/code-checks/${id}`, "/ops/evidence"], (w) => w.opsClaimCodeCheck({ id, claim }));
}

const part = z.object({ pass: z.boolean(), comment: z.string().trim().max(500).optional() });

/** 3 of the 4 rubric parts pass (PRD 5.21); the feedback goes to the student. */
export async function gradeCodeCheck(
  id: string,
  rubric: { behaviour: z.input<typeof part>; design: z.input<typeof part>; change: z.input<typeof part>; accuracy: z.input<typeof part> },
  feedback: string,
): Promise<ActionResult<{ passed: boolean }>> {
  const ctx = await actionContext("ops.code_check_grade");
  const parsed = z
    .object({ id: uuid, rubric: z.object({ behaviour: part, design: part, change: part, accuracy: part }), feedback: reason })
    .safeParse({ id, rubric, feedback });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Mark all four parts and give feedback.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await work()).opsGradeCodeCheck({ checkId: id, rubricJson: JSON.stringify(parsed.data.rubric), feedback: parsed.data.feedback });
      return { passed: Object.values(parsed.data.rubric).filter((p) => p.pass).length >= 3 };
    },
    { revalidate: [`/ops/evidence/code-checks/${id}`, "/ops/evidence"] },
  );
}
