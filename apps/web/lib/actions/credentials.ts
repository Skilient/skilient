"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import { CREDENTIAL_BUCKET, CREDENTIAL_PDF_MAX_BYTES } from "@/lib/credentials/constants";
import { ImageRejected, reencodeToFit } from "@/lib/images/reencode";
import { serviceAction } from "@/lib/services/action";
import { uploadFile } from "@/lib/services/media";
import { work } from "@/lib/services/work";

/**
 * Credentials (PRD 5.19). Images are re-encoded by the server (EXIF and GPS stripped, decisions.md
 * 2026-09-28); PDFs (up to 5 MB, as-is, `%PDF-` checked) are stored as they are. Both go to the student's
 * private folder through media and are attached by work's SubmitCredential, which re-checks ownership, type,
 * size, dates and limits with media.
 */

const today = () => new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Karachi" }).format(new Date());
const isoDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Use a full date.");

const fields = z
  .object({
    title: z.string().trim().min(2, "Name the credential.").max(120, "Keep the title under 120 characters."),
    issuer: z.string().trim().min(2, "Who issued it?").max(120, "Keep the issuer under 120 characters."),
    issuedOn: isoDate.refine((d) => d <= today(), "The issue date can't be in the future."),
    expiresOn: isoDate.or(z.literal("")).optional(),
    verifyUrl: z
      .string()
      .trim()
      .max(500)
      .refine((v) => v === "" || /^https:\/\/[^\s]+$/.test(v), "Use a full https:// link.")
      .optional(),
  })
  .refine((v) => !v.expiresOn || v.expiresOn > v.issuedOn, { path: ["expiresOn"], message: "The expiry date must be after the issue date." });
export type CredentialFields = z.input<typeof fields>;

function textFields(formData: FormData) {
  return fields.safeParse({
    title: formData.get("title"),
    issuer: formData.get("issuer"),
    issuedOn: formData.get("issuedOn"),
    expiresOn: formData.get("expiresOn") ?? "",
    verifyUrl: formData.get("verifyUrl") ?? "",
  });
}

async function submit(
  ctx: Awaited<ReturnType<typeof actionContext>>,
  v: z.output<typeof fields>,
  bytes: Uint8Array,
  mime: "image/webp" | "application/pdf",
): Promise<ActionResult<{ id: string }>> {
  return serviceAction(
    ctx,
    async () => {
      // The path is always the signed-in student's own folder (media decides it).
      const path = await uploadFile(CREDENTIAL_BUCKET, bytes, mime);
      const r = await (await work()).submitCredential({
        path,
        title: v.title,
        issuer: v.issuer,
        issuedOn: v.issuedOn,
        expiresOn: v.expiresOn || "",
        verifyUrl: v.verifyUrl || "",
      });
      return { id: r.credentialId };
    },
    { revalidate: ["/me/credentials"] },
  );
}

/** An image certificate: re-encoded here, stored in the student's folder, then submitted. */
export async function submitCredentialImage(formData: FormData): Promise<ActionResult<{ id: string }>> {
  const ctx = await actionContext("credentials.submit_image");
  const parsed = textFields(formData);
  const file = formData.get("file");
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  if (!(file instanceof File) || file.size === 0 || file.size > CREDENTIAL_PDF_MAX_BYTES) {
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", "Choose an image under 5 MB.", { fields: { file: "Choose an image under 5 MB." } });
  }
  let image: Buffer;
  try {
    image = (await reencodeToFit(Buffer.from(await file.arrayBuffer()))).data;
  } catch (err) {
    const tooLarge = err instanceof ImageRejected && err.reason === "too_large";
    ctx.done("refused", { error_code: "not_an_image" });
    const message = tooLarge ? "That image is too big (max 6,000 × 6,000 pixels)." : "That file isn't an image we can read. Use JPEG, PNG or WebP.";
    return fail("invalid_file", message, { fields: { file: message } });
  }
  return submit(ctx, parsed.data, image, "image/webp");
}

/** A PDF: the bytes are checked here (`%PDF-`, up to 5 MB), stored as they are, then submitted. */
export async function submitCredentialPdf(formData: FormData): Promise<ActionResult<{ id: string }>> {
  const ctx = await actionContext("credentials.submit_pdf");
  const parsed = textFields(formData);
  const file = formData.get("file");
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const bytes = file instanceof File ? Buffer.from(await file.arrayBuffer()) : null;
  if (!bytes || bytes.byteLength === 0 || bytes.byteLength > CREDENTIAL_PDF_MAX_BYTES || bytes.subarray(0, 5).toString("latin1") !== "%PDF-") {
    ctx.done("refused", { error_code: "invalid_file" });
    return fail("invalid_file", "That file isn't a PDF we can accept (up to 5 MB).", { fields: { file: "Choose a PDF up to 5 MB." } });
  }
  return submit(ctx, parsed.data, bytes, "application/pdf");
}

export async function deleteCredential(id: string): Promise<ActionResult> {
  const ctx = await actionContext("credentials.delete");
  if (!z.uuid().safeParse(id).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That credential doesn't exist.");
  }
  const result = await serviceAction(
    ctx,
    async () => {
      await (await work()).deleteCredential({ credentialId: id });
      return null;
    },
    { revalidate: ["/me/credentials"] },
  );
  if (result.ok) revalidatePath("/profile/[username]", "layout");
  return result;
}
