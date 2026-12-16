"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { proofAction } from "@/lib/actions/proof-run";
import { fail, type ActionResult } from "@/lib/actions/result";
import { ImageRejected, reencodeToFit } from "@/lib/images/reencode";
import { serviceAction } from "@/lib/services/action";
import { community } from "@/lib/services/community";
import { uploadFile } from "@/lib/services/media";
import { viewerId } from "@/lib/services/server";
import { EVENT_TYPES, QUESTION_KINDS } from "@/lib/societies/constants";

/**
 * Events (PRD 5.31; December rework part 3). Zod here, everything again in community: who may host (a society's
 * officers, or a student as themself), eligibility, seat locks, prices within PKR 100–10,000, the registration
 * window, check-in rules. The user id never comes from the browser: a null `societyId` means "as me".
 */

const uuid = z.uuid();
const iso = z.iso.datetime({ offset: true, message: "Pick a date and time." });
const https = z
  .string()
  .trim()
  .max(500)
  .refine((v) => v === "" || /^https:\/\/[^\s]+$/.test(v), "Use a full https:// link.");

const eventSchema = z
  .object({
    societyId: uuid.nullable(),
    orgId: uuid.nullable().optional().default(null),
    id: uuid.optional(),
    type: z.enum(EVENT_TYPES.map((t) => t.value) as [string, ...string[]]),
    title: z.string().trim().min(3, "Give the event a title.").max(120, "Keep the title under 120 characters."),
    description: z.string().trim().max(4000, "Keep the description under 4,000 characters.").default(""),
    coverPath: z
      .string()
      .regex(/^[0-9a-f-]{36}\/[0-9a-f-]{36}\.webp$/)
      .nullable()
      .default(null),
    location: z.string().trim().max(200).default(""),
    link: https.default(""),
    sessions: z
      .array(z.object({ title: z.string().trim().max(80).default(""), startsAt: iso, endsAt: iso }))
      .min(1, "Add a session.")
      .max(10, "Up to 10 sessions."),
    ticketTypes: z
      .array(
        z.object({
          name: z.string().trim().min(2, "Name every ticket type.").max(60),
          capacity: z.number().int().min(1, "Capacity is at least 1.").max(10000),
          pricePkr: z.number().int().min(100, "Prices are PKR 100 to 10,000.").max(10000, "Prices are PKR 100 to 10,000.").nullable(),
        }),
      )
      .min(1, "Add a ticket type.")
      .max(5, "Up to 5 ticket types."),
    eligibility: z.object({
      scope: z.enum(["university", "all", "groups", "universities", "public"]),
      departments: z.array(z.string().trim().min(1).max(80)).max(30).default([]),
      batches: z.array(z.number().int().min(2000).max(2100)).max(10).default([]),
      universities: z.array(uuid).max(20, "Up to 20 universities.").default([]),
    }),
    team: z.object({ min: z.number().int().min(2).max(6), max: z.number().int().min(2).max(6) }).nullable().default(null),
    approvalMode: z.enum(["automatic", "manual"]),
    registrationOpensAt: iso.nullable().default(null),
    registrationClosesAt: iso.nullable().default(null),
    questions: z
      .array(
        z.object({
          label: z.string().trim().min(3, "Write each question out.").max(200),
          kind: z.enum(QUESTION_KINDS.map((k) => k.value) as [string, ...string[]]),
          options: z.array(z.string().trim().min(1).max(80)).max(10).default([]),
          required: z.boolean(),
        }),
      )
      .max(8, "Up to 8 questions."),
    recordKinds: z.array(z.enum(["attended", "completed", "result"])).max(3).default([]),
    completedMin: z.number().int().min(1).max(20).nullable().default(null),
    volunteerHours: z.boolean().default(false),
    refundPolicy: z.enum(["none", "until"]),
    refundDays: z.number().int().min(1).max(60).nullable().default(null),
    cohosts: z.array(z.string().trim().min(1).max(80)).max(3).default([]),
    cohostUsernames: z.array(z.string().trim().min(1).max(40)).max(3, "Up to 3 co-hosts.").default([]),
  })
  .refine((v) => (v.societyId === null && !v.orgId) || v.recordKinds.length > 0, { message: "Pick at least one Record entry.", path: ["recordKinds"] })
  .refine((v) => v.eligibility.scope !== "universities" || v.eligibility.universities.length > 0, {
    message: "Pick at least one university.",
    path: ["eligibility"],
  })
  .refine((v) => v.location.length >= 2 || v.link.length > 0, { message: "Add a place or a link.", path: ["location"] })
  .refine((v) => v.sessions.every((s) => new Date(s.endsAt) > new Date(s.startsAt)), { message: "Each session ends after it starts.", path: ["sessions"] })
  .refine((v) => !v.team || v.team.min <= v.team.max, { message: "The smallest team can't be bigger than the largest.", path: ["team"] })
  .refine((v) => v.refundPolicy === "none" || v.refundDays !== null, { message: "Say how many days before the event refunds close.", path: ["refundDays"] })
  .refine((v) => v.questions.every((q) => (q.kind === "single" || q.kind === "multi" ? q.options.length >= 2 : true)), {
    message: "Choice questions need at least 2 options.",
    path: ["questions"],
  });

