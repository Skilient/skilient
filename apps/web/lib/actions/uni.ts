"use server";

import { randomBytes, randomUUID } from "node:crypto";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { rpcAction } from "@/lib/actions/recruit-run";
import { fail, type ActionResult } from "@/lib/actions/result";
import { Code } from "@connectrpc/connect";
import { doc } from "@/lib/services/doc";
import { ServiceError } from "@/lib/services/transport";
import { serviceAction } from "@/lib/services/action";
import { uploadFile } from "@/lib/services/media";
import { market } from "@/lib/services/market";
import { people } from "@/lib/services/people";
import { sha256Hex } from "@/lib/data/recruit-public";
import { sendEmail } from "@/lib/email/send";
import { fairInviteEmail, uniAdminInviteEmail } from "@/lib/email/templates";
import { brandColourError } from "@/lib/ecosphere/contrast";
import { ADMIN_ROLE_LABELS, BADGE_ICONS, EVENT_TYPES, MODULES, sensitiveTopic } from "@/lib/uni/constants";

/**
 * University-portal actions (PRD 5.23). Each validates its input with Zod and calls one market method that
 * re-checks the admin's role, two-factor, the plan and every limit itself (billing's entitlements arrive as
 * events). The user id never comes from the browser; one JSON log line per call through actionContext.
 */

const uuid = z.uuid();
const optUuid = z.union([uuid, z.literal(""), z.null()]).optional().transform((v) => (v ? v : null));
const text = (min: number, max: number, label: string) =>
  z.string().trim().min(min, `${label} needs at least ${min} characters.`).max(max, `${label} is at most ${max} characters.`);
const reason = text(3, 500, "The reason");
const email = z.string().trim().toLowerCase().max(254).pipe(z.email("Enter a valid email address."));
// datetime-local inputs carry no offset: they are Pakistan time (UTC+5, no daylight saving).
const datetime = z.string().trim().min(1, "Pick a date and time.")
  .transform((v) => (/([zZ]|[+-]\d{2}:?\d{2})$/.test(v) ? v : `${v.length === 16 ? `${v}:00` : v}+05:00`))
  .refine((v) => !Number.isNaN(Date.parse(v)), "Pick a date and time.")
  .transform((v) => new Date(v).toISOString());
const date = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Pick a date.");
const role = z.enum(["admin", "career", "coordinator", "comms"]);
const PORTAL = ["/uni"];

// ---------------------------------------------------------------------------
// Claim and invites
// ---------------------------------------------------------------------------
const claimSchema = z.object({ title: text(2, 80, "Your title"), note: z.string().trim().max(1000).optional() });
const LETTER_MAX = 5 * 1024 * 1024;
/** The letter is a PDF the browser posts here: its bytes are checked, then media stores it in the caller's folder. */
export async function submitClaim(formData: FormData): Promise<ActionResult<string>> {
  const ctx = await actionContext("uni.claim");
  const parsed = claimSchema.safeParse({ title: formData.get("title"), note: formData.get("note") ?? undefined });
  const file = formData.get("letter");
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  if (!(file instanceof File) || file.size === 0) return fail("invalid_input", "Choose the letter (a PDF).");
  const bytes = new Uint8Array(await file.arrayBuffer());
  if (bytes.byteLength > LETTER_MAX || Buffer.from(bytes.subarray(0, 5)).toString("latin1") !== "%PDF-") {
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", "That file isn't a PDF we can accept (up to 5 MB).");
  }
  return serviceAction(
    ctx,
    async () => {
      const path = await uploadFile("university-claims", bytes, "application/pdf");
      return (await (await market()).submitUniClaim({ title: parsed.data.title, note: parsed.data.note ?? "", path })).claimId;
    },
    { revalidate: ["/uni/claim"] },
  );
}

const inviteSchema = z
  .object({ email, role, departmentId: optUuid })
  .refine((v) => (v.role === "coordinator") === Boolean(v.departmentId), { message: "A department coordinator needs a department.", path: ["departmentId"] });
