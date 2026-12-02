"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { proofAction } from "@/lib/actions/proof-run";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import { prepareProof, PROOF_MESSAGES, ProofRejected } from "@/lib/images/proof-file";
import { ImageRejected, reencodeToFit } from "@/lib/images/reencode";
import { serviceAction } from "@/lib/services/action";
import { community } from "@/lib/services/community";
import { uploadFile } from "@/lib/services/media";
import { SOCIETY_CATEGORIES } from "@/lib/societies/constants";

/**
 * Societies (PRD 5.31). Each action: Zod input, the user from the token, one community method that re-checks
 * the caller (officer, president, requester), every limit and ownership, a typed result and a JSON log line
 * with the request id. Files are checked here (sharp re-encode or `%PDF-`) and stored through media; the path
 * goes to community, which checks it with media.
 */

const uuid = z.uuid();
const categories = SOCIETY_CATEGORIES.map((c) => c.value) as [string, ...string[]];
const https = z
  .string()
  .trim()
  .max(500)
  .refine((v) => v === "" || /^https:\/\/[^\s]+$/.test(v), "Use a full https:// link.");
const about = z.string().trim().min(20, "Write at least 20 characters about the society.").max(1000, "Keep it under 1,000 characters.");
const name = z.string().trim().min(3, "Give the society's full name.").max(80, "Keep the name under 80 characters.");

export async function checkSocietyName(input: unknown) {
  return proofAction<z.ZodString, { available: boolean; name: string | null; university: string | null }>({
    name: "societies.name_check",
    schema: z.string().trim().min(3).max(80),
    input,
    run: async (v) => JSON.parse((await (await community()).societyNameCheck({ name: v })).json),
  });
}

async function storeProof(file: File): Promise<{ path: string } | { error: string }> {
  let proof;
  try {
    proof = await prepareProof(file);
  } catch (err) {
    return { error: err instanceof ProofRejected ? PROOF_MESSAGES[err.reason] : PROOF_MESSAGES.unreadable };
  }
  try {
    return { path: await uploadFile("society-documents", proof.data, proof.contentType as "image/webp" | "application/pdf") };
  } catch {
    return { error: "Couldn't upload the proof. Try again." };
  }
}

async function storeImage(societyId: string, file: File, maxSide: number): Promise<{ path: string } | { error: string }> {
  let image: Buffer;
  try {
    image = (await reencodeToFit(Buffer.from(await file.arrayBuffer()), maxSide)).data;
  } catch (err) {
    return { error: err instanceof ImageRejected && err.reason === "too_large" ? "That image is too big (max 6,000 × 6,000 pixels)." : "Use a JPEG, PNG or WebP image." };
  }
  try {
    return { path: await uploadFile("society-media", image, "image/webp", societyId) };
  } catch {
    return { error: "Couldn't upload the image. Try again." };
  }
}

const fileOf = (form: FormData, key: string) => {
  const f = form.get(key);
  return f instanceof File && f.size > 0 ? f : null;
};

const requestSchema = z
  .object({
    name,
    category: z.enum(categories, "Pick a category."),
    about,
    officeBearer: z.literal(true, "Confirm that you are an office bearer of this society."),
    proofUrl: https,
  })
  .strict();

/** The request stepper's final step: details, proof (file or official link), optional logo. */
export async function requestSociety(form: FormData): Promise<ActionResult<{ id: string; slug: string | null; imageNote: string | null }>> {
  const ctx = await actionContext("societies.request");
  let raw: unknown = null;
  try {
    raw = JSON.parse(String(form.get("data") ?? ""));
  } catch {
    /* refused below */
  }
  const parsed = requestSchema.safeParse(raw);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const proofFile = fileOf(form, "proof");
  if (!proofFile && !parsed.data.proofUrl) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Add a proof document or an official link.", { fields: { proof: "Add a proof document or an official link." } });
  }
  let proofPath = "";
  if (proofFile) {
    const stored = await storeProof(proofFile);
    if ("error" in stored) {
      ctx.done("refused", { error_code: "invalid_file" });
      return fail("invalid_file", stored.error, { fields: { proof: stored.error } });
    }
    proofPath = stored.path;
  }
  return serviceAction(ctx, async () => {
    const c = await community();
    const society = await c.requestSociety({
      name: parsed.data.name,
      category: parsed.data.category,
      about: parsed.data.about,
      officeBearer: true,
      proofPath,
      proofUrl: parsed.data.proofUrl || "",
    });
    const id = society.societyId;
    // The logo is optional and goes in once the society exists (its folder is the society id).
    let imageNote: string | null = null;
    const logo = fileOf(form, "logo");
    if (logo) {
      const stored = await storeImage(id, logo, 512);
      if ("error" in stored) imageNote = `Your request is in, but the logo didn't upload: ${stored.error}`;
      else {
        try {
          await c.setSocietyImages({ societyId: id, logoPath: stored.path, coverPath: "" });
        } catch {
          imageNote = "Your request is in, but the logo didn't save. Add it from the society page.";
        }
      }
    }
    const mine = JSON.parse((await c.mySocietyRequests({})).json || "[]") as { society_id: string; slug: string }[];
    return { id, slug: mine.find((r) => r.society_id === id)?.slug ?? null, imageNote };
  });
}

