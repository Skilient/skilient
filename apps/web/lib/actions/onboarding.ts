"use server";

import type { Route } from "next";
import { redirect, RedirectType } from "next/navigation";
import { z } from "zod";
import { actionContext, type ActionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionError, type ActionResult } from "@/lib/actions/result";
import { onboardingPath } from "@/lib/auth/gate";
import {
  bioSchema,
  campusSchema,
  departmentSchema,
  formList,
  formText,
  graduationYearSchema,
  lookingForSchema,
  programmeSchema,
  usernameSchema,
} from "@/lib/profile/schema";
import { people } from "@/lib/services/people";
import { work } from "@/lib/services/work";
import { actionError, reasonOf } from "@/lib/services/refusals";
import { viewerClaims } from "@/lib/services/server";
import { refreshGate } from "@/lib/services/session-actions";

/**
 * Onboarding wizard (PRD 5.27) on people's step methods (W13): each step validates its form for inline
 * messages, people saves the slice and moves the saved step forward (never back), and the wizard goes on.
 */
async function begin(action: string): Promise<{ ctx: ActionContext; userId: string | null }> {
  const ctx = await actionContext(action);
  const claims = await viewerClaims();
  if (!claims) ctx.done("refused", { error_code: "no_session" });
  // A step submitted again after Finish (Back from the welcome screen): nothing to save, go home.
  if (claims?.gate?.onboarding_complete) {
    ctx.done("refused", { error_code: "already_onboarded", user_id: claims.sub });
    redirect("/feed", RedirectType.replace);
  }
  return { ctx, userId: claims?.sub ?? null };
}

const noSession = () => fail("no_session", "Your session expired. Sign in again to continue.");

/** People's refusals for a step, worded for its fields. */
function stepError(ctx: ActionContext, userId: string, error: unknown): ActionError {
  const reason = reasonOf(error, "people");
  if (reason === "already_onboarded") redirect("/feed", RedirectType.replace);
  ctx.done(reason ? "refused" : "error", { error_code: reason ?? "save_failed", user_id: userId });
  if (reason === "username_taken") return fail("username_taken", "That username is taken.", { fields: { username: "That username is taken. Try another." } });
  if (reason === "university_refused") return fail("university_refused", "Choose one of the universities listed.", { fields: { universityId: "Choose one of the universities listed." } });
  if (reason === "university_missing") return fail("university_missing", "Choose your university.", { fields: { universityId: "Choose your university." } });
  if (reason === "department_not_listed") return fail("invalid_input", "Choose one of your university's departments.", { fields: { department: "Choose one of your university's departments." } });
  if (!reason) return fail("unavailable", "Couldn't save this step. Try again.", { requestId: ctx.requestId });
  return actionError(error, ctx.requestId);
}

async function step(ctx: ActionContext, userId: string, completed: number, save: (p: Awaited<ReturnType<typeof people>>) => Promise<unknown>): Promise<ActionResult> {
  try {
    await save(await people());
  } catch (error) {
    return stepError(ctx, userId, error);
  }
  // The gate reads the saved step from the session token: refresh it now (identity's copy follows people's event).
  await refreshGate((g) => (g.onboarding_step ?? 1) >= completed + 1);
  ctx.done("ok", { user_id: userId, step: completed });
  redirect(onboardingPath(completed + 1) as Route);
}

// Step 1: university details
const universityStep = z.object({
  universityId: z.union([z.uuid(), z.literal("")]).optional(),
  department: departmentSchema,
  programme: programmeSchema,
  graduationYear: graduationYearSchema,
  campus: campusSchema,
});

export async function saveUniversityStep(formData: FormData): Promise<ActionResult> {
  const { ctx, userId } = await begin("onboarding.university");
  if (!userId) return noSession();
  const parsed = universityStep.safeParse({
    universityId: formText(formData, "universityId"),
    department: formText(formData, "department"),
    programme: formText(formData, "programme"),
    graduationYear: formText(formData, "graduationYear"),
    campus: formText(formData, "campus"),
  });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input", user_id: userId });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const d = parsed.data;
  return step(ctx, userId, 1, (p) =>
    p.saveUniversityStep({ universityId: d.universityId ?? "", department: d.department ?? "", programme: d.programme ?? "", graduationYear: d.graduationYear ?? 0, campus: d.campus ?? "" }),
  );
}

// Step 2: profile basics (the photo uploads on its own through setProfileImage)
const profileStep = z.object({ username: usernameSchema, bio: bioSchema });

export async function saveProfileStep(formData: FormData): Promise<ActionResult> {
  const { ctx, userId } = await begin("onboarding.profile");
  if (!userId) return noSession();
  const parsed = profileStep.safeParse({ username: formText(formData, "username"), bio: formText(formData, "bio") });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input", user_id: userId });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  return step(ctx, userId, 2, (p) => p.saveProfileStep({ username: parsed.data.username, bio: parsed.data.bio ?? "" }));
}

// Step 3: GitHub (skippable; the choice is only a note, the link itself is work's)
export async function saveGithubStep(formData: FormData): Promise<ActionResult> {
  const { ctx, userId } = await begin("onboarding.github");
  if (!userId) return noSession();
  const raw = formText(formData, "choice");
  const choice = raw === "connected" || raw === "later" ? raw : "skipped";
  return step(ctx, userId, 3, (p) => p.saveGithubStep({ choice }));
}

// Step 4: skills (also saves any self-named L0 claimed skills, UX-008)
export async function saveSkillsStep(formData?: FormData): Promise<ActionResult> {
  const { ctx, userId } = await begin("onboarding.skills");
  if (!userId) return noSession();
  if (formData?.get("claimedSkillsSubmitted") === "1") {
    const claimed = formList(formData, "claimedSkills")
      .filter((s) => /^[a-z0-9][a-z0-9-]{0,39}$/.test(s))
      .slice(0, 10);
    try {
      await (await work()).setClaimedSkills({ skillIds: claimed });
    } catch (error) {
      return stepError(ctx, userId, error);
    }
  }
  return step(ctx, userId, 4, (p) => p.saveSkillsStep({}));
}

// Step 5: what you're looking for + recruiter visibility
export async function saveLookingForStep(formData: FormData): Promise<ActionResult> {
  const { ctx, userId } = await begin("onboarding.looking_for");
  if (!userId) return noSession();
  const parsed = lookingForSchema.safeParse(formList(formData, "lookingFor"));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input", user_id: userId });
    return fail("invalid_input", "Pick from the options shown.");
  }
  return step(ctx, userId, 5, (p) => p.saveLookingForStep({ lookingFor: parsed.data, recruiterVisible: formData.get("recruiterVisible") === "on" }));
}

// Step 6: find your people, then finish
export async function finishOnboarding(): Promise<ActionResult> {
  const { ctx, userId } = await begin("onboarding.finish");
  if (!userId) return noSession();
  let completed = false;
  try {
    completed = (await (await people()).completeOnboarding({})).completed;
  } catch (error) {
    return stepError(ctx, userId, error);
  }
  if (!completed) {
    ctx.done("refused", { error_code: "incomplete", user_id: userId });
    return fail("incomplete", "A few details are still missing: your username, department and batch. Go back and fill them in.");
  }
  // The gate flags in the token change now, not at the next refresh.
  await refreshGate((g) => g.onboarding_complete === true);
  ctx.done("ok", { user_id: userId, step: 6 });
  // Replace, so Back from the welcome screen doesn't reopen the finished wizard.
  redirect("/onboarding/done", RedirectType.replace);
}
