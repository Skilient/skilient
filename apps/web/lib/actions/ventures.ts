"use server";

import type { Route } from "next";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import { storeImages } from "@/lib/images/stored-images";
import { serviceAction } from "@/lib/services/action";
import { work } from "@/lib/services/work";

/**
 * Ventures (PRD 5.7, 5.15, 5.28). Each action validates its input and calls one work method that re-checks
 * ownership, membership and the lifecycle itself. The user id comes from the token, never from the browser.
 */

const uuid = z.uuid();
const skillIds = z.array(z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/)).max(10);
const httpsUrl = z
  .string()
  .trim()
  .max(500)
  .refine((v) => v === "" || /^https:\/\/[^\s]+$/.test(v), "Use a full https:// link.");

const invalid = (ctx: Awaited<ReturnType<typeof actionContext>>, message = "Refresh the page and try again."): ActionResult<never> => {
  ctx.done("refused", { error_code: "invalid_input" });
  return fail("invalid_input", message);
};

/** One call to work with the action's logging, refusals and revalidation. */
const run = <T>(
  ctx: Awaited<ReturnType<typeof actionContext>>,
  paths: string[],
  f: (w: Awaited<ReturnType<typeof work>>) => Promise<T>,
  wording?: Record<string, string>,
) => serviceAction(ctx, async () => f(await work()), { revalidate: paths, wording });

// ---------------------------------------------------------------------------
// Create and edit
// ---------------------------------------------------------------------------

const ventureFields = z.object({
  title: z.string().trim().min(3, "Give it a title of at least 3 characters.").max(80, "Keep the title under 80 characters."),
  description: z.string().trim().min(1, "Describe what you're building.").max(4000, "Keep it under 4,000 characters."),
  visibility: z.enum(["public", "university", "unlisted"]),
  stage: z.enum(["idea", "prototype", "launched", "revenue"]).nullable().optional(),
  pitchUrl: httpsUrl.optional(),
  affiliation: z.string().trim().max(120).optional(),
  skillIds,
  teamSize: z.number().int().min(2).max(6),
});

const createInput = ventureFields.extend({
  type: z.enum(["project", "startup"]),
  roles: z
    .array(z.object({ title: z.string().trim().min(2).max(60), skillIds: skillIds.max(5), slots: z.number().int().min(1).max(5) }))
    .max(6),
  questions: z.array(z.string().trim().min(3, "Each question needs at least 3 characters.").max(200)).max(3),
  ideaId: uuid.optional(),
});
export type CreateVentureInput = z.input<typeof createInput>;

export async function createVenture(input: CreateVentureInput): Promise<ActionResult<{ id: string }>> {
  const ctx = await actionContext("ventures.create");
  const parsed = createInput.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const v = parsed.data;
  const result = await run(
    ctx,
    ["/ventures"],
    async (w) => ({
      id: (
        await w.createVenture({
          type: v.type,
          title: v.title,
          description: v.description,
          visibility: v.visibility,
          stage: v.type === "startup" ? (v.stage ?? "idea") : "",
          pitchUrl: v.type === "startup" ? v.pitchUrl || "" : "",
          affiliation: v.type === "startup" ? v.affiliation || "" : "",
          skillIds: v.skillIds,
          teamSize: v.teamSize,
          roles: v.roles.map((r) => ({ title: r.title, skillIds: r.skillIds, slots: r.slots })),
          questions: v.questions,
          ideaId: v.ideaId ?? "",
        })
      ).ventureId,
    }),
    {
      venture_create_rate_limited: "You can start up to 5 ventures every 24 hours. Wait 24 hours and try again.",
      rate_limited: "You can start up to 5 ventures every 24 hours. Wait 24 hours and try again.",
    },
  );
  if (!result.ok) return result;
  redirect(`/ventures/${result.data.id}` as Route);
}

export async function updateVenture(ventureId: string, input: z.input<typeof ventureFields>): Promise<ActionResult> {
  const ctx = await actionContext("ventures.update");
  const parsed = z.object({ id: uuid, v: ventureFields }).safeParse({ id: ventureId, v: input });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues.map((i) => ({ ...i, path: i.path.slice(1) }))) });
  }
  const v = parsed.data.v;
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.updateVenture({
      ventureId,
      title: v.title,
      description: v.description,
      visibility: v.visibility,
      stage: v.stage ?? "",
      pitchUrl: v.pitchUrl ?? "",
      affiliation: v.affiliation ?? "",
      setSkillIds: true,
      skillIds: v.skillIds,
      teamSize: v.teamSize,
    });
    return null;
  });
}