/** After "More information needed": new proof and/or details, back into the queue. */
export async function resubmitSociety(form: FormData): Promise<ActionResult> {
  const ctx = await actionContext("societies.resubmit");
  let raw: unknown = null;
  try {
    raw = JSON.parse(String(form.get("data") ?? ""));
  } catch {
    /* refused below */
  }
  const parsed = z
    .object({ societyId: uuid, about: z.union([about, z.literal("")]), proofUrl: https })
    .strict()
    .safeParse(raw);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const proofFile = fileOf(form, "proof");
  let proofPath = "";
  if (proofFile) {
    const stored = await storeProof(proofFile);
    if ("error" in stored) {
      ctx.done("refused", { error_code: "invalid_file" });
      return fail("invalid_file", stored.error, { fields: { proof: stored.error } });
    }
    proofPath = stored.path;
  }
  return serviceAction(
    ctx,
    async () => {
      await (await community()).resubmitSociety({ societyId: parsed.data.societyId, about: parsed.data.about, category: "", proofPath, proofUrl: parsed.data.proofUrl || "" });
      return null;
    },
    { revalidate: ["/societies"] },
  );
}

/** Logo (512 px) and cover (1600 px), re-encoded with sharp and stored through media. */
export async function setSocietyImages(form: FormData): Promise<ActionResult> {
  const ctx = await actionContext("societies.images");
  const societyId = uuid.safeParse(form.get("societyId"));
  const logo = fileOf(form, "logo");
  const cover = fileOf(form, "cover");
  if (!societyId.success || (!logo && !cover)) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose a logo or a cover image.");
  }
  if ((logo && logo.size > 5 * 1024 * 1024) || (cover && cover.size > 5 * 1024 * 1024)) {
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", "Images can be up to 5 MB.");
  }
  const paths = { logo: "", cover: "" };
  for (const [key, file, side] of [["logo", logo, 512], ["cover", cover, 1600]] as const) {
    if (!file) continue;
    const stored = await storeImage(societyId.data, file, side);
    if ("error" in stored) {
      ctx.done("refused", { error_code: "invalid_file" });
      return fail("invalid_file", stored.error);
    }
    paths[key] = stored.path;
  }
  return serviceAction(ctx, async () => {
    await (await community()).setSocietyImages({ societyId: societyId.data, logoPath: paths.logo, coverPath: paths.cover });
    return null;
  });
}

export async function updateSociety(input: unknown) {
  return proofAction({
    name: "societies.update",
    schema: z.object({ societyId: uuid, about, category: z.enum(categories) }),
    input,
    run: async (v) => {
      await (await community()).updateSociety({ societyId: v.societyId, about: v.about, category: v.category });
      return null;
    },
  });
}

export async function setMembershipMode(input: unknown) {
  return proofAction({
    name: "societies.membership_mode",
    schema: z.object({ societyId: uuid, mode: z.enum(["open", "request", "inductions"]) }),
    input,
    run: async (v) => {
      await (await community()).setMembershipMode({ societyId: v.societyId, mode: v.mode });
      return null;
    },
  });
}

export async function followSociety(input: unknown) {
  return proofAction({
    name: "societies.follow",
    schema: z.object({ societyId: uuid, on: z.boolean() }),
    input,
    run: async (v) => {
      await (await community()).followSociety({ societyId: v.societyId, on: v.on });
      return null;
    },
  });
}

export async function joinSociety(input: unknown) {
  return proofAction<z.ZodObject<{ societyId: typeof uuid }>, string>({
    name: "societies.join",
    schema: z.object({ societyId: uuid }),
    input,
    run: async (v) => (await (await community()).joinSociety({ societyId: v.societyId })).result,
  });
}

export async function leaveSociety(input: unknown) {
  return proofAction({
    name: "societies.leave",
    schema: z.object({ societyId: uuid }),
    input,
    run: async (v) => {
      await (await community()).leaveSociety({ societyId: v.societyId });
      return null;
    },
  });
}