export async function inviteAdmin(input: z.input<typeof inviteSchema>): Promise<ActionResult<{ link: string; emailed: boolean }>> {
  const ctx = await actionContext("uni.invite_admin");
  const parsed = inviteSchema.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the email address.");
  }
  const token = randomBytes(32).toString("base64url");
  const result = await serviceAction(
    ctx,
    async () => {
      const m = await market();
      await m.inviteUniAdmin({ email: parsed.data.email, role: parsed.data.role, departmentId: parsed.data.departmentId ?? "", tokenHash: sha256Hex(token) });
      return doc<{ name?: string } | null>((await m.myUni({})).json)?.name ?? "your university";
    },
    { revalidate: ["/uni/settings/admins"] },
  );
  if (!result.ok) return result;
  const university = result.data;
  const link = `${ctx.origin}/uni/join?invite=${token}`;
  const emailed = await sendEmail(uniAdminInviteEmail(parsed.data.email, { university, role: ADMIN_ROLE_LABELS[parsed.data.role], link }), ctx.requestId);
  return { ok: true, data: { link, emailed } };
}
export async function revokeAdminInvite(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.revoke_invite", schema: uuid, input: id, run: async (v) => {
      await (await market()).revokeUniInvite({ inviteId: v });
    }, revalidate: ["/uni/settings/admins"] });
}
export async function acceptAdminInvite(id: string): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.accept_invite", schema: uuid, input: id, run: async (v) => (await (await market()).acceptUniInvite({ inviteId: v })).universityId, revalidate: PORTAL });
}
export async function setAdminRole(input: { userId: string; role: string; departmentId?: string | null }): Promise<ActionResult> {
  return rpcAction({
    name: "uni.set_admin_role",
    schema: z.object({ userId: uuid, role, departmentId: optUuid }),
    input,
    run: async (v) => {
      await (await market()).setUniAdminRole({ userId: v.userId, role: v.role, departmentId: v.departmentId ?? "" });
    },
    revalidate: ["/uni/settings/admins"],
  });
}
export async function removeAdmin(userId: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.remove_admin", schema: uuid, input: userId, run: async (v) => {
      await (await market()).removeUniAdmin({ userId: v });
    }, revalidate: ["/uni/settings/admins"] });
}
export async function transferOwnership(userId: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.transfer_ownership", schema: uuid, input: userId, run: async (v) => {
      await (await market()).transferUniOwnership({ userId: v });
    }, revalidate: PORTAL });
}

// ---------------------------------------------------------------------------
// Domains, final-year batch, structure
// ---------------------------------------------------------------------------
const domainSchema = z.object({
  domain: z.string().trim().toLowerCase().regex(/^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+$/, "Enter a domain like students.example.edu.pk."),
  kind: z.enum(["student", "faculty", "both"]),
  reason,
});
export async function requestDomain(input: z.input<typeof domainSchema>): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.request_domain", schema: domainSchema, input, run: async (v) => (await (await market()).requestUniDomain({ domain: v.domain, kind: v.kind, reason: v.reason })).requestId, revalidate: ["/uni/settings/domains"] });
}
const batchSchema = z.object({ year: z.union([z.coerce.number().int().min(2000).max(2100), z.literal(""), z.null()]).transform((v) => (v === "" ? null : v)), reason });
export async function requestFinalYear(input: z.input<typeof batchSchema>): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.request_final_year", schema: batchSchema, input, run: async (v) => (await (await market()).requestFinalYearBatch({ year: v.year ?? 0, reason: v.reason })).requestId, revalidate: ["/uni/sponsorship"] });
}
export async function saveDepartment(input: { id?: string | null; name: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.save_department", schema: z.object({ id: optUuid, name: text(2, 80, "The name") }), input, run: async (v) => (await (await market()).saveDepartment({ departmentId: v.id ?? "", name: v.name })).departmentId, revalidate: ["/uni/people"] });
}
export async function deleteDepartment(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.delete_department", schema: uuid, input: id, run: async (v) => {
      await (await market()).deleteDepartment({ departmentId: v });
    }, revalidate: ["/uni/people"] });
}
export async function saveProgramme(input: { departmentId: string; name: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.save_programme", schema: z.object({ departmentId: uuid, name: text(2, 80, "The name") }), input, run: async (v) => (await (await market()).saveProgramme({ programmeId: "", departmentId: v.departmentId, name: v.name })).programmeId, revalidate: ["/uni/people"] });
}
export async function deleteProgramme(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.delete_programme", schema: uuid, input: id, run: async (v) => {
      await (await market()).deleteProgramme({ programmeId: v });
    }, revalidate: ["/uni/people"] });
}