const roleInput = z.object({
  ventureId: uuid,
  roleId: uuid.nullable(),
  title: z.string().trim().min(2, "Name the role (2 to 60 characters).").max(60),
  skillIds: skillIds.max(5),
  slots: z.number().int().min(1).max(5),
});

export async function saveVentureRole(input: z.input<typeof roleInput>): Promise<ActionResult> {
  const ctx = await actionContext("ventures.save_role");
  const parsed = roleInput.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the role's fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const r = parsed.data;
  return run(ctx, [`/ventures/${r.ventureId}`], async (w) => {
    await w.saveVentureRole({ ventureId: r.ventureId, roleId: r.roleId ?? "", title: r.title, skillIds: r.skillIds, slots: r.slots });
    return null;
  });
}

export async function deleteVentureRole(ventureId: string, roleId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.delete_role");
  if (!uuid.safeParse(ventureId).success || !uuid.safeParse(roleId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.deleteVentureRole({ ventureId, roleId });
    return null;
  });
}

export async function setVentureQuestions(ventureId: string, questions: string[]): Promise<ActionResult> {
  const ctx = await actionContext("ventures.set_questions");
  const parsed = z
    .object({ id: uuid, q: z.array(z.string().trim().min(3, "Each question needs at least 3 characters.").max(200)).max(3) })
    .safeParse({ id: ventureId, q: questions });
  if (!parsed.success) return invalid(ctx, "Each question needs 3 to 200 characters; at most 3 questions.");
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.setVentureQuestions({ ventureId, questions: parsed.data.q });
    return null;
  });
}

// ---------------------------------------------------------------------------
// Apply, decide, message
// ---------------------------------------------------------------------------

const applyInput = z.object({
  ventureId: uuid,
  roleId: uuid.nullable(),
  message: z.string().trim().min(1, "Say why you'd like to join.").max(1000, "Keep it under 1,000 characters."),
  answers: z.array(z.string().trim().min(1, "Answer every question.").max(500, "Keep each answer under 500 characters.")).max(3),
});

export async function applyToVenture(input: z.input<typeof applyInput>): Promise<ActionResult> {
  const ctx = await actionContext("ventures.apply");
  const parsed = applyInput.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check your application.", { fields: fieldErrors(parsed.error.issues) });
  }
  const a = parsed.data;
  return run(
    ctx,
    [`/ventures/${a.ventureId}`, "/requests"],
    async (w) => {
      await w.applyToVenture({ ventureId: a.ventureId, roleId: a.roleId ?? "", message: a.message, answers: a.answers });
      return null;
    },
    { rate_limited: "You can send up to 20 applications every 24 hours. Wait 24 hours and try again." },
  );
}

const REQUEST_PATHS = ["/requests", "/ventures"];

export async function withdrawApplication(threadId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.withdraw");
  if (!uuid.safeParse(threadId).success) return invalid(ctx);
  return run(ctx, REQUEST_PATHS, async (w) => {
    await w.withdrawApplication({ applicationId: threadId });
    return null;
  });
}

/** Only the owner can decide; work checks that itself (PRD 5.7). Optional decline note posts before declining (UX-071). */
export async function decideApplication(threadId: string, accept: boolean, note?: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.decide");
  if (!uuid.safeParse(threadId).success) return invalid(ctx);
  const trimmedNote = typeof note === "string" ? note.trim() : "";
  if (!accept && trimmedNote.length > 1000) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Keep the note under 1,000 characters.");
  }
  return run(ctx, REQUEST_PATHS, async (w) => {
    if (!accept && trimmedNote) {
      await w.addApplicationMessage({ applicationId: threadId, body: trimmedNote });
    }
    await w.decideApplication({ applicationId: threadId, accept });
    return null;
  });
}

export async function respondInvite(inviteId: string, accept: boolean): Promise<ActionResult> {
  const ctx = await actionContext("ventures.respond_invite");
  if (!uuid.safeParse(inviteId).success) return invalid(ctx);
  return run(ctx, REQUEST_PATHS, async (w) => {
    await w.respondInvite({ inviteId, accept });
    return null;
  });
}

/** Opening /requests: applications and invites stay to answer, the Ventures badge clears. */
export async function markRequestsSeen(): Promise<ActionResult> {
  const ctx = await actionContext("ventures.requests_seen");
  return run(ctx, [], async (w) => {
    await w.markRequestsSeen({});
    return null;
  });
}

export async function revokeInvite(inviteId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.revoke_invite");
  if (!uuid.safeParse(inviteId).success) return invalid(ctx);
  return run(ctx, REQUEST_PATHS, async (w) => {
    await w.revokeInvite({ inviteId });
    return null;
  });
}