export async function decideJoinRequest(input: unknown) {
  return proofAction({
    name: "societies.decide_join",
    schema: z.object({ societyId: uuid, userId: uuid, accept: z.boolean() }),
    input,
    run: async (v) => {
      await (await community()).decideJoinRequest({ societyId: v.societyId, userId: v.userId, accept: v.accept });
      return null;
    },
  });
}

const username = z
  .string()
  .trim()
  .transform((v) => v.replace(/^@/, ""))
  .pipe(z.string().min(3, "Enter their username.").max(30));
const isoDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Pick a date.");

export async function inviteOfficer(input: unknown) {
  return proofAction({
    name: "societies.invite_officer",
    schema: z
      .object({ societyId: uuid, username, title: z.string().trim().min(2, "Give the role a title.").max(60), termStart: isoDate, termEnd: isoDate })
      .refine((v) => v.termEnd > v.termStart, { message: "The term ends after it starts.", path: ["termEnd"] }),
    input,
    run: async (v) => {
      await (await community()).inviteOfficer({ societyId: v.societyId, username: v.username, title: v.title, termStart: v.termStart, termEnd: v.termEnd });
      return null;
    },
  });
}

export async function offerHandover(input: unknown) {
  return proofAction({
    name: "societies.handover",
    schema: z.object({ societyId: uuid, username }),
    input,
    run: async (v) => {
      await (await community()).offerHandover({ societyId: v.societyId, username: v.username });
      return null;
    },
  });
}

export async function answerSocietyInvite(input: unknown) {
  return proofAction({
    name: "societies.answer_invite",
    schema: z.object({ inviteId: uuid, accept: z.boolean() }),
    input,
    run: async (v) => {
      await (await community()).answerSocietyInvite({ inviteId: v.inviteId, accept: v.accept });
      return null;
    },
  });
}

export async function removeOfficer(input: unknown) {
  return proofAction({
    name: "societies.remove_officer",
    schema: z.object({ societyId: uuid, userId: uuid }),
    input,
    run: async (v) => {
      await (await community()).removeOfficer({ societyId: v.societyId, userId: v.userId });
      return null;
    },
  });
}

/** Term-end confirmation (stored now; The Record issues from it in phase 16). */
export async function confirmTerm(input: unknown) {
  return proofAction({
    name: "societies.confirm_term",
    schema: z.object({ termId: uuid }),
    input,
    run: async (v) => {
      await (await community()).confirmTerm({ termId: v.termId });
      return null;
    },
  });
}

const roundSchema = z.object({
  societyId: uuid,
  id: uuid.optional(),
  title: z.string().trim().min(3, "Give the round a title.").max(80),
  description: z.string().trim().max(1000).optional().default(""),
  deadline: z.iso.datetime({ offset: true, message: "Pick a deadline." }),
  roles: z
    .array(z.object({ title: z.string().trim().min(2, "Name every role.").max(60), seats: z.number().int().min(1).max(50) }))
    .min(1, "Add at least one role.")
    .max(10, "Up to 10 roles."),
  questions: z.array(z.string().trim().min(5, "Write each question out.").max(300)).max(3, "Up to 3 questions."),
});

export async function saveInductionRound(input: unknown) {
  return proofAction<typeof roundSchema, string>({
    name: "societies.save_round",
    schema: roundSchema,
    input,
    run: async (v) =>
      (
        await (await community()).saveInductionRound({
          societyId: v.societyId,
          roundId: v.id ?? "",
          title: v.title,
          description: v.description,
          deadline: v.deadline,
          roles: v.roles.map((r) => ({ title: r.title, seats: r.seats, skillIds: [] })),
          questions: v.questions,
        })
      ).roundId,
  });
}

export async function publishInductionRound(input: unknown) {
  return proofAction({
    name: "societies.publish_round",
    schema: z.object({ roundId: uuid }),
    input,
    run: async (v) => {
      await (await community()).publishInductionRound({ roundId: v.roundId });
      return null;
    },
  });
}

export async function applyInduction(input: unknown) {
  return proofAction({
    name: "societies.apply_induction",
    schema: z.object({ roundId: uuid, roleId: uuid, answers: z.array(z.string().trim().min(1, "Answer every question.").max(1000, "Keep answers under 1,000 characters.")) }),
    input,
    run: async (v) => {
      await (await community()).applyInduction({ roundId: v.roundId, roleId: v.roleId, answers: v.answers });
      return null;
    },
  });
}

export async function decideInductionApplication(input: unknown) {
  return proofAction({
    name: "societies.decide_application",
    schema: z.object({ applicationId: uuid, action: z.enum(["shortlist", "accept", "decline"]), note: z.string().trim().max(500).optional().default("") }),
    input,
    run: async (v) => {
      await (await community()).decideInductionApplication({ applicationId: v.applicationId, action: v.action, note: v.note });
      return null;
    },
  });
}