// ---------------------------------------------------------------------------
// Teachers
// ---------------------------------------------------------------------------
export async function approveTeacher(userId: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.approve_teacher", schema: uuid, input: userId, run: async () => {
      throw new ServiceError("market", "not_found", Code.NotFound, []);
    }, revalidate: ["/uni/people"] });
}
export async function revokeTeacher(input: { userId: string; reason: string }): Promise<ActionResult> {
  return rpcAction({ name: "uni.revoke_teacher", schema: z.object({ userId: uuid, reason }), input, run: async () => {
      throw new ServiceError("market", "not_found", Code.NotFound, []);
    }, revalidate: ["/uni/people"] });
}
export async function setTeacherDepartment(input: { userId: string; departmentId: string }): Promise<ActionResult> {
  return rpcAction({ name: "uni.teacher_department", schema: z.object({ userId: uuid, departmentId: uuid }), input, run: async () => {
      throw new ServiceError("market", "not_found", Code.NotFound, []);
    }, revalidate: ["/uni/people"] });
}
const csvRow = z.object({ email, department: z.string().trim().max(80).optional(), title: z.string().trim().max(80).optional() });
export async function importFaculty(input: { csv: string }): Promise<ActionResult<number>> {
  const rows = input.csv
    .split(/\r?\n/)
    .map((l) => l.split(",").map((c) => c.trim().replace(/^"|"$/g, "")))
    .filter((c) => c[0] && c[0].includes("@"))
    .map(([e, department, title]) => ({ email: e, department, title }));
  return rpcAction({ name: "uni.import_faculty", schema: z.array(csvRow).min(1, "Paste at least one row: email, department, title.").max(2000), input: rows, run: async () => {
      throw new ServiceError("market", "not_found", Code.NotFound, []);
    }, revalidate: ["/uni/people"] });
}

// ---------------------------------------------------------------------------
// Ecosphere
// ---------------------------------------------------------------------------
const modulesSchema = z.object(Object.fromEntries(MODULES.map((m) => [m.key, z.boolean()])) as Record<(typeof MODULES)[number]["key"], z.ZodBoolean>);
export async function saveModules(input: z.input<typeof modulesSchema>): Promise<ActionResult> {
  return rpcAction({ name: "uni.modules", schema: modulesSchema, input, run: async (v) => {
      await (await market()).saveEcosphereModules({ json: JSON.stringify(v) });
    }, revalidate: ["/uni/settings/ecosphere"] });
}
const hex = z.string().regex(/^#[0-9a-fA-F]{6}$/, "Use a colour like #1F4E79.");
const pair = z.object({ light: hex, dark: hex }).nullable();
const brandingSchema = z
  .object({ primary: pair, accent: pair, welcome: z.string().trim().max(1000, "Keep the welcome under 1,000 characters.") })
  .superRefine((v, ctx) => {
    const error = brandColourError({ primary: v.primary, accent: v.accent });
    if (error) ctx.addIssue({ code: "custom", message: error, path: ["primary"] });
  });
export async function saveBranding(input: z.input<typeof brandingSchema>): Promise<ActionResult> {
  return rpcAction({ name: "uni.branding", schema: brandingSchema, input, run: async (v) => {
      await (await market()).saveBranding({ json: JSON.stringify(v) });
    }, revalidate: ["/uni/settings/branding"] });
}
const structureSchema = z.object({
  labels: z.record(z.string().regex(/^(19|20|21)\d{2}$/), z.string().trim().min(1).max(30)),
  categories: z.array(z.string().trim().min(2).max(40)).max(20, "Up to 20 categories."),
});
export async function saveStructure(input: z.input<typeof structureSchema>): Promise<ActionResult> {
  return rpcAction({ name: "uni.structure", schema: structureSchema, input, run: async (v) => {
      await (await market()).saveEcosphereStructure({ labelsJson: JSON.stringify(v.labels), categories: v.categories });
    }, revalidate: ["/uni/settings/ecosphere"] });
}
export async function changeSlug(slug: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.slug", schema: z.string().trim().toLowerCase().regex(/^[a-z0-9]+(-[a-z0-9]+)*$/, "Use lowercase letters, numbers and single hyphens.").min(3).max(60), input: slug, run: async () => {
      throw new ServiceError("market", "not_found", Code.NotFound, []);
    }, revalidate: ["/uni/settings/branding"] });
}
const block = z.discriminatedUnion("type", [
  z.object({ type: z.literal("text"), text: z.string().trim().min(1).max(5000) }),
  z.object({ type: z.literal("image"), path: z.string().regex(/^[0-9a-f-]{36}\/[0-9a-f-]{36}\.webp$/), caption: z.string().max(200).optional() }),
  z.object({ type: z.literal("links"), items: z.array(z.object({ label: z.string().trim().min(1).max(80), url: z.string().regex(/^https:\/\/\S+$/).max(500) })).min(1).max(20) }),
  z.object({ type: z.literal("announcements"), count: z.number().int().min(1).max(10) }),
  z.object({ type: z.literal("events"), count: z.number().int().min(1).max(10) }),
  z.object({ type: z.literal("ventures"), ids: z.array(uuid).min(1).max(12) }),
  z.object({ type: z.literal("faculty"), ids: z.array(uuid).min(1).max(12) }),
]);
const pageSchema = z.object({
  id: optUuid,
  slug: z.string().trim().toLowerCase().regex(/^[a-z0-9]+(-[a-z0-9]+)*$/, "Use lowercase letters, numbers and single hyphens.").max(40),
  title: text(2, 80, "The title"),
  blocks: z.array(block).max(30),
  published: z.boolean(),
  position: z.number().int().min(1).max(10),
});
export async function savePage(input: z.input<typeof pageSchema>): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.page", schema: pageSchema, input, run: async (v) => (await (await market()).saveEcospherePage({ pageId: v.id ?? "", json: JSON.stringify({ slug: v.slug, title: v.title, blocks: v.blocks, published: v.published, position: v.position }) })).pageId, revalidate: ["/uni/settings/ecosphere"], invalidMessage: "Check the page's blocks." });
}
export async function deletePage(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.page_delete", schema: uuid, input: id, run: async (v) => {
      await (await market()).deleteEcospherePage({ pageId: v });
    }, revalidate: ["/uni/settings/ecosphere"] });
}
const questionSchema = z.object({
  prompt: text(5, 200, "The question").refine((v) => !sensitiveTopic(v), "Questions can't ask about religion, ethnicity, health, politics or income."),
  options: z.array(z.string().trim().min(1).max(60)).min(2, "Give 2 to 6 options.").max(6, "Give 2 to 6 options.")
    .refine((o) => !o.some(sensitiveTopic), "Questions can't ask about religion, ethnicity, health, politics or income."),
});
export async function saveQuestion(input: z.input<typeof questionSchema>): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.question", schema: questionSchema, input, run: async (v) => (await (await market()).saveUniQuestion({ prompt: v.prompt, options: v.options })).questionId, revalidate: ["/uni/settings/ecosphere"] });
}
export async function removeQuestion(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.question_remove", schema: uuid, input: id, run: async (v) => {
      await (await market()).removeUniQuestion({ questionId: v });
    }, revalidate: ["/uni/settings/ecosphere"] });
}

