"use server";

import { z } from "zod";
import { openDm } from "@/lib/actions/chat";
import { actionContext } from "@/lib/actions/context";
import { proofAction } from "@/lib/actions/proof-run";
import { fail, type ActionResult } from "@/lib/actions/result";
import { shapeDrawer, type RawDrawer, type SkillDrawer } from "@/lib/data/growth";
import { serviceAction } from "@/lib/services/action";
import { work } from "@/lib/services/work";

/**
 * Paths, proof tasks and the skill swap (PRD 5.32). Every action: Zod input, the user from the token, one work
 * method that re-checks the caller (owner, reviewer, swap side), every limit and the friend rule, a typed
 * result and a JSON log line with the request id. Nothing here trusts a user id.
 */

type Work = Awaited<ReturnType<typeof work>>;

const uuid = z.uuid();
const skill = z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/, "That skill isn't recognised.");
const role = z.string().regex(/^[a-z][a-z0-9-]{1,30}$/, "That path isn't recognised.");
const PATHS = ["/me/paths", "/me"];
const SWAPS = ["/swaps"];

/** One command: validate, call a work method, revalidate. */
function command<S extends z.ZodType, T = null>(name: string, schema: S, revalidate: string[], run: (w: Work, v: z.output<S>) => Promise<T>) {
  return (input: unknown) =>
    proofAction<S, T>({ name, schema, input, revalidate, run: async (v) => run(await work(), v) });
}

// ---------------------------------------------------------------------------
// Paths
// ---------------------------------------------------------------------------

export const followPath = command("paths.follow", z.object({ role, follow: z.boolean() }), PATHS, async (w, v) => {
  await w.followPath({ role: v.role, follow: v.follow });
  return null;
});

/** The skill drawer, loaded when a square opens. */
export async function loadSkillDrawer(input: { skill: string; role?: string | null }): Promise<ActionResult<SkillDrawer>> {
  const ctx = await actionContext("paths.drawer");
  const parsed = z.object({ skill, role: role.nullish() }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That skill isn't recognised. Refresh the page.");
  }
  return serviceAction(ctx, async () =>
    shapeDrawer(JSON.parse((await (await work()).pathSkillDrawer({ skillId: parsed.data.skill, role: parsed.data.role ?? "" })).json) as RawDrawer),
  );
}

// ---------------------------------------------------------------------------
// Proof tasks
// ---------------------------------------------------------------------------

export const startTask = command("tasks.start", z.object({ taskId: uuid }), PATHS, async (w, v) => (await w.startTask({ taskId: v.taskId })).attemptId);

export const linkTaskRepo = command(
  "tasks.link_repo",
  z.object({ attemptId: uuid, repoId: z.coerce.number().int().positive("Pick a repository.") }),
  PATHS,
  async (w, v) => {
    await w.linkTaskRepo({ attemptId: v.attemptId, repoId: BigInt(v.repoId) });
    return null;
  },
);

export const submitTask = command("tasks.submit", z.object({ attemptId: uuid }), PATHS, async (w, v) => (await w.submitTask({ attemptId: v.attemptId })).status);

export const abandonTask = command("tasks.abandon", z.object({ attemptId: uuid }), PATHS, async (w, v) => {
  await w.abandonTask({ attemptId: v.attemptId });
  return null;
});

export const chooseTaskCodeCheck = command("tasks.code_check", z.object({ attemptId: uuid }), PATHS, async (w, v) => (await w.chooseTaskCodeCheck({ attemptId: v.attemptId })).checkId);

export const acceptTaskReview = command("tasks.review_accept", z.object({ reviewId: uuid }), PATHS, async (w, v) => {
  await w.acceptTaskReview({ reviewId: v.reviewId });
  return null;
});

export const declineTaskReview = command("tasks.review_decline", z.object({ reviewId: uuid }), PATHS, async (w, v) => {
  await w.declineTaskReview({ reviewId: v.reviewId });
  return null;
});

export const reviewTask = command(
  "tasks.review",
  z
    .object({
      reviewId: uuid,
      confirm: z.boolean(),
      note: z.string().trim().max(1000, "Keep the note under 1,000 characters."),
      ticks: z.array(z.boolean()).min(3).max(6),
    })
    .refine((v) => v.confirm || v.note.length >= 3, { message: "Say what needs to change.", path: ["note"] })
    .refine((v) => !v.confirm || v.ticks.every(Boolean), { message: "Confirm only when every item is met.", path: ["ticks"] }),
  PATHS,
  async (w, v) => {
    await w.reviewTask({ reviewId: v.reviewId, confirm: v.confirm, note: v.note, ticks: v.ticks });
    return null;
  },
);

// ---------------------------------------------------------------------------
// Skill swap
// ---------------------------------------------------------------------------

