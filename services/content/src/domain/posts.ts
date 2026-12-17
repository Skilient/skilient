/**
 * Pure validation rules for posts (image-only support, body length, allowed image types).
 */
export const MAX_POST_BODY = 2000;
export const IMAGE_POST_TYPES = ["general", "invite", "event"] as const;

export type PostBodyError = "images_wrong_type" | "post_length" | "post_empty";

/**
 * Validates a trimmed post body against its type and uploaded image count.
 * Image-only posts (`body === ""`) are permitted when `mediaCount >= 1` on types that support images.
 */
export function validatePostBody(trimmedBody: string, mediaCount: number, type: string): PostBodyError | null {
  if (mediaCount > 0 && !(IMAGE_POST_TYPES as readonly string[]).includes(type)) return "images_wrong_type";
  if (trimmedBody.length > MAX_POST_BODY) return "post_length";
  if (trimmedBody.length === 0 && mediaCount === 0) return "post_empty";
  return null;
}
