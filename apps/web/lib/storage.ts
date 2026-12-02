export type ImageBucket = "avatars" | "covers" | "post-media" | "society-media";

/**
 * Public URL of a profile or post image (W13): Blob Storage's public containers behind Cloudflare at
 * NEXT_PUBLIC_MEDIA_URL, one container per bucket (media's `publicUrl`). The paths are unguessable uuids.
 */
export function publicImageUrl(bucket: ImageBucket | string, path: string | null | undefined): string | null {
  const base = (process.env.NEXT_PUBLIC_MEDIA_URL ?? "").replace(/\/$/, "");
  if (!path || !base) return null;
  return `${base}/${bucket}/${path.split("/").map(encodeURIComponent).join("/")}`;
}
