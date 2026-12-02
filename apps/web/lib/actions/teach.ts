"use server";

import { fail as closedFail } from "@/lib/actions/result";

/** The faculty portal waits (decision 11 of 2026-11-22): no service owns its data in this phase (W13). */
const FACULTY_CLOSED = closedFail("not_now", "The faculty portal isn't open yet.");

import type { Route } from "next";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext, type ActionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import type { CreateVentureInput } from "@/lib/actions/ventures";
import { AUDIENCES, DIFFICULTIES } from "@/lib/teach/constants";

/**
 * Teacher portal actions (PRD 5.21). Each validates its input, checks the session and calls one
 * SQL function that re-checks the teacher's status, ownership and every limit itself
 * (supabase/migrations/*_teacher_portal.sql). The user id never comes from the browser.
 */

const uuid = z.uuid();
const skillId = z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/);
const invalid = (ctx: ActionContext, message: string) => {
  ctx.done("refused", { error_code: "invalid_input" });
  return fail("invalid_input", message);
};

// ---------------------------------------------------------------------------
// Verification and settings
// ---------------------------------------------------------------------------
const applySchema = z.object({
  department: z.string().trim().min(2, "Enter your department (at least 2 characters).").max(80, "Keep it under 80 characters."),
  title: z.string().trim().min(2, "Enter your title (at least 2 characters).").max(80, "Keep it under 80 characters."),
});

export async function requestTeacherRole(...args: unknown[]): Promise<ActionResult<{ status: string }>> {
  void args;
  return FACULTY_CLOSED;
}

const settingsSchema = z.object({
  optIn: z.boolean(),
  cap: z.number().int().min(1, "The weekly limit is between 1 and 50.").max(50, "The weekly limit is between 1 and 50."),
  skills: z.array(skillId).max(30, "Choose up to 30 skills."),
  digest: z.boolean(),
});

export async function saveTeacherSettings(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

// ---------------------------------------------------------------------------
// Ideas
// ---------------------------------------------------------------------------
const ideaSchema = z.object({
  title: z.string().trim().min(3, "Give the idea a title of at least 3 characters.").max(100, "Keep the title under 100 characters."),
  brief: z.string().trim().min(1, "Describe the project.").max(2000, "Keep the brief under 2,000 characters."),
  skills: z.array(skillId).min(1, "Choose at least one skill.").max(10, "Choose up to 10 skills."),
  difficulty: z.enum(DIFFICULTIES),
  teamSize: z.number().int().min(2, "A team is 2 to 6 people.").max(6, "A team is 2 to 6 people."),
  durationWeeks: z.number().int().min(1, "Duration is 1 to 52 weeks.").max(52, "Duration is 1 to 52 weeks."),
  deliverables: z.string().trim().min(1, "Say what the teams hand in.").max(500, "Keep it under 500 characters."),
  maxTeams: z.number().int().min(1, "Allow 1 to 50 teams.").max(50, "Allow 1 to 50 teams."),
  deadline: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Use a date.").or(z.literal("")),
  courseLabel: z.string().trim().max(60, "Keep the label under 60 characters."),
  audience: z.enum(AUDIENCES),
});
export type IdeaInput = z.input<typeof ideaSchema>;

export async function saveIdea(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function setIdeaOpen(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

// A student starts a venture from an idea: the same fields as a new venture, linked and with the teacher invited.
const startSchema = z.object({
  title: z.string().trim().min(3, "Give it a title of at least 3 characters.").max(80, "Keep the title under 80 characters."),
  description: z.string().trim().min(1, "Describe what you're building.").max(4000, "Keep it under 4,000 characters."),
  visibility: z.enum(["public", "university", "unlisted"]),
  skillIds: z.array(skillId).max(10),
  teamSize: z.number().int().min(2).max(6),
  roles: z.array(z.object({ title: z.string().trim().min(2).max(60), skillIds: z.array(skillId).max(5), slots: z.number().int().min(1).max(5) })).max(6),
  questions: z.array(z.string().trim().min(3, "Each question needs at least 3 characters.").max(200)).max(3),
});

export async function startVentureFromIdea(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return FACULTY_CLOSED;
}

// ---------------------------------------------------------------------------
// Supervision
// ---------------------------------------------------------------------------
export async function inviteSupervisor(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function respondSupervision(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function endSupervision(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function postSupervisorComment(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function confirmAsSupervisor(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

// ---------------------------------------------------------------------------
// Reviews
// ---------------------------------------------------------------------------
export async function requestReview(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function startReview(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function closeReviewRequest(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

const reviewSchema = z.object({
  request: uuid,
  rubric: z.object(
    Object.fromEntries(
      ["scope", "technical", "collaboration", "documentation", "outcome"].map((k) => [
        k,
        z.object({
          score: z.number().int().min(1, "Score every part from 1 to 5.").max(5, "Score every part from 1 to 5."),
          comment: z.string().trim().min(3, "Add a short comment to every part.").max(500, "Keep each comment under 500 characters."),
        }),
      ]),
    ) as Record<string, z.ZodObject<{ score: z.ZodNumber; comment: z.ZodString }>>,
  ),
  comments: z.string().trim().max(2000, "Keep the overall comment under 2,000 characters."),
});
export type ReviewInput = z.input<typeof reviewSchema>;

export async function submitReview(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

// ---------------------------------------------------------------------------
// Endorsements and code checks
// ---------------------------------------------------------------------------
const endorseSchema = z.object({
  ventureId: uuid,
  endorseeId: uuid,
  items: z
    .array(z.object({ skillId, evidenceId: uuid.nullable() }))
    .min(1, "Choose at least one skill.")
    .max(5, "Choose up to 5 skills.")
    .refine((items) => new Set(items.map((i) => i.skillId)).size === items.length, "Choose each skill once."),
  note: z.string().trim().max(280, "Keep the note under 280 characters.").optional(),
});
export type TeacherEndorseInput = z.input<typeof endorseSchema>;

export async function teacherEndorse(...args: unknown[]): Promise<ActionResult<{ count: number }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function claimTeacherCheck(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

const rubricPart = z.object({ pass: z.boolean(), comment: z.string().trim().max(500).optional() });
export async function gradeTeacherCheck(...args: unknown[]): Promise<ActionResult<{ passed: boolean }>> {
  void args;
  return FACULTY_CLOSED;
}