// Awards (never affect ranking)
const badgeSchema = z.object({ id: optUuid, name: text(2, 60, "The name"), description: z.string().trim().max(300).optional(), icon: z.enum(BADGE_ICONS) });
export async function saveBadge(input: z.input<typeof badgeSchema>): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.badge", schema: badgeSchema, input, run: async (v) => (await (await market()).saveBadge({ badgeId: v.id ?? "", json: JSON.stringify({ name: v.name, description: v.description ?? "", icon: v.icon }) })).badgeId, revalidate: ["/uni/people/awards"] });
}
export async function archiveBadge(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.badge_archive", schema: uuid, input: id, run: async (v) => {
      await (await market()).archiveBadge({ badgeId: v });
    }, revalidate: ["/uni/people/awards"] });
}
export async function awardBadge(input: { badgeId: string; student: string; note?: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.award", schema: z.object({ badgeId: uuid, student: text(3, 254, "The username or email"), note: z.string().trim().max(300).optional() }), input, run: async (v) => (await (await market()).awardBadge({ badgeId: v.badgeId, student: v.student, note: v.note ?? "" })).awardId, revalidate: ["/uni/people/awards"] });
}
export async function revokeAward(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.award_revoke", schema: uuid, input: id, run: async (v) => {
      await (await market()).revokeAward({ awardId: v });
    }, revalidate: ["/uni/people/awards"] });
}

