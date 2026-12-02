"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, ok, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { identity } from "@/lib/services/identity";
import { people } from "@/lib/services/people";
import { refreshGate } from "@/lib/services/session-actions";

/**
 * Account deletion (PRD 5.25): asking starts a 14-day cooling-off in which the account can only reach the
 * page that cancels it; after that identity's deletion job removes it. The person types their own username to
 * confirm; it is compared with people's profile, never with anything the browser claims.
 */
export async function requestAccountDeletion(confirmation: string): Promise<ActionResult<{ deleteAfter: string }>> {
  const ctx = await actionContext("account.request_deletion");
  const parsed = z.string().trim().min(1, "Type your username to confirm.").max(60).safeParse(confirmation);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Type your username to confirm.");
  }
  const profile = await (await people()).getMyProfile({}).catch(() => null);
  if (profile && (!profile.username || profile.username !== parsed.data.toLowerCase())) {
    ctx.done("refused", { error_code: "confirmation_mismatch" });
    return fail("invalid_input", "That doesn't match your username.", { fields: { confirmation: "That doesn't match your username." } });
  }
  const result = await serviceAction(ctx, async () => (await (await identity()).requestAccountDeletion({})).deleteAfter);
  if (!result.ok) return result;
  await refreshGate((g) => g.status === "deleting");
  revalidatePath("/", "layout");
  return ok({ deleteAfter: result.data });
}

export async function cancelAccountDeletion(): Promise<ActionResult> {
  const ctx = await actionContext("account.cancel_deletion");
  const result = await serviceAction(ctx, async () => {
    await (await identity()).cancelAccountDeletion({});
    return null;
  });
  if (result.ok) {
    await refreshGate((g) => g.status !== "deleting");
    revalidatePath("/", "layout");
  }
  return result;
}
