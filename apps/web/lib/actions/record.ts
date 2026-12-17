"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { proofAction } from "@/lib/actions/proof-run";
import { fail, type ActionResult } from "@/lib/actions/result";
import { getCurrentUser } from "@/lib/auth/current-user";
import { siteUrl } from "@/lib/cv/site";
import { REVOKE_CATEGORIES } from "@/lib/record/constants";
import { serviceAction } from "@/lib/services/action";
import { credentials } from "@/lib/services/credentials";

/**
 * The Record (PRD 5.30). Every action: Zod input, the user from the token, one credentials method that
 * re-checks the caller (owner, officer of the issuing society, staff), a typed result and a JSON log line with
 * the request id. Entries are never written here: credentials issues and seals them.
 */

const uuid = z.uuid();
const RECORD = ["/me/record"];

export async function setRecordDisplay(input: unknown) {
  return proofAction({
    name: "record.display",
    schema: z.object({ entryId: uuid, pinned: z.boolean(), hidden: z.boolean() }),
    input,
    run: async (v) => {
      await (await credentials()).setRecordDisplay({ entryId: v.entryId, pinned: v.pinned, hidden: v.hidden });
      return null;
    },
    revalidate: RECORD,
  });
}

export async function reportRecordMistake(input: unknown) {
  return proofAction({
    name: "record.report_mistake",
    schema: z.object({
      entryId: uuid,
      note: z.string().trim().min(10, "Say what is wrong in at least 10 characters.").max(1000, "Keep it under 1,000 characters."),
    }),
    input,
    run: async (v) => {
      await (await credentials()).reportRecordMistake({ entryId: v.entryId, note: v.note });
      return null;
    },
    revalidate: RECORD,
  });
}

export async function claimRecordEntries(input: unknown = {}) {
  return proofAction<z.ZodObject<Record<string, never>>, number>({
    name: "record.claim",
    schema: z.object({}),
    input,
    run: async () => (await (await credentials()).claimRecordEntries({})).claimed,
    revalidate: ["/me/record", "/me"],
  });
}

export async function startClaimEmail(input: unknown) {
  return proofAction({
    name: "record.claim_email_start",
    schema: z.object({ email: z.string().trim().toLowerCase().max(254).pipe(z.email("Enter a valid email address.")) }),
    input,
    run: async (v) => ({ challengeId: (await (await credentials()).startClaimEmail({ email: v.email })).challengeId }),
  });
}

export async function confirmClaimEmail(input: unknown) {
  return proofAction({
    name: "record.claim_email_confirm",
    schema: z.object({
      challengeId: uuid,
      email: z.string().trim().toLowerCase().max(254).pipe(z.email("Enter a valid email address.")),
      code: z.string().trim().regex(/^\d{6}$/, "Enter the 6-digit code from your email."),
    }),
    input,
    run: async (v) => ({ claimed: (await (await credentials()).confirmClaimEmail({ challengeId: v.challengeId, email: v.email, code: v.code })).claimed }),
    revalidate: ["/me/record", "/me/tickets", "/me"],
  });
}

export async function saveCvActivities(input: unknown) {
  return proofAction({
    name: "record.cv_activities",
    schema: z.object({ entryIds: z.array(uuid).max(20, "Pick at most 8 entries.") }),
    input,
    run: async (v) => {
      await (await credentials()).saveCvActivities({ entryIds: v.entryIds });
      return null;
    },
    revalidate: ["/me/cv", ...RECORD],
  });
}

const linkSchema = z.object({
  label: z.string().trim().max(60, "Keep the label under 60 characters.").optional(),
  days: z.union([z.literal(7), z.literal(30), z.literal(90)], { message: "Choose how long the link lasts." }),
});

export async function createRecordShareLink(input: z.input<typeof linkSchema>): Promise<ActionResult<{ url: string }>> {
  const ctx = await actionContext("record.share_link_create");
  const parsed = linkSchema.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Choose how long the link lasts.");
  }
  // The token is made and kept by credentials (only its hash is stored), so the link is shown once.
  return serviceAction(
    ctx,
    async () => {
      const [r, me] = await Promise.all([(await credentials()).createRecordShareLink({ label: parsed.data.label ?? "", days: parsed.data.days }), getCurrentUser()]);
      return { url: `${siteUrl()}/record/${me?.username ?? "me"}?t=${r.token}` };
    },
    { revalidate: RECORD },
  );
}

export async function revokeRecordShareLink(input: unknown) {
  return proofAction({
    name: "record.share_link_revoke",
    schema: z.object({ id: uuid }),
    input,
    run: async (v) => {
      await (await credentials()).revokeRecordShareLink({ linkId: v.id });
      return null;
    },
    revalidate: RECORD,
  });
}

// Officers of the issuing society (and staff for revocation).

export async function confirmRecordEntry(input: unknown) {
  return proofAction({
    name: "record.confirm",
    schema: z.object({ entryId: uuid }),
    input,
    run: async (v) => {
      await (await credentials()).confirmRecordEntry({ entryId: v.entryId });
      return null;
    },
  });
}

export async function correctRecordEntry(input: unknown) {
  return proofAction({
    name: "record.correct",
    schema: z.object({
      entryId: uuid,
      title: z.string().trim().max(120, "Keep the title under 120 characters.").optional(),
      line: z.string().trim().max(140, "Keep the evidence line under 140 characters.").optional(),
      place: z.coerce.number().int().min(1).max(50).optional(),
      hours: z.coerce.number().positive().max(336).optional(),
      note: z.string().trim().max(500).optional(),
    }),
    input,
    run: async (v) => {
      await (await credentials()).correctRecordEntry({
        entryId: v.entryId,
        title: v.title ?? "",
        line: v.line ?? "",
        place: v.place,
        hours: v.hours,
        note: v.note ?? "",
      });
      return null;
    },
  });
}

export async function declineRecordMistake(input: unknown) {
  return proofAction({
    name: "record.decline_mistake",
    schema: z.object({ correctionId: uuid, note: z.string().trim().min(3, "Say why the entry stays as it is.").max(500) }),
    input,
    run: async (v) => {
      await (await credentials()).declineRecordMistake({ correctionId: v.correctionId, note: v.note });
      return null;
    },
  });
}

export async function revokeRecordEntry(input: unknown) {
  return proofAction({
    name: "record.revoke",
    schema: z.object({
      entryId: uuid,
      category: z.enum(REVOKE_CATEGORIES.map((c) => c.value) as [string, ...string[]], { message: "Choose why it is revoked." }),
      reason: z.string().trim().min(3, "Give the reason the student will see.").max(500, "Keep the reason under 500 characters."),
    }),
    input,
    run: async (v) => {
      await (await credentials()).revokeRecordEntry({ entryId: v.entryId, category: v.category, reason: v.reason });
      return null;
    },
  });
}