// Calendar
export async function saveSemester(input: { name: string; starts: string; ends: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.semester", schema: z.object({ name: text(2, 60, "The name"), starts: date, ends: date }), input, run: async (v) => (await (await market()).uniSaveSemester({ name: v.name, startsOn: v.starts, endsOn: v.ends })).semesterId, revalidate: ["/uni/settings/calendar"] });
}
export async function deleteSemester(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.semester_delete", schema: uuid, input: id, run: async (v) => {
      await (await market()).uniDeleteSemester({ semesterId: v });
    }, revalidate: ["/uni/settings/calendar"] });
}
export async function addExamPeriod(input: { starts: string; ends: string; reason: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.exam_add", schema: z.object({ starts: date, ends: date, reason }), input, run: async (v) => (await (await market()).uniAddExamPeriod({ startsOn: v.starts, endsOn: v.ends, reason: v.reason })).examPeriodId, revalidate: ["/uni/settings/calendar"] });
}
export async function removeExamPeriod(input: { id: string; reason: string }): Promise<ActionResult> {
  return rpcAction({ name: "uni.exam_remove", schema: z.object({ id: uuid, reason }), input, run: async (v) => {
      await (await market()).uniRemoveExamPeriod({ examPeriodId: v.id, reason: v.reason });
    }, revalidate: ["/uni/settings/calendar"] });
}

// ---------------------------------------------------------------------------
// Announcements, events, moderation
// ---------------------------------------------------------------------------
const announceSchema = z.object({
  body: text(1, 2000, "The announcement"),
  category: z.string().trim().max(40).optional(),
  expiresDays: z.coerce.number().int().min(1).max(90),
  pinDays: z.coerce.number().int().min(0).max(7),
  departments: z.array(uuid).max(30),
  batches: z.array(z.coerce.number().int().min(1980).max(2100)).max(10),
});
export async function postAnnouncement(input: z.input<typeof announceSchema>): Promise<ActionResult<string>> {
  return rpcAction({
    name: "uni.announce",
    schema: announceSchema,
    input,
    run: async (v) => (await (await market()).uniPostAnnouncement({ json: JSON.stringify({ body: v.body, category: v.category || null, expires_days: v.expiresDays, pin_days: v.pinDays, departments: v.departments, batches: v.batches }) })).postId,
    revalidate: ["/uni/announcements", "/feed"],
  });
}
export async function endAnnouncement(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.announce_end", schema: uuid, input: id, run: async (v) => {
      await (await market()).uniEndAnnouncement({ postId: v });
    }, revalidate: ["/uni/announcements"] });
}
const eventSchema = z
  .object({
    id: optUuid,
    type: z.enum(EVENT_TYPES),
    scope: z.enum(["university", "global"]),
    title: text(3, 120, "The title"),
    description: z.string().trim().max(4000).optional(),
    startsAt: datetime,
    endsAt: datetime,
    location: z.string().trim().max(120).optional(),
    link: z.union([z.string().trim().regex(/^https:\/\/\S+$/, "Links start with https://").max(500), z.literal("")]).optional(),
    capacity: z.union([z.coerce.number().int().min(1).max(20000), z.literal("")]).optional(),
  })
  .refine((v) => Boolean(v.location) || Boolean(v.link), { message: "Give a place or an https:// link.", path: ["location"] })
  .refine((v) => v.endsAt > v.startsAt, { message: "The event ends after it starts.", path: ["endsAt"] });
export async function saveEvent(input: z.input<typeof eventSchema>): Promise<ActionResult<string>> {
  return rpcAction({
    name: "uni.event",
    schema: eventSchema,
    input,
    run: async (v) => (await (await market()).saveEvent({ eventId: v.id ?? "", json: JSON.stringify({ type: v.type, scope: v.scope, title: v.title, description: v.description ?? "", starts_at: v.startsAt, ends_at: v.endsAt, location: v.location ?? "", link: v.link ?? "", capacity: v.capacity === "" || v.capacity === undefined ? "" : String(v.capacity) }) })).eventId,
    revalidate: ["/uni/events", "/events"],
  });
}
export async function cancelEvent(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.event_cancel", schema: uuid, input: id, run: async (v) => {
      await (await market()).cancelEvent({ eventId: v });
    }, revalidate: ["/uni/events", "/events"] });
}
export async function hideContent(input: { type: "post" | "comment"; id: string; reason: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.hide", schema: z.object({ type: z.enum(["post", "comment"]), id: uuid, reason }), input, run: async (v) => (await (await market()).uniHide({ targetType: v.type, targetId: v.id, reason: v.reason })).hideId, revalidate: ["/uni/moderation", "/feed"] });
}

// ---------------------------------------------------------------------------
// Hackathons and job fairs
// ---------------------------------------------------------------------------
const hackSchema = z.object({
  id: optUuid,
  title: text(3, 100, "The title"),
  brief: text(100, 6000, "The brief"),
  startsAt: datetime,
  endsAt: datetime,
  teamSize: z.coerce.number().int().min(1).max(3),
  skills: z.array(z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/)).min(1, "Pick 1 to 5 skills.").max(5, "Pick 1 to 5 skills."),
  prize: text(3, 300, "The prize"),
  rubric: z.array(z.object({ criterion: text(2, 80, "Each criterion"), weight: z.coerce.number().int().min(1).max(100) })).min(2).max(6)
    .refine((r) => r.reduce((s, c) => s + c.weight, 0) === 100, "The weights add up to 100."),
  openToAll: z.boolean(),
  judges: z.array(uuid).min(1, "Pick 1 to 5 teachers to judge.").max(5, "Pick 1 to 5 teachers to judge."),
});
export async function saveHackathon(input: z.input<typeof hackSchema>): Promise<ActionResult<string>> {
  return rpcAction({
    name: "uni.hackathon", entitlement: "uni.hackathons",
    schema: hackSchema,
    input,
    run: async (v) => (await (await market()).saveHackathon({ competitionId: v.id ?? "", json: JSON.stringify({ title: v.title, brief: v.brief, starts_at: v.startsAt, ends_at: v.endsAt, team_size: v.teamSize, skills: v.skills.map((skill) => ({ skill })), prize: v.prize, rubric: v.rubric.map((r) => ({ criterion: r.criterion, weight: String(r.weight) })), open_to_all: v.openToAll, judges: v.judges }) })).competitionId,
    revalidate: ["/uni/hackathons"],
  });
}
export async function finishHackathon(id: string): Promise<ActionResult> {
  return rpcAction({ name: "uni.hackathon_finish", schema: uuid, input: id, run: async (v) => {
      await (await market()).finishHackathon({ competitionId: v });
    }, revalidate: ["/uni/hackathons"] });
}
export async function judgeScore(input: { teamId: string; scores: Record<string, number>; feedback?: string }): Promise<ActionResult> {
  return rpcAction({ name: "teach.judge_score", schema: z.object({ teamId: uuid, scores: z.record(z.string(), z.number().min(0).max(10)), feedback: z.string().max(2000).optional() }), input, run: async (v) => {
      await (await market()).judgeScoreTeam({ teamId: v.teamId, scoresJson: JSON.stringify(v.scores), feedback: v.feedback ?? "" });
    }, revalidate: ["/teach/judging"] });
}