export type EventInput = z.input<typeof eventSchema>;

export async function saveSocietyEvent(input: unknown) {
  return proofAction<typeof eventSchema, string>({
    name: "events.save",
    schema: eventSchema,
    input,
    run: async (v) =>
      (
        await (await community()).saveSocietyEvent({
          societyId: v.societyId ?? "",
          orgId: v.orgId ?? "",
          asMe: v.societyId === null && !v.orgId,
          eventId: v.id ?? "",
          type: v.type,
          title: v.title,
          description: v.description,
          coverPath: v.coverPath ?? "",
          location: v.location,
          link: v.link,
          sessions: v.sessions.map((s) => ({ title: s.title, startsAt: s.startsAt, endsAt: s.endsAt })),
          ticketTypes: v.ticketTypes.map((t) => ({ name: t.name, capacity: t.capacity, pricePkr: t.pricePkr ?? 0 })),
          eligibility: {
            scope: v.eligibility.scope,
            departments: v.eligibility.departments,
            batches: v.eligibility.batches,
            universities: v.eligibility.scope === "universities" ? v.eligibility.universities : [],
          },
          teamMin: v.team?.min ?? 0,
          teamMax: v.team?.max ?? 0,
          approvalMode: v.approvalMode,
          registrationOpensAt: v.registrationOpensAt ?? "",
          registrationClosesAt: v.registrationClosesAt ?? "",
          questions: v.questions.map((q) => ({ label: q.label, kind: q.kind, options: q.kind === "single" || q.kind === "multi" ? q.options : [], required: q.required })),
          recordKinds: v.recordKinds,
          completedMin: v.recordKinds.includes("completed") ? (v.completedMin ?? 0) : 0,
          volunteerHours: v.volunteerHours,
          refundPolicy: v.refundPolicy,
          refundDays: v.refundPolicy === "until" ? (v.refundDays ?? 0) : 0,
          cohosts: v.cohosts,
          cohostUsernames: v.cohostUsernames,
        })
      ).eventId,
  });
}

/**
 * A cover image, re-encoded and stored through media in the society's folder, or in the student host's own folder
 * (their id from the session); the form saves its path with the event and community checks the folder is the host's.
 */
export async function uploadEventCover(form: FormData): Promise<ActionResult<{ path: string }>> {
  const ctx = await actionContext("events.cover");
  const raw = form.get("societyId") ?? form.get("orgId");
  const hostFolder = raw ? uuid.safeParse(raw) : null;
  const folder = hostFolder ? (hostFolder.success ? hostFolder.data : null) : await viewerId();
  const file = form.get("cover");
  if (!folder || !(file instanceof File) || file.size === 0 || file.size > 5 * 1024 * 1024) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose an image up to 5 MB.");
  }
  let image: Buffer;
  try {
    image = (await reencodeToFit(Buffer.from(await file.arrayBuffer()), 1600)).data;
  } catch (err) {
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", err instanceof ImageRejected && err.reason === "too_large" ? "That image is too big (max 6,000 × 6,000 pixels)." : "Use a JPEG, PNG or WebP image.");
  }
  return serviceAction(
    ctx,
    async () => ({ path: await uploadFile("society-media", image, "image/webp", folder) }),
    { wording: { forbidden: "Only the event's host adds a cover." } },
  );
}

const eventId = z.object({ eventId: uuid });

export async function publishEvent(input: unknown) {
  return proofAction({
    name: "events.publish",
    schema: eventId,
    input,
    run: async (v) => {
      await (await community()).publishEvent({ eventId: v.eventId });
      return null;
    },
  });
}

export async function cancelSocietyEvent(input: unknown) {
  return proofAction({
    name: "events.cancel",
    schema: z.object({ eventId: uuid, reason: z.string().trim().min(5, "Tell registrants why.").max(500) }),
    input,
    run: async (v) => {
      await (await community()).cancelSocietyEvent({ eventId: v.eventId, reason: v.reason });
      return null;
    },
  });
}

export async function answerCohost(input: unknown) {
  return proofAction({
    name: "events.answer_cohost",
    schema: z.object({ eventId: uuid, societyId: uuid.nullable().default(null), accept: z.boolean() }),
    input,
    run: async (v) => {
      await (await community()).answerCohost({ eventId: v.eventId, societyId: v.societyId ?? "", accept: v.accept });
      return null;
    },
  });
}