export async function sendApplicationMessage(threadId: string, body: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.application_message");
  const parsed = z.object({ id: uuid, body: z.string().trim().min(1, "Write a message.").max(1000) }).safeParse({ id: threadId, body });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Write a message of up to 1,000 characters.", { fields: { body: "Write a message of up to 1,000 characters." } });
  }
  return run(ctx, ["/requests"], async (w) => {
    await w.addApplicationMessage({ applicationId: threadId, body: parsed.data.body });
    return null;
  });
}

// ---------------------------------------------------------------------------
// Team and lifecycle (owner, except leave)
// ---------------------------------------------------------------------------

export async function inviteToVenture(ventureId: string, username: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.invite");
  const parsed = z
    .object({ id: uuid, username: z.string().trim().toLowerCase().regex(/^@?[a-z0-9_]{3,30}$/, "Enter a Skilient username.") })
    .safeParse({ id: ventureId, username });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter a Skilient username.", { fields: { username: "Enter a Skilient username." } });
  }
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.inviteToVenture({ ventureId, username: parsed.data.username.replace(/^@/, "") });
    return null;
  });
}

const memberInput = z.object({ ventureId: uuid, memberId: uuid });

export async function removeVentureMember(ventureId: string, memberId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.remove_member");
  if (!memberInput.safeParse({ ventureId, memberId }).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.removeVentureMember({ ventureId, memberId });
    return null;
  });
}

export async function transferVentureOwnership(ventureId: string, memberId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.transfer");
  if (!memberInput.safeParse({ ventureId, memberId }).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.transferVentureOwnership({ ventureId, memberId });
    return null;
  });
}

const TEAM_ROLES = ["lead", "developer", "designer", "researcher", "other"] as const;

export async function setMemberRole(ventureId: string, memberId: string, role: string): Promise<ActionResult> {
  if (!(TEAM_ROLES as readonly string[]).includes(role)) return fail("invalid_input", "Pick a role from the list.");
  const ctx = await actionContext("ventures.set_member_role");
  if (!memberInput.safeParse({ ventureId, memberId }).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.setMemberRole({ ventureId, memberId, teamRole: role });
    return null;
  });
}

export async function leaveVenture(ventureId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.leave");
  if (!uuid.safeParse(ventureId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.leaveVenture({ ventureId });
    return null;
  });
}

const STATUSES = ["in_progress", "completed", "abandoned"] as const;

export async function transitionVenture(ventureId: string, to: string): Promise<ActionResult> {
  if (!(STATUSES as readonly string[]).includes(to)) return fail("invalid_input", "Refresh the page and try again.");
  const ctx = await actionContext("ventures.transition");
  if (!uuid.safeParse(ventureId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`, "/ventures"], async (w) => {
    await w.transitionVenture({ ventureId, to });
    return null;
  });
}

export async function followVenture(ventureId: string, follow: boolean): Promise<ActionResult> {
  const ctx = await actionContext("ventures.follow");
  if (!uuid.safeParse(ventureId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.followVenture({ ventureId, follow });
    return null;
  });
}

export async function linkVentureRepo(ventureId: string, repoId: number | null): Promise<ActionResult> {
  if (repoId !== null && !(Number.isInteger(repoId) && repoId > 0)) return fail("invalid_input", "Pick a repository from the list.");
  const ctx = await actionContext("ventures.link_repo");
  if (!uuid.safeParse(ventureId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}`], async (w) => {
    await w.linkVentureRepo({ ventureId, repoId: BigInt(repoId ?? 0) });
    return null;
  });
}

// ---------------------------------------------------------------------------
// Updates and deliverables (members)
// ---------------------------------------------------------------------------

export async function postVentureUpdate(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("ventures.post_update");
  const ventureId = String(formData.get("ventureId") ?? "");
  const parsed = z.object({ id: uuid, body: z.string().trim().min(1, "Write an update.").max(2000, "Keep it under 2,000 characters.") })
    .safeParse({ id: ventureId, body: formData.get("body") });
  const files = formData.getAll("images").filter((f): f is File => f instanceof File && f.size > 0);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Write an update of up to 2,000 characters.", { fields: { body: "Write an update of up to 2,000 characters." } });
  }
  // Images are re-encoded (EXIF/GPS stripped) and stored through media; work attaches the paths and checks them.
  const stored = await storeImages(files);
  if (!stored.ok) {
    ctx.done(stored.code === "upload_failed" ? "error" : "refused", { error_code: stored.code });
    return fail(stored.code, stored.message, { requestId: ctx.requestId });
  }
  return run(ctx, [`/ventures/${parsed.data.id}/updates`], async (w) => {
    await w.postVentureUpdate({ ventureId: parsed.data.id, body: parsed.data.body, media: stored.images });
    return null;
  });
}

