import "server-only";

import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { CONTENT_IMAGE, IMAGE_SPECS, ImageRejected, reencodeImage, reencodeToFit } from "@/lib/images/reencode";
import { verifyAccessToken } from "@/lib/services/session";
import { bind, toServiceError } from "@/lib/services/transport";
import { admit } from "./admit";
import { AppRefusal, readBody, type AppCall } from "./http";
import { GATE_WORDING, tooLarge, UPLOAD_WORDING } from "./wording";

/**
 * `POST /api/app/upload` (docs/mobile/gateway.md): one image, re-encoded as web's own uploads are (type from the
 * bytes, EXIF and GPS gone), then stored by media with the app's token. The app gives the path to the service that
 * attaches it, which checks it with media.
 */
const KINDS = {
  post: { bucket: "post-media", maxBytes: CONTENT_IMAGE.maxBytes },
  chat: { bucket: "chat-media", maxBytes: CONTENT_IMAGE.maxBytes },
  avatar: IMAGE_SPECS.avatar,
  cover: IMAGE_SPECS.cover,
} as const;
type Kind = keyof typeof KINDS;

const TYPES = new Set(["image/jpeg", "image/png", "image/webp"]);
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

const isKind = (value: string | null): value is Kind => value !== null && Object.hasOwn(KINDS, value);
const isProfile = (kind: Kind): kind is "avatar" | "cover" => kind === "avatar" || kind === "cover";

async function reencode(kind: Kind, bytes: Buffer): Promise<{ data: Buffer; width: number; height: number }> {
  try {
    if (!isProfile(kind)) return await reencodeToFit(bytes);
    return { data: await reencodeImage(bytes, kind), width: IMAGE_SPECS[kind].width, height: IMAGE_SPECS[kind].height };
  } catch (error) {
    if (error instanceof ImageRejected && error.reason === "too_large") throw new AppRefusal(400, "app", "too_large", UPLOAD_WORDING.too_many_pixels);
    throw new AppRefusal(400, "app", "not_an_image", UPLOAD_WORDING.not_an_image);
  }
}

export async function upload(call: AppCall): Promise<Response> {
  const claims = await verifyAccessToken(call.token);
  if (claims) call.fields.user_id = claims.sub;
  const query = new URL(call.request.url).searchParams;
  const kind = query.get("kind");
  // A profile photo is part of onboarding, so it doesn't wait for the end of it.
  const refused = admit("app", "upload", claims);
  if (refused && !(refused.reason === "gate" && refused.stage.startsWith("onboarding:") && isKind(kind) && isProfile(kind))) {
    const status = { token_invalid: 401, use_website: 403, gate: 412 }[refused.reason];
    throw new AppRefusal(status, "app", refused.reason, GATE_WORDING[refused.reason], { values: refused.reason === "gate" ? [refused.stage] : [] });
  }

  if (!isKind(kind)) throw new AppRefusal(400, "app", "invalid_input", UPLOAD_WORDING.upload_failed, { values: ["kind"] });
  const thread = query.get("thread") ?? "";
  if (kind === "chat" && !UUID.test(thread)) throw new AppRefusal(400, "app", "invalid_input", UPLOAD_WORDING.upload_failed, { values: ["thread"] });
  call.fields.kind = kind;

  const { bucket, maxBytes } = KINDS[kind];
  const type = (call.request.headers.get("content-type") ?? "").split(";")[0]!.trim().toLowerCase();
  if (!TYPES.has(type)) throw new AppRefusal(400, "app", "not_an_image", UPLOAD_WORDING.not_an_image);
  const bytes = await readBody(call.request, maxBytes);
  if (!bytes) throw new AppRefusal(400, "app", "too_large", tooLarge(maxBytes));
  const image = await reencode(kind, bytes);

  let path: string;
  try {
    const link = await bind(MediaService, { requestId: call.requestId, userToken: call.token }).createUpload({
      bucket,
      mime: "image/webp",
      bytes: BigInt(image.data.byteLength),
      folder: kind === "chat" ? thread : "",
    });
    const put = await fetch(link.url, { method: "PUT", body: new Uint8Array(image.data), headers: { ...link.headers, "content-type": "image/webp" } });
    if (!put.ok) throw new AppRefusal(503, "app", "upload_failed", UPLOAD_WORDING.upload_failed, { logAs: `storage_${put.status}` });
    path = link.path;
  } catch (error) {
    if (error instanceof AppRefusal) throw error;
    const e = toServiceError("media", error);
    // The token was revoked since it was issued: the app refreshes and sends the image again.
    if (e.reason === "user_token_invalid") throw new AppRefusal(401, e.service, e.reason, GATE_WORDING.token_invalid);
    throw new AppRefusal(503, "app", "upload_failed", UPLOAD_WORDING.upload_failed, { logAs: e.reason || `code_${e.code}` });
  }
  return Response.json({ path, width: image.width, height: image.height });
}
