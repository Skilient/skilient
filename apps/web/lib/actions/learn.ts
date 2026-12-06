"use server";

import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { people } from "@/lib/services/people";
import { pktDate } from "@/lib/format/time";
import { TIP_IDS } from "@/lib/tips";

/**
 * The learning layer's small writes (PRD 5.27): tour progress, first-visit tips and the
 * progress card's dismissals. Each is one people method that only touches the caller's own
 * rows and refuses unknown ids.
 */

const tour = z.enum(["student", "faculty", "recruiter", "uni_admin"]);

export async function saveTourProgress(input: { tour: string; step: number; outcome: "progress" | "completed" | "skipped" }): Promise<ActionResult> {
  const ctx = await actionContext("learn.save_tour");
  const parsed = z
    .object({ tour, step: z.number().int().min(0).max(50), outcome: z.enum(["progress", "completed", "skipped"]) })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That tour step isn't valid.");
  }
  return serviceAction(ctx, async () => {
    await (await people()).saveTour({ tour: parsed.data.tour, step: parsed.data.step, outcome: parsed.data.outcome });
    return null;
  });
}

/** Settings → "Replay tour": forget the progress and start again on Home. */
export async function replayTour(): Promise<ActionResult> {
  const ctx = await actionContext("learn.replay_tour");
  const result = await serviceAction(ctx, async () => {
    await (await people()).restartTour({ tour: "student" });
    return null;
  });
  if (!result.ok) return result;
  redirect("/feed?tour=1");
}

export async function dismissTip(tipId: string): Promise<ActionResult> {
  const ctx = await actionContext("learn.dismiss_tip");
  const parsed = z.enum(TIP_IDS).safeParse(tipId);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That tip doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await people()).seeTip({ tip: parsed.data });
    return null;
  });
}

/** Hide the progress card until tomorrow (Pakistan time). */
export async function dismissProgressCard(): Promise<ActionResult> {
  const ctx = await actionContext("learn.dismiss_progress_card");
  return serviceAction(ctx, async () => {
    await (await people()).setUiState({ key: "progress_card_dismissed_on", valueJson: JSON.stringify(pktDate()) });
    return null;
  }, { revalidate: ["/feed"] });
}

/** Hide the getting-started checklist. Can be undone or restored from Settings (UX-039). */
export async function dismissChecklist(): Promise<ActionResult> {
  const ctx = await actionContext("learn.dismiss_checklist");
  return serviceAction(ctx, async () => {
    await (await people()).setUiState({ key: "checklist_dismissed", valueJson: "true" });
    return null;
  }, { revalidate: ["/feed", "/settings"] });
}

/** Restore the getting-started checklist on Home (UX-039). */
export async function restoreChecklist(): Promise<ActionResult> {
  const ctx = await actionContext("learn.restore_checklist");
  return serviceAction(ctx, async () => {
    await (await people()).setUiState({ key: "checklist_dismissed", valueJson: "false" });
    return null;
  }, { revalidate: ["/feed", "/settings"] });
}
