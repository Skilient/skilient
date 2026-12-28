import { createPrivateKey, sign, type KeyObject } from "node:crypto";
import { z } from "zod";
import { encryptPayload } from "./webpush";

/**
 * App pushes through Firebase Cloud Messaging's HTTP v1 API (docs/mobile/plan.md §6): a data-only message holding the
 * payload encrypted to the phone's own keys, as Web Push does (RFC 8291), so Google carries it and can't read it.
 * Outbound calls go to fcm.googleapis.com, and to oauth2.googleapis.com for the service account's access token.
 */
const API = "https://fcm.googleapis.com";
const TOKEN_URL = "https://oauth2.googleapis.com/token";
const SCOPE = "https://www.googleapis.com/auth/firebase.messaging";

/** Key Vault `notify-fcm-service-account`: the key file Google gives for the service account, pasted whole. */
const Secret = z.object({
  type: z.literal("service_account"),
  project_id: z.string().regex(/^[a-z][a-z0-9-]{4,28}[a-z0-9]$/),
  client_email: z.email(),
  private_key: z.string().min(1),
  private_key_id: z.string().min(1).optional(),
});

export interface FcmConfig {
  projectId: string;
  clientEmail: string;
  keyId: string | undefined;
  key: KeyObject;
}

/** Null for anything that isn't a usable key file, such as a placeholder. */
export function parseFcmSecret(value: string | null): FcmConfig | null {
  if (!value) return null;
  try {
    const s = Secret.parse(JSON.parse(value));
    const key = createPrivateKey(s.private_key);
    if (key.asymmetricKeyType !== "rsa") return null;
    return { projectId: s.project_id, clientEmail: s.client_email, keyId: s.private_key_id, key };
  } catch {
    return null;
  }
}

export interface PushMessage {
  title: string;
  body: string;
  url: string;
  tag: string;
}

/**
 * FCM takes 4,096 bytes of data. Of those, 96 are kept for the field names and the version; base64url makes four of
 * every three, and encrypting adds 103 (an 86-byte header, a delimiter and a 16-byte tag).
 */
const MAX_JSON = ((4096 - 96) * 3) / 4 - 103;
const MAX_TITLE = 600;

const jsonBytes = (text: string) => Buffer.byteLength(JSON.stringify(text)) - 2;
const characters = new Intl.Segmenter(undefined, { granularity: "grapheme" });

/** Cut to `max` bytes of JSON with an ellipsis, between whole characters: a letter keeps its marks, an emoji its parts. */
function shorten(text: string, max: number): string {
  if (jsonBytes(text) <= max) return text;
  let left = max - jsonBytes("…");
  let out = "";
  for (const { segment } of characters.segment(text)) {
    left -= jsonBytes(segment);
    if (left < 0) break;
    out += segment;
  }
  return `${out.trimEnd()}…`;
}

/** The message with its text shortened to what FCM takes: the body gives way first. */
export function fitMessage(message: PushMessage): PushMessage {
  const title = shorten(message.title, MAX_TITLE);
  const rest = MAX_JSON - Buffer.byteLength(JSON.stringify({ ...message, title, body: "" }));
  return { ...message, title, body: shorten(message.body, rest) };
}

export interface Phone {
  fcm_token: string;
  p256dh: string;
  auth: string;
}

export type FcmResult =
  | { outcome: "sent" }
  /** The app is gone from the phone, or its token was replaced. */
  | { outcome: "unregistered" }
  /** This phone's push failed; the status is 0 when its keys can't be used. */
  | { outcome: "failed"; status: number }
  /** Google didn't answer, or doesn't accept notify itself (its key or its project): nothing to do with the phone. */
  | { outcome: "unavailable"; code: string };

/** Sends one push to one phone. Never throws. */
export type FcmSender = (phone: Phone, message: PushMessage, opts: { ttl: number; collapseKey: string }) => Promise<FcmResult>;

const Token = z.object({ access_token: z.string().min(1), expires_in: z.number() });
const Refusal = z.object({ error: z.object({ details: z.array(z.object({ errorCode: z.string().optional() })) }) });

const part = (value: unknown) => Buffer.from(JSON.stringify(value)).toString("base64url");

export function fcmSender(config: FcmConfig, options: { fetch?: typeof fetch; now?: () => number } = {}): FcmSender {
  const doFetch = options.fetch ?? fetch;
  const now = options.now ?? Date.now;
  let access: { value: string; until: number } | undefined;

  const post = (url: string, headers: Record<string, string>, body: string | URLSearchParams) =>
    doFetch(url, { method: "POST", headers, body, redirect: "error", signal: AbortSignal.timeout(10_000) });

  /** The service account's access token, kept until five minutes before it ends (it lives an hour). */
  async function accessToken(): Promise<string> {
    if (access && access.until > now()) return access.value;
    const issued = Math.floor(now() / 1000);
    const claims = { iss: config.clientEmail, scope: SCOPE, aud: TOKEN_URL, iat: issued, exp: issued + 3600 };
    const unsigned = `${part({ alg: "RS256", typ: "JWT", ...(config.keyId ? { kid: config.keyId } : {}) })}.${part(claims)}`;
    const assertion = `${unsigned}.${sign("RSA-SHA256", Buffer.from(unsigned), config.key).toString("base64url")}`;
    const res = await post(TOKEN_URL, {}, new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }));
    if (!res.ok) throw new Error(`token_${res.status}`);
    const body = Token.parse(await res.json());
    access = { value: body.access_token, until: now() + (body.expires_in - 300) * 1000 };
    return access.value;
  }

  return async function send(phone, message, { ttl, collapseKey }) {
    let payload: Uint8Array;
    try {
      payload = await encryptPayload(phone, new TextEncoder().encode(JSON.stringify(fitMessage(message))));
    } catch {
      return { outcome: "failed", status: 0 };
    }
    // Data only: Google's code would show a notification block itself, in clear.
    const body = JSON.stringify({
      message: {
        token: phone.fcm_token,
        data: { v: "1", p: Buffer.from(payload).toString("base64url") },
        android: { priority: "HIGH", ttl: `${ttl}s`, collapse_key: collapseKey },
      },
    });
    let status: number;
    let answer: unknown;
    try {
      const headers = { authorization: `Bearer ${await accessToken()}`, "content-type": "application/json" };
      const res = await post(`${API}/v1/projects/${config.projectId}/messages:send`, headers, body);
      status = res.status;
      answer = await res.json().catch(() => null);
    } catch (e) {
      return { outcome: "unavailable", code: e instanceof Error && /^token_\d+$/.test(e.message) ? e.message : "no_answer" };
    }
    if (status >= 200 && status < 300) return { outcome: "sent" };
    const codes = Refusal.safeParse(answer).data?.error.details.map((d) => d.errorCode) ?? [];
    if (codes.includes("UNREGISTERED")) return { outcome: "unregistered" };
    if (status === 401) access = undefined;
    if (status === 401 || status === 404 || (status === 403 && !codes.includes("SENDER_ID_MISMATCH"))) return { outcome: "unavailable", code: `send_${status}` };
    return { outcome: "failed", status };
  };
}
