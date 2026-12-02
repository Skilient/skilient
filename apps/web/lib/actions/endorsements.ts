"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { viewerId } from "@/lib/services/server";
import { work } from "@/lib/services/work";

/**
 * Peer endorsements (PRD 5.16). Each action validates its input and calls one work method that re-checks
 * membership, blocks and every limit itself. The endorser is always the signed-in user.
 */

const uuid = z.uuid();
const endorseInput = z.object({
  ventureId: uuid,
  endorseeId: uuid,
  items: z
    .array(z.object({ skillId: z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/), evidenceId: uuid.nullable() }))
    .min(1, "Choose at least one skill.")
    .max(5, "Choose up to 5 skills.")
    .refine((items) => new Set(items.map((i) => i.skillId)).size === items.length, "Choose each skill once."),
  note: z.string().trim().max(280, "Keep the note under 280 characters.").optional(),
});
export type EndorseInput = z.input<typeof endorseInput>;

export async function endorse(input: EndorseInput): Promise<ActionResult<{ count: number }>> {
  const ctx = await actionContext("endorsements.endorse");
  const parsed = endorseInput.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    const message = parsed.error.issues[0]?.message ?? "Check your choices.";
    return fail("invalid_input", message.startsWith("Invalid") ? "Check your choices." : message);
  }
  const v = parsed.data;
  if (v.endorseeId === (await viewerId())) {
    ctx.done("refused", { error_code: "forbidden" });
    return fail("forbidden", "You can't endorse yourself.");
  }
  const result = await serviceAction(
    ctx,
    async () => {
      const r = await (await work()).endorse({
        endorseeId: v.endorseeId,
        ventureId: v.ventureId,
        items: v.items.map((i) => ({ skillId: i.skillId, evidenceId: i.evidenceId ?? "" })),
        note: v.note ?? "",
      });
      // Write check: work returns how many endorsements it stored.
      if (r.given !== v.items.length) throw new Error("endorsement_count_mismatch");
      return { count: r.given };
    },
    { revalidate: [`/ventures/${v.ventureId}/team`] },
  );
  return result;
}

/** The endorsee hides an endorsement they received (or shows it again). */
export async function hideEndorsement(id: string, hidden: boolean, username: string): Promise<ActionResult> {
  const ctx = await actionContext("endorsements.hide");
  const parsed = z.object({ id: uuid, hidden: z.boolean(), username: z.string().regex(/^[a-z0-9_]{3,30}$/) }).safeParse({ id, hidden, username });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That endorsement doesn't exist.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await work()).hideEndorsement({ endorsementId: id, hidden });
      return null;
    },
    { revalidate: [`/profile/${parsed.data.username}`, `/profile/${parsed.data.username}/skills`] },
  );
}
