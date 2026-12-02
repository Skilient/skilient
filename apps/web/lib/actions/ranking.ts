"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { people } from "@/lib/services/people";

/**
 * Leaderboard opt-out (PRD 5.17): off every board; the tier still shows on the profile and cards. People
 * only ever changes the caller's own profile.
 */
export async function setLeaderboardOptOut(optOut: boolean): Promise<ActionResult<boolean>> {
  const ctx = await actionContext("ranking.leaderboard_opt_out");
  const parsed = z.boolean().safeParse(optOut);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose on or off.");
  }
  return serviceAction(ctx, async () => (await (await people()).setLeaderboardOptOut({ out: parsed.data })).out, {
    revalidate: ["/settings/privacy", "/leaderboard"],
  });
}
