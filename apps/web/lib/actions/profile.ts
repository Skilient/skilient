"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, ok, type ActionResult } from "@/lib/actions/result";
import { IMAGE_SPECS, ImageRejected, reencodeImage } from "@/lib/images/reencode";
import { USERNAME_HINT } from "@/lib/profile/options";
import { formList, formText, profileSchema, usernameSchema } from "@/lib/profile/schema";
import { uploadFile } from "@/lib/services/media";
import { people } from "@/lib/services/people";
import { reasonOf } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";
import { publicImageUrl } from "@/lib/storage";

function readProfileForm(formData: FormData) {
  return {
    fullName: formText(formData, "fullName"),
    username: formText(formData, "username"),
    bio: formText(formData, "bio"),
    department: formText(formData, "department"),
    programme: formText(formData, "programme"),
    graduationYear: formText(formData, "graduationYear"),
    campus: formText(formData, "campus"),
    visibility: formText(formData, "visibility"),
    recruiterVisible: formData.get("recruiterVisible") === "on",
    lookingFor: formList(formData, "lookingFor"),
  };
}

/** Settings → Profile (PRD 5.4). People's UpdateProfile writes the caller's own row only. */
export async function updateProfile(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("profile.update");
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to save your profile.");
  }
  const parsed = profileSchema.safeParse(readProfileForm(formData));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input", user_id: userId });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const p = parsed.data;
  try {
    await (await people()).updateProfile({
      fullName: p.fullName,
      username: p.username,
      bio: p.bio ?? "",
      department: p.department ?? "",
      programme: p.programme ?? "",
      graduationYear: p.graduationYear ?? undefined,
      campus: p.campus ?? "",
      visibility: p.visibility,
      recruiterVisible: p.recruiterVisible,
      lookingFor: p.lookingFor,
      lookingForSet: true,
    });
  } catch (error) {
    const reason = reasonOf(error, "people");
    ctx.done(reason ? "refused" : "error", { error_code: reason ?? "save_failed", user_id: userId });
    if (reason === "username_taken") return fail("username_taken", "That username is taken.", { fields: { username: "That username is taken. Try another." } });
    if (reason === "department_not_listed") return fail("invalid_input", "Choose one of your university's departments.", { fields: { department: "Choose one of your university's departments." } });
    return fail("unavailable", "Couldn't save your profile. Try again.", { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: userId });
  return ok(null);
}

/** Candidate username variants when a requested handle is already taken (UX-115). */
function usernameVariants(base: string): string[] {
  const shortYear = String(new Date().getFullYear()).slice(-2);
  const suffixes = ["_1", "_2", shortYear, "_pk", "_dev", "_01"];
  const seen = new Set<string>([base]);
  const out: string[] = [];
  for (const suffix of suffixes) {
    const trimmed = base.slice(0, Math.max(3, 30 - suffix.length)).replace(/_+$/, "") || base.slice(0, 3);
    const candidate = `${trimmed}${suffix}`.slice(0, 30);
    if (!seen.has(candidate) && usernameSchema.safeParse(candidate).success) {
      seen.add(candidate);
      out.push(candidate);
    }
  }
  return out;
}

/** Live username check (onboarding step 2, Settings). Suggests 2 available variants when taken (UX-115). */
export async function checkUsername(value: string): Promise<ActionResult<{ available: boolean; suggestions?: string[] }>> {
  const parsed = usernameSchema.safeParse(value);
  if (!parsed.success) return fail("invalid_input", parsed.error.issues[0]?.message ?? USERNAME_HINT);
  try {
    const client = await people();
    const r = await client.usernameAvailable({ username: parsed.data });
    if (r.available) return ok({ available: true });
    const suggestions: string[] = [];
    for (const candidate of usernameVariants(parsed.data)) {
      if (suggestions.length >= 2) break;
      const check = await client.usernameAvailable({ username: candidate }).catch(() => null);
      if (check?.available) suggestions.push(candidate);
    }
    return ok({ available: false, suggestions });
  } catch (error) {
    return reasonOf(error, "people") === "username_rate_limited" ? fail("rate_limited", "Too many checks. Wait a minute.") : fail("unavailable", "Couldn't check right now.");
  }
}

const imageKindSchema = z.enum(["avatar", "cover"]);

/**
 * Upload a cropped avatar or cover (PRD 5.4): re-encoded here to WebP with no metadata (PRD 10), stored by media
 * in the user's own folder, then attached by people, which lets media delete the previous file.
 */
export async function setProfileImage(formData: FormData): Promise<ActionResult<{ url: string | null }>> {
  const ctx = await actionContext("profile.set_image");
  const kind = imageKindSchema.safeParse(formData.get("kind"));
  const file = formData.get("file");
  if (!kind.success || !(file instanceof File)) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose an image to upload.");
  }
  const spec = IMAGE_SPECS[kind.data];
  if (file.size === 0 || file.size > spec.maxBytes) {
    ctx.done("refused", { error_code: "too_large" });
    return fail("too_large", `Images must be under ${spec.maxBytes / 1024 / 1024} MB.`);
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to change your photo.");
  }
  let webp: Buffer;
  try {
    webp = await reencodeImage(Buffer.from(await file.arrayBuffer()), kind.data);
  } catch (err) {
    const reason = err instanceof ImageRejected ? err.reason : "not_an_image";
    ctx.done("refused", { error_code: reason, user_id: userId });
    return fail(reason, reason === "too_large" ? "That image is too big (max 6,000 × 6,000 pixels)." : "That file isn't an image we can read. Try a JPEG or PNG.");
  }
  let path: string;
  try {
    path = await uploadFile(spec.bucket, webp, "image/webp");
    await (await people()).setProfileImage({ kind: kind.data, path });
  } catch (error) {
    const reason = reasonOf(error);
    ctx.done(reason ? "refused" : "error", { error_code: reason ?? "upload_failed", user_id: userId });
    if (reason === "too_many" || reason === "rate_limited") return fail("rate_limited", "Too many uploads. Try again in an hour.");
    return fail("unavailable", "Couldn't upload your photo. Try again.", { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: userId, kind: kind.data });
  return ok({ url: publicImageUrl(spec.bucket, path) });
}

export async function removeProfileImage(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("profile.remove_image");
  const kind = imageKindSchema.safeParse(formData.get("kind"));
  if (!kind.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Refresh the page and try again.");
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to change your photo.");
  }
  try {
    // An empty path removes the image; people releases the old file to media's cleanup.
    await (await people()).setProfileImage({ kind: kind.data, path: "" });
  } catch {
    ctx.done("error", { error_code: "remove_failed", user_id: userId });
    return fail("unavailable", "Couldn't remove your photo. Try again.", { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: userId, kind: kind.data });
  return ok(null);
}