const fairSchema = z.object({ id: optUuid, title: text(3, 120, "The title"), description: z.string().trim().max(4000).optional(), startsAt: datetime, endsAt: datetime })
  .refine((v) => v.endsAt > v.startsAt, { message: "The fair ends after it starts.", path: ["endsAt"] });
export async function saveFair(input: z.input<typeof fairSchema>): Promise<ActionResult<string>> {
  return rpcAction({ name: "uni.fair", entitlement: "uni.job_fairs", schema: fairSchema, input, run: async (v) => (await (await market()).saveJobFair({ fairId: v.id ?? "", json: JSON.stringify({ title: v.title, description: v.description ?? "", starts_at: v.startsAt, ends_at: v.endsAt }) })).fairId, revalidate: ["/uni/fairs"] });
}
export async function setFairStatus(input: { id: string; action: "publish" | "cancel" }): Promise<ActionResult> {
  return rpcAction({ name: "uni.fair_status", schema: z.object({ id: uuid, action: z.enum(["publish", "cancel"]) }), input, run: async (v) => {
      await (await market()).setJobFairStatus({ fairId: v.id, action: v.action });
    }, revalidate: ["/uni/fairs"] });
}
export async function inviteFairCompany(input: { fairId: string; email: string }): Promise<ActionResult<{ link: string; emailed: boolean }>> {
  const ctx = await actionContext("uni.fair_invite");
  const parsed = z.object({ fairId: uuid, email }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the email address.");
  }
  const token = randomBytes(32).toString("base64url");
  const result = await serviceAction(
    ctx,
    async () => {
      const m = await market();
      await m.inviteFairCompany({ fairId: parsed.data.fairId, email: parsed.data.email, tokenHash: sha256Hex(token) });
      return doc<{ university?: string; fair?: string } | null>((await m.fairInvitePreview({ tokenHash: sha256Hex(token) })).json);
    },
    { revalidate: [`/uni/fairs/${parsed.data.fairId}`] },
  );
  if (!result.ok) return result;
  const p = result.data;
  const link = `${ctx.origin}/fairs/invite?token=${token}`;
  const emailed = await sendEmail(fairInviteEmail(parsed.data.email, { university: p?.university ?? "A university", fair: p?.fair ?? "a job fair", link }), ctx.requestId);
  return { ok: true, data: { link, emailed } };
}