const note280 = z.string().trim().max(280, "Keep it under 280 characters.");

export const saveSwapOffer = command("swaps.offer", z.object({ skill, note: note280.optional(), on: z.boolean() }), SWAPS, async (w, v) => {
  await w.saveSwapOffer({ skillId: v.skill, note: v.note ?? "", on: v.on });
  return null;
});

export const saveSwapWant = command("swaps.want", z.object({ skill, note: note280.optional(), on: z.boolean() }), SWAPS, async (w, v) => {
  await w.saveSwapWant({ skillId: v.skill, note: v.note ?? "", on: v.on });
  return null;
});

const requestSchema = z.object({
  teacher: z.string().regex(/^[a-z0-9_]{3,30}$/, "That teacher isn't recognised."),
  skill,
  note: z.string().trim().max(500, "Keep the note under 500 characters.").optional(),
  times: z.string().trim().min(1, "Add at least one time that suits you.").max(200, "Keep the times under 200 characters."),
  offer: z.union([skill, z.literal("")]).optional(),
});

export const requestSwap = command("swaps.request", requestSchema, SWAPS, async (w, v) =>
  (await w.requestSwap({ teacherUsername: v.teacher, skillId: v.skill, note: v.note ?? "", preferredTimes: v.times, offeredSkillId: v.offer ?? "" })).swapId,
);

export const respondSwap = command("swaps.respond", z.object({ swapId: uuid, accept: z.boolean() }), [...SWAPS, "/chat"], async (w, v) => {
  await w.respondSwap({ swapId: v.swapId, accept: v.accept });
  return null;
});

export const cancelSwapRequest = command("swaps.cancel", z.object({ swapId: uuid }), SWAPS, async (w, v) => {
  await w.cancelSwapRequest({ swapId: v.swapId });
  return null;
});

export const endSwap = command("swaps.end", z.object({ swapId: uuid }), [...SWAPS, "/me/record"], async (w, v) => {
  await w.endSwap({ swapId: v.swapId });
  return null;
});

export const proposeSwapSession = command(
  "swaps.session_propose",
  z.object({
    swapId: uuid,
    // A datetime-local value in Pakistan time ("2026-11-20T17:30").
    startsAt: z
      .string()
      .regex(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/, "Pick a date and time.")
      .transform((s) => `${s}:00+05:00`),
    minutes: z.coerce.number().int().min(15, "At least 15 minutes.").max(240, "At most 4 hours."),
    place: z.string().trim().min(2, "Say where, or paste a link.").max(200, "Keep it under 200 characters."),
  }),
  SWAPS,
  async (w, v) => (await w.proposeSwapSession({ swapId: v.swapId, startsAt: v.startsAt, minutes: v.minutes, place: v.place })).sessionId,
);

export const respondSwapSession = command("swaps.session_respond", z.object({ sessionId: uuid, accept: z.boolean() }), SWAPS, async (w, v) => {
  await w.respondSwapSession({ sessionId: v.sessionId, accept: v.accept });
  return null;
});

export const cancelSwapSession = command("swaps.session_cancel", z.object({ sessionId: uuid }), SWAPS, async (w, v) => {
  await w.cancelSwapSession({ sessionId: v.sessionId });
  return null;
});

export const confirmSwapSession = command(
  "swaps.session_confirm",
  z
    .object({
      sessionId: uuid,
      happened: z.boolean(),
      minutes: z.coerce.number().int().min(15, "At least 15 minutes.").max(240, "At most 4 hours.").optional(),
      reason: z.enum(["teacher_absent", "learner_absent", "rescheduled", "other"]).optional(),
      note: note280.optional(),
    })
    .refine((v) => (v.happened ? v.minutes !== undefined : v.reason !== undefined), {
      message: "Say how long it was, or why it didn't happen.",
      path: ["minutes"],
    }),
  SWAPS,
  async (w, v) => {
    await w.confirmSwapSession({ sessionId: v.sessionId, happened: v.happened, minutes: v.minutes ?? 0, reason: v.reason ?? "", note: v.note ?? "" });
    return null;
  },
);

export const decideSwapNote = command("swaps.note_decide", z.object({ noteId: uuid, approve: z.boolean() }), SWAPS, async (w, v) => {
  await w.decideSwapNote({ noteId: v.noteId, approve: v.approve });
  return null;
});

/** Opens (or creates) the DM for an accepted swap and redirects to /chat/[id]. */
export async function openSwapDm(input: unknown): Promise<ActionResult> {
  const parsed = z.object({ username: z.string().trim().toLowerCase().regex(/^[a-z0-9_]{3,30}$/) }).safeParse(input);
  if (!parsed.success) return fail("invalid_input", "That person doesn't exist.");
  return openDm(parsed.data.username);
}
