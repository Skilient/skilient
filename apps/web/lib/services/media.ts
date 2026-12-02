import "server-only";

import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { svc } from "./server";

/** The media service bound to this request. */
export const media = () => svc(MediaService);

/**
 * Stores a file web has already checked and re-encoded (sharp, as today): media signs an upload link into the
 * uploader's folder (or a group folder), web PUTs the bytes to Blob Storage, and the owning service attaches the
 * path (people's SetProfileImage, content's posts, ...), checking it with media. Returns the stored path.
 */
export async function uploadFile(bucket: string, bytes: Uint8Array, mime: "image/webp" | "application/pdf", folder = ""): Promise<string> {
  const link = await (await media()).createUpload({ bucket, mime, bytes: BigInt(bytes.byteLength), folder });
  const res = await fetch(link.url, { method: "PUT", body: Buffer.from(bytes), headers: { ...link.headers, "content-type": mime } });
  if (!res.ok) throw new Error(`upload_failed_${res.status}`);
  return link.path;
}