// Student and recruiter sides of a fair
export async function acceptFairInvite(token: string): Promise<ActionResult<string>> {
  return rpcAction({ name: "fair.accept_invite", schema: z.string().min(20).max(100), input: token, run: async (v) => (await (await market()).acceptFairInvite({ tokenHash: sha256Hex(v) })).boothId, revalidate: ["/recruit"] });
}
export async function joinQueue(boothId: string): Promise<ActionResult<number>> {
  return rpcAction({ name: "fair.join", schema: uuid, input: boothId, run: async (v) => (await (await market()).joinFairQueue({ boothId: v })).position, });
}
export async function leaveBooth(boothId: string): Promise<ActionResult> {
  return rpcAction({ name: "fair.leave", schema: uuid, input: boothId, run: async (v) => {
      await (await market()).leaveFairBooth({ boothId: v });
    }, });
}
export async function answerCall(queueId: string): Promise<ActionResult<string>> {
  return rpcAction({ name: "fair.answer", schema: uuid, input: queueId, run: async (v) => (await (await market()).answerFairCall({ queueId: v })).threadId, });
}
export async function bookSlot(slotId: string): Promise<ActionResult> {
  return rpcAction({ name: "fair.book", schema: uuid, input: slotId, run: async (v) => {
      await (await market()).bookFairSlot({ slotId: v });
    }, });
}
export async function callNext(boothId: string): Promise<ActionResult<string>> {
  return rpcAction({ name: "fair.call_next", schema: uuid, input: boothId, run: async (v) => (await (await market()).fairCallNext({ boothId: v })).threadId, });
}
export async function markFair(input: { kind: "done" | "held"; id: string }): Promise<ActionResult> {
  return rpcAction({ name: "fair.mark", schema: z.object({ kind: z.enum(["done", "held"]), id: uuid }), input, run: async (v) => {
      await (await market()).fairMark({ kind: v.kind, id: v.id });
    }, });
}
export async function saveBooth(input: { boothId: string; roles: string; about?: string }): Promise<ActionResult> {
  return rpcAction({ name: "fair.booth", schema: z.object({ boothId: uuid, roles: z.string().max(900), about: z.string().max(1000).optional() }), input, run: async (v) => {
      await (await market()).saveBooth({ boothId: v.boothId, roles: v.roles.split(",").map((r) => r.trim()).filter(Boolean), about: v.about ?? "" });
    }, });
}
export async function addSlots(input: { boothId: string; startsAt: string; count: number; minutes: number }): Promise<ActionResult<number>> {
  return rpcAction({ name: "fair.slots", schema: z.object({ boothId: uuid, startsAt: datetime, count: z.coerce.number().int().min(1).max(40), minutes: z.coerce.number().int().min(15).max(60) }), input, run: async (v) => (await (await market()).addBoothSlots({ boothId: v.boothId, startsAt: v.startsAt, count: v.count, minutes: v.minutes })).added, });
}

// ---------------------------------------------------------------------------
// Students: events, questions
// ---------------------------------------------------------------------------
export async function rsvpEvent(id: string): Promise<ActionResult> {
  return rpcAction({ name: "event.rsvp", schema: uuid, input: id, run: async (v) => {
      await (await market()).rsvpEvent({ eventId: v });
    }, revalidate: ["/events"] });
}
export async function cancelRsvp(id: string): Promise<ActionResult> {
  return rpcAction({ name: "event.cancel_rsvp", schema: uuid, input: id, run: async (v) => {
      await (await market()).cancelRsvp({ eventId: v });
    }, revalidate: ["/events"] });
}
export async function checkIn(input: { id: string; token: string }): Promise<ActionResult<string>> {
  return rpcAction({ name: "event.check_in", schema: z.object({ id: uuid, token: z.string().regex(/^[0-9a-f]{24}$/, "That code isn't valid; scan the screen again.") }), input, run: async (v) => (await (await market()).checkInEvent({ eventId: v.id, token: v.token })).result, });
}
export async function answerQuestion(input: { questionId: string; option: number | null }): Promise<ActionResult> {
  return rpcAction({ name: "uni.answer_question", schema: z.object({ questionId: uuid, option: z.number().int().min(0).max(5).nullable() }), input, run: async (v) => {
      await (await market()).answerUniQuestion({ questionId: v.questionId, option: v.option ?? 0, clear: v.option === null });
    }, revalidate: ["/feed"] });
}
export async function dismissQuestions(): Promise<ActionResult> {
  return rpcAction({ name: "uni.dismiss_questions", schema: z.literal(true), input: true, run: async () => {
      await (await people()).setUiState({ key: "uni_questions_dismissed", valueJson: "true" });
    }, revalidate: ["/feed"] });
}