const registerSchema = z.object({
  eventId: uuid,
  ticketTypeId: uuid,
  answers: z.array(z.union([z.string().max(2000), z.array(z.string().max(200)).max(10)])).max(8),
  team: z.object({ create: z.string().trim().max(60).default(""), code: z.string().trim().max(12).default("") }).nullable().default(null),
});

export async function registerForEvent(input: unknown) {
  return proofAction<typeof registerSchema, { status: string; waitlist_position: number | null; registration_id: string }>({
    name: "events.register",
    schema: registerSchema,
    input,
    run: async (v) => {
      const r = await (await community()).registerEvent({
        eventId: v.eventId,
        ticketTypeId: v.ticketTypeId,
        answersJson: JSON.stringify(v.answers.map((a) => (Array.isArray(a) ? JSON.stringify(a) : a))),
        teamCreate: v.team?.create ?? "",
        teamCode: (v.team?.code ?? "").toUpperCase(),
      });
      return { status: r.status, waitlist_position: r.waitlistPosition || null, registration_id: r.registrationId };
    },
  });
}

export async function cancelRegistration(input: unknown) {
  return proofAction({
    name: "events.cancel_registration",
    schema: eventId,
    input,
    run: async (v) => {
      await (await community()).cancelRegistration({ eventId: v.eventId });
      return null;
    },
  });
}

export async function decideRegistration(input: unknown) {
  return proofAction({
    name: "events.decide_registration",
    // A student by user id; a guest, who has none, by their registration (December 2026 rework, part 3.2).
    schema: z.union([z.object({ eventId: uuid, userId: uuid, accept: z.boolean() }), z.object({ eventId: uuid, registrationId: uuid, accept: z.boolean() })]),
    input,
    run: async (v) => {
      await (await community()).decideRegistration({
        eventId: v.eventId,
        userId: "userId" in v ? v.userId : "",
        registrationId: "registrationId" in v ? v.registrationId : "",
        accept: v.accept,
      });
      return null;
    },
  });
}

export async function addEventStaff(input: unknown) {
  return proofAction({
    name: "events.add_staff",
    schema: z.object({ eventId: uuid, username: z.string().trim().transform((v) => v.replace(/^@/, "")).pipe(z.string().min(3, "Enter their username.").max(30)) }),
    input,
    run: async (v) => {
      await (await community()).addEventStaff({ eventId: v.eventId, username: v.username });
      return null;
    },
  });
}

export async function removeEventStaff(input: unknown) {
  return proofAction({
    name: "events.remove_staff",
    schema: z.object({ eventId: uuid, userId: uuid }),
    input,
    run: async (v) => {
      await (await community()).removeEventStaff({ eventId: v.eventId, userId: v.userId });
      return null;
    },
  });
}

const messageRegistrantsSchema = z.object({ eventId: uuid, body: z.string().trim().min(5, "Write the message.").max(1000, "Keep it under 1,000 characters.") });

export async function messageRegistrants(input: unknown) {
  return proofAction<typeof messageRegistrantsSchema, { sent: number }>({
    name: "events.message",
    schema: messageRegistrantsSchema,
    input,
    run: async (v) => {
      const res = await (await community()).messageRegistrants({ eventId: v.eventId, body: v.body });
      return { sent: res.sent };
    },
  });
}

export async function submitEventFeedback(input: unknown) {
  return proofAction({
    name: "events.feedback",
    schema: z.object({ eventId: uuid, rating: z.number().int().min(1, "Pick a rating.").max(5), comment: z.string().trim().max(1000).default("") }),
    input,
    run: async (v) => {
      await (await community()).submitEventFeedback({ eventId: v.eventId, rating: v.rating, comment: v.comment });
      return null;
    },
  });
}

// ---------------------------------------------------------------------------
// Check-in (event staff)
// ---------------------------------------------------------------------------
type CheckinResult = { result: "green" | "amber" | "red"; name?: string; message?: string; first_at?: string; at?: string; claim?: boolean };
const parse = <T,>(text: string) => JSON.parse(text || "null") as T;

export async function checkInScan(input: unknown) {
  return proofAction<z.ZodObject<{ eventId: typeof uuid; sessionId: z.ZodNullable<typeof uuid>; payload: z.ZodString }>, CheckinResult>({
    name: "events.check_in_scan",
    schema: z.object({ eventId: uuid, sessionId: uuid.nullable(), payload: z.string().trim().max(200) }),
    input,
    run: async (v) => parse<CheckinResult>((await (await community()).checkInScan({ eventId: v.eventId, sessionId: v.sessionId ?? "", payload: v.payload })).json),
  });
}

