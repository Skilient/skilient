"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { trust } from "@/lib/services/trust";
import { APPEAL_TYPES } from "@/lib/ops/appeals";

/** One appeal per decision, within 30 days (PRD 5.26). trust checks the decision is the caller's own. */
export async function submitAppeal(type: string, decisionId: string, body: string): Promise<ActionResult<string>> {
  const ctx = await actionContext("appeals.submit");
  const parsed = z
    .object({
      type: z.enum(APPEAL_TYPES),
      decisionId: z.uuid(),
      body: z.string().trim().min(10, "Explain your appeal in at least 10 characters.").max(2000, "Keep it under 2,000 characters."),
    })
    .safeParse({ type, decisionId, body });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  return serviceAction(
    ctx,
    async () => (await (await trust()).submitAppeal({ decisionType: parsed.data.type, decisionId: parsed.data.decisionId, body: parsed.data.body })).appealId,
    { revalidate: ["/appeals"] },
  );
}
