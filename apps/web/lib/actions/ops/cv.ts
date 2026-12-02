"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { credentials } from "@/lib/services/credentials";

/**
 * /ops CV revocation (PRD 5.26; decisions.md 2026-10-01): trust reviewers on two-factor revoke one version or
 * all of a student's, with a reason; credentials checks the role, audits before and after and tells the student.
 */
export async function opsRevokeCv(id: string, all: boolean, why: string): Promise<ActionResult<number>> {
  const ctx = await actionContext("ops.cv_revoke");
  const parsed = z
    .object({ id: z.uuid(), all: z.boolean(), why: z.string().trim().min(3, "Give a reason.").max(2000, "Keep the reason under 2,000 characters.") })
    .safeParse({ id, all, why });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Give a reason.");
  }
  return serviceAction(
    ctx,
    async () => (await (await credentials()).opsRevokeCv({ recordId: parsed.data.id, all: parsed.data.all, reason: parsed.data.why })).revoked,
    { revalidate: ["/ops/evidence"] },
  );
}