export async function checkInSearch(input: unknown) {
  return proofAction<
    z.ZodObject<{ eventId: typeof uuid; query: z.ZodString }>,
    { user_id: string | null; guest?: boolean; email?: string; name: string; username: string | null; status: string; checked_in: boolean }[]
  >({
    name: "events.check_in_search",
    schema: z.object({ eventId: uuid, query: z.string().trim().max(80) }),
    input,
    run: async (v) => parse((await (await community()).checkInSearch({ eventId: v.eventId, query: v.query })).json) ?? [],
  });
}

export async function checkInPerson(input: unknown) {
  return proofAction<z.ZodObject<{ eventId: typeof uuid; sessionId: z.ZodNullable<typeof uuid>; userId: typeof uuid }>, CheckinResult>({
    name: "events.check_in_person",
    schema: z.object({ eventId: uuid, sessionId: uuid.nullable(), userId: uuid }),
    input,
    run: async (v) => parse<CheckinResult>((await (await community()).checkInPerson({ eventId: v.eventId, sessionId: v.sessionId ?? "", userId: v.userId })).json),
  });
}

/** Add by university email: an account is checked in; anyone else is recorded for a claim later (phase 16). */
export async function checkInEmail(input: unknown) {
  return proofAction<z.ZodObject<{ eventId: typeof uuid; sessionId: z.ZodNullable<typeof uuid>; email: z.ZodEmail }>, CheckinResult>({
    name: "events.check_in_email",
    schema: z.object({ eventId: uuid, sessionId: uuid.nullable(), email: z.email("Enter a university email address.").max(254) }),
    input,
    run: async (v) => parse<CheckinResult>((await (await community()).checkInEmail({ eventId: v.eventId, sessionId: v.sessionId ?? "", email: v.email })).json),
  });
}

export async function eventHeadcount(input: unknown) {
  return proofAction<z.ZodObject<{ eventId: typeof uuid; sessionId: z.ZodNullable<typeof uuid> }>, { session_id: string; checked_in: number; expected: number }>({
    name: "events.headcount",
    schema: z.object({ eventId: uuid, sessionId: uuid.nullable() }),
    input,
    run: async (v) => parse((await (await community()).eventHeadcount({ eventId: v.eventId, sessionId: v.sessionId ?? "" })).json),
  });
}

export async function selfCheckIn(input: unknown) {
  return proofAction<z.ZodObject<{ eventId: typeof uuid; token: z.ZodString }>, CheckinResult>({
    name: "events.self_check_in",
    schema: z.object({ eventId: uuid, token: z.string().trim().max(200) }),
    input,
    run: async (v) => parse<CheckinResult>((await (await community()).selfCheckIn({ eventId: v.eventId, token: v.token })).json),
  });
}

export async function societyEventCode(input: unknown) {
  return proofAction<typeof eventId, { token: string; changes_at: string }>({
    name: "events.code",
    schema: eventId,
    input,
    run: async (v) => {
      const r = await (await community()).societyEventCode({ eventId: v.eventId });
      return { token: r.token, changes_at: r.changesAt };
    },
  });
}

// ---------------------------------------------------------------------------
// Close-out (officers, within 72 hours of the end)
// ---------------------------------------------------------------------------
export async function fixAttendance(input: unknown) {
  return proofAction({
    name: "events.fix_attendance",
    schema: z.object({ eventId: uuid, sessionId: uuid, userId: uuid, present: z.boolean(), reason: z.string().trim().min(5, "Give a reason.").max(300) }),
    input,
    run: async (v) => {
      await (await community()).fixAttendance({ eventId: v.eventId, sessionId: v.sessionId, userId: v.userId, present: v.present, reason: v.reason });
      return null;
    },
  });
}

export async function setEventResult(input: unknown) {
  return proofAction({
    name: "events.result",
    schema: z
      .object({
        eventId: uuid,
        userId: uuid.nullable().default(null),
        teamId: uuid.nullable().default(null),
        place: z.number().int().min(0).max(10),
        label: z.string().trim().max(60).default(""),
      })
      .refine((v) => (v.userId === null) !== (v.teamId === null), { message: "Pick a person or a team." }),
    input,
    run: async (v) => {
      await (await community()).setEventResult({ eventId: v.eventId, userId: v.userId ?? "", teamId: v.teamId ?? "", place: v.place, label: v.label });
      return null;
    },
  });
}

export async function logVolunteerHours(input: unknown) {
  return proofAction({
    name: "events.volunteer_hours",
    schema: z.object({ eventId: uuid, userId: uuid, hours: z.number().min(0).max(100) }),
    input,
    run: async (v) => {
      await (await community()).logVolunteerHours({ eventId: v.eventId, userId: v.userId, hours: v.hours });
      return null;
    },
  });
}

/** Stores the issue preview (phase 16 issues Record entries from it). */
export async function issueEventEntries(input: unknown) {
  return proofAction({
    name: "events.issue",
    schema: eventId,
    input,
    run: async (v) => {
      await (await community()).issueEventEntries({ eventId: v.eventId });
      return null;
    },
  });
}