// ---------------------------------------------------------------------------
// Staff (/ops/universities)
// ---------------------------------------------------------------------------
const decideSchema = z.object({ id: uuid, approve: z.boolean(), reason });
export async function decideClaim(input: z.input<typeof decideSchema>): Promise<ActionResult> {
  return rpcAction({ name: "ops.uni_claim", schema: decideSchema, input, run: async (v) => {
      await (await market()).decideUniClaim({ claimId: v.id, approve: v.approve, reason: v.reason });
    }, revalidate: ["/ops/universities"] });
}
export async function decideDomain(input: z.input<typeof decideSchema>): Promise<ActionResult> {
  return rpcAction({ name: "ops.uni_domain", schema: decideSchema, input, run: async (v) => {
      await (await market()).decideUniDomain({ requestId: v.id, approve: v.approve, reason: v.reason });
    }, revalidate: ["/ops/universities"] });
}
export async function decideFinalYear(input: z.input<typeof decideSchema>): Promise<ActionResult> {
  return rpcAction({ name: "ops.uni_final_year", schema: decideSchema, input, run: async (v) => {
      await (await market()).decideFinalYearBatch({ requestId: v.id, approve: v.approve, reason: v.reason });
    }, revalidate: ["/ops/universities"] });
}
export async function opsRemoveQuestion(input: { id: string; reason: string }): Promise<ActionResult> {
  return rpcAction({ name: "ops.uni_question", schema: z.object({ id: uuid, reason }), input, run: async (v) => {
      await (await market()).opsRemoveUniQuestion({ questionId: v.id, reason: v.reason });
    }, revalidate: ["/ops/universities"] });
}

// ---------------------------------------------------------------------------
// Branding and page images: re-encoded to WebP by sharp, stored in the university's folder of
// the public university-media bucket (the storage policy needs an owner/admin on two-factor)
// ---------------------------------------------------------------------------
const IMAGE_MAX_BYTES = 8 * 1024 * 1024;
export async function uploadUniImage(formData: FormData): Promise<ActionResult<{ path: string }>> {
  const ctx = await actionContext("uni.upload_image");
  const kind = String(formData.get("kind") ?? "");
  const file = formData.get("file");
  if (!["logo", "cover", "page"].includes(kind) || !(file instanceof File) || file.size === 0 || file.size > IMAGE_MAX_BYTES) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose a JPEG, PNG or WebP image up to 8 MB.");
  }
  const { reencodeImage, reencodeToFit, ImageRejected } = await import("@/lib/images/reencode");
  let data: Buffer;
  try {
    const input = Buffer.from(await file.arrayBuffer());
    data = kind === "logo" ? await reencodeImage(input, "avatar") : kind === "cover" ? await reencodeImage(input, "cover") : (await reencodeToFit(input)).data;
  } catch (err) {
    ctx.done("refused", { error_code: err instanceof ImageRejected ? err.message : "decode_failed" });
    return fail("invalid_file", "That image couldn't be read. Use a JPEG, PNG or WebP up to 6,000 px.");
  }
  return serviceAction(ctx, async () => {
    const m = await market();
    const u = doc<{ university_id?: string; role?: string } | null>((await m.myUni({})).json);
    if (!u?.university_id || !["owner", "admin"].includes(u.role ?? "")) throw new ServiceError("market", "not_allowed", Code.PermissionDenied, []);
    // The image goes into the university's folder of the public bucket; media checks the caller may write there.
    const path = await uploadFile("university-media", new Uint8Array(data), "image/webp", u.university_id);
    if (kind !== "page") await m.setBrandingImage({ kind, path });
    return { path };
  }, { revalidate: ["/uni/settings/branding"] });
}
export async function clearBrandingImage(kind: "logo" | "cover"): Promise<ActionResult> {
  return rpcAction({ name: "uni.clear_image", schema: z.enum(["logo", "cover"]), input: kind, run: async (v) => {
      await (await market()).setBrandingImage({ kind: v, path: "" });
    }, revalidate: ["/uni/settings/branding"] });
}

/** The organiser's rotating check-in QR (30-second windows): the code comes from SQL, the QR is drawn here. */
export async function checkinCode(eventId: string): Promise<ActionResult<{ qr: string; url: string; changesAt: string; going: number; checkedIn: number }>> {
  const ctx = await actionContext("event.checkin_code");
  const parsed = uuid.safeParse(eventId);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Unknown event.");
  }
  const result = await serviceAction(ctx, async () =>
    doc<{ token: string; changes_at: string; going: number; checked_in: number }>((await (await market()).eventCheckinCode({ eventId: parsed.data })).json),
  );
  if (!result.ok) return result;
  const { qrDataUri } = await import("@/lib/cv/qr");
  const url = `${ctx.origin}/events/${parsed.data}/attend?t=${result.data.token}`;
  return { ok: true, data: { qr: await qrDataUri(url), url, changesAt: result.data.changes_at, going: result.data.going, checkedIn: result.data.checked_in } };
}
