import "server-only";

import { CONTENT_IMAGE, ImageRejected, reencodeToFit } from "@/lib/images/reencode";
import { uploadFile } from "@/lib/services/media";

export interface StoredImage {
  path: string;
  width: number;
  height: number;
}

export type StoreResult =
  | { ok: true; images: StoredImage[] }
  | { ok: false; code: "too_many" | "too_large" | "not_an_image" | "upload_failed"; message: string };

/**
 * Re-encodes up to `max` uploaded images (EXIF and GPS always stripped, decisions.md 2026-09-28) and stores
 * them through media (W13): media signs an upload link into the uploader's folder (`post-media`) or the given
 * group folder (a thread's id in `chat-media`), web puts the bytes to Blob Storage, and the owning service
 * checks and attaches each path. A file left unattached is media's to sweep; web removes nothing.
 */
export async function storeImages(files: File[], options: { bucket?: "post-media" | "chat-media"; folder?: string; max?: number } = {}): Promise<StoreResult> {
  const { bucket = "post-media", folder = "", max = 4 } = options;
  if (files.length > max) return { ok: false, code: "too_many", message: `Add up to ${max} images.` };
  const stored: StoredImage[] = [];
  for (const file of files) {
    if (file.size === 0 || file.size > CONTENT_IMAGE.maxBytes) return { ok: false, code: "too_large", message: "Each image must be under 5 MB." };
    let out: Awaited<ReturnType<typeof reencodeToFit>>;
    try {
      out = await reencodeToFit(Buffer.from(await file.arrayBuffer()));
    } catch (err) {
      const reason = err instanceof ImageRejected ? err.reason : "not_an_image";
      return reason === "too_large"
        ? { ok: false, code: "too_large", message: "That image is too big (max 6,000 × 6,000 pixels)." }
        : { ok: false, code: "not_an_image", message: "One of those files isn't an image we can read. Use JPEG, PNG or WebP." };
    }
    try {
      const path = await uploadFile(bucket, out.data, "image/webp", folder);
      stored.push({ path, width: out.width, height: out.height });
    } catch {
      return { ok: false, code: "upload_failed", message: "Couldn't upload your images. Try again." };
    }
  }
  return { ok: true, images: stored };
}