export async function deleteVentureUpdate(ventureId: string, updateId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.delete_update");
  if (!uuid.safeParse(updateId).success || !uuid.safeParse(ventureId).success) return invalid(ctx);
  // Work deletes the update; media removes the files once the update's media rows are gone.
  return run(ctx, [`/ventures/${ventureId}/updates`], async (w) => {
    await w.deleteVentureUpdate({ updateId });
    return null;
  });
}

export async function addVentureDeliverable(ventureId: string, label: string, url: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.add_deliverable");
  const parsed = z
    .object({
      id: uuid,
      label: z.string().trim().min(2, "Name it (2 to 80 characters).").max(80, "Keep the name under 80 characters."),
      url: z.string().trim().max(500).regex(/^https:\/\/[^\s]+$/, "Use a full https:// link."),
    })
    .safeParse({ id: ventureId, label, url });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the deliverable.", { fields: fieldErrors(parsed.error.issues) });
  }
  return run(ctx, [`/ventures/${ventureId}/deliverables`], async (w) => {
    await w.addVentureDeliverable({ ventureId, label: parsed.data.label, url: parsed.data.url });
    return null;
  });
}

export async function removeVentureDeliverable(ventureId: string, deliverableId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.remove_deliverable");
  if (!uuid.safeParse(deliverableId).success || !uuid.safeParse(ventureId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}/deliverables`], async (w) => {
    await w.removeVentureDeliverable({ deliverableId });
    return null;
  });
}

// ---------------------------------------------------------------------------
// Contribution log (PRD 5.14): insert-only; corrections within 24 h; teammates confirm
// ---------------------------------------------------------------------------

const KINDS = ["code", "design", "research", "docs", "management", "other"] as const;

const contributionFields = z.object({
  kind: z.enum(KINDS, "Pick what kind of work it was."),
  description: z.string().trim().min(1, "Describe what you did.").max(500, "Keep it under 500 characters."),
  evidenceUrl: z
    .string()
    .trim()
    .max(500, "Keep the link under 500 characters.")
    .refine((v) => v === "" || /^https?:\/\/[^\s]+$/.test(v), "Use a full link starting with https://."),
  hours: z
    .number("Enter hours as a number.")
    .positive("Hours must be more than 0.")
    .max(100, "At most 100 hours per entry.")
    .multipleOf(0.25, "Round to the nearest quarter hour.")
    .nullable(),
  // PRD 5.5 L3: a teammate's confirmation corroborates the skills an entry is tagged with.
  skillIds: skillIds.max(3, "Tag up to 3 skills.").optional(),
});
export type ContributionInput = z.input<typeof contributionFields>;

function contributionArgs(v: z.output<typeof contributionFields>) {
  return { kind: v.kind, description: v.description, evidenceUrl: v.evidenceUrl, hours: v.hours ?? 0, skillIds: v.skillIds ?? [] };
}

export async function logContribution(ventureId: string, input: ContributionInput): Promise<ActionResult<string>> {
  const ctx = await actionContext("ventures.log_contribution");
  const parsed = z.object({ id: uuid, v: contributionFields }).safeParse({ id: ventureId, v: input });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues.map((i) => ({ ...i, path: i.path.slice(1) }))) });
  }
  return run(ctx, [`/ventures/${ventureId}/contributions`], async (w) => (await w.logContribution({ ventureId, ...contributionArgs(parsed.data.v) })).contributionId);
}

export async function correctContribution(ventureId: string, entryId: string, input: ContributionInput): Promise<ActionResult<string>> {
  const ctx = await actionContext("ventures.correct_contribution");
  const parsed = z.object({ id: uuid, entry: uuid, v: contributionFields }).safeParse({ id: ventureId, entry: entryId, v: input });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues.map((i) => ({ ...i, path: i.path.slice(1) }))) });
  }
  return run(ctx, [`/ventures/${ventureId}/contributions`], async (w) => (await w.correctContribution({ originalId: entryId, ...contributionArgs(parsed.data.v) })).contributionId);
}

export async function confirmContribution(ventureId: string, entryId: string): Promise<ActionResult> {
  const ctx = await actionContext("ventures.confirm_contribution");
  if (!uuid.safeParse(ventureId).success || !uuid.safeParse(entryId).success) return invalid(ctx);
  return run(ctx, [`/ventures/${ventureId}/contributions`], async (w) => {
    await w.confirmContribution({ contributionId: entryId });
    return null;
  });
}
