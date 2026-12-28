import { createHash } from "node:crypto";
import { refuse, type Logger } from "@skilient/platform";
import { importPKCS8, SignJWT, type CryptoKey } from "jose";
import { z } from "zod";

/**
 * Play Integrity (docs/mobile/plan.md §4): the Android app's answer to Turnstile, with nothing to tap. The app
 * sends `pi1:<token>` as its captcha token; Google decodes it and says which app, device and request it was made
 * for. Outbound calls go to playintegrity.googleapis.com, and to oauth2.googleapis.com for the service account's
 * access token. A refusal has Turnstile's reasons, so callers treat both checks alike.
 */
const PREFIX = "pi1:";
/** Google gives no maximum for a token; this is what fits the app gateway's 16 KB body beside the other fields. */
export const MAX_INTEGRITY_TOKEN = 12_000;
/**
 * Either way, because Google documents the time as its own server's only for classic requests, so a phone's clock may
 * have a part in it. Google itself stops a token from being decoded again and again.
 */
const MAX_AGE_MS = 10 * 60_000;

const API = "https://playintegrity.googleapis.com";
const TOKEN_URL = "https://oauth2.googleapis.com/token";
const SCOPE = "https://www.googleapis.com/auth/playintegrity";

/** One for each method that takes a captcha token (docs/mobile/gateway.md). */
export type HumanAction = "sign_up" | "sign_in" | "email_code" | "password_reset";

export interface HumanCheck {
  token: string;
  email: string;
  action: HumanAction;
}

/** Resolves when the token is good for this email and action; refuses otherwise. */
export type PlayIntegrityCheck = (check: HumanCheck) => Promise<void>;

export const isIntegrityToken = (token: string): boolean => token.startsWith(PREFIX);

/** What the app binds a token to: lower-case hex SHA-256 of `<email, trimmed and lower-cased>:<action>`. */
export function integrityHash(email: string, action: HumanAction): string {
  return createHash("sha256").update(`${email.trim().toLowerCase()}:${action}`, "utf8").digest("hex");
}

/**
 * Key Vault `identity-play-integrity`: the app's package name, and the key file Google gives for the service
 * account, pasted whole (other fields in it are ignored).
 */
const Secret = z.object({
  package_name: z.string().regex(/^[A-Za-z]\w*(\.[A-Za-z]\w*)+$/),
  service_account: z.object({
    client_email: z.email(),
    private_key: z.string().min(1),
    private_key_id: z.string().min(1).optional(),
  }),
});

export interface PlayIntegrityConfig {
  packageName: string;
  clientEmail: string;
  keyId: string | undefined;
  key: CryptoKey;
}

/** Null for anything that isn't a usable configuration, such as a placeholder. */
export async function parsePlayIntegrityConfig(secret: string): Promise<PlayIntegrityConfig | null> {
  try {
    const { package_name, service_account } = Secret.parse(JSON.parse(secret));
    return {
      packageName: package_name,
      clientEmail: service_account.client_email,
      keyId: service_account.private_key_id,
      key: await importPKCS8(service_account.private_key, "RS256"),
    };
  } catch {
    return null;
  }
}

// Google leaves a field out when it has nothing to say, so each is optional and a missing one fails its check.
const Decoded = z.object({
  tokenPayloadExternal: z.object({
    requestDetails: z.object({ requestPackageName: z.string().optional(), requestHash: z.string().optional(), timestampMillis: z.coerce.number().optional() }).optional(),
    appIntegrity: z.object({ appRecognitionVerdict: z.string().optional(), packageName: z.string().optional() }).optional(),
    deviceIntegrity: z.object({ deviceRecognitionVerdict: z.array(z.string()).optional() }).optional(),
  }),
});

/** Why Google's answer isn't good enough, as a code for the log; null when it is. */
export function verdictProblem(decoded: unknown, expected: { packageName: string; requestHash: string }, now: number): string | null {
  const parsed = Decoded.safeParse(decoded);
  if (!parsed.success) return "unreadable";
  const { requestDetails, appIntegrity, deviceIntegrity } = parsed.data.tokenPayloadExternal;
  if (requestDetails?.requestPackageName !== expected.packageName) return "other_package";
  if (requestDetails.requestHash !== expected.requestHash) return "other_request";
  if (!(Math.abs(now - (requestDetails.timestampMillis ?? 0)) <= MAX_AGE_MS)) return "not_recent";
  if (appIntegrity?.appRecognitionVerdict !== "PLAY_RECOGNIZED" || appIntegrity.packageName !== expected.packageName) return "app_not_recognised";
  if (!deviceIntegrity?.deviceRecognitionVerdict?.includes("MEETS_DEVICE_INTEGRITY")) return "device_not_trusted";
  return null;
}

export interface PlayIntegrityOptions {
  logger: Logger;
  /** Tests point these at a local fake; they default to Google. */
  apiUrl?: string;
  tokenUrl?: string;
  fetch?: typeof fetch;
  now?: () => number;
}

export function playIntegrityCheck(config: PlayIntegrityConfig, options: PlayIntegrityOptions): PlayIntegrityCheck {
  const { logger, apiUrl = API, tokenUrl = TOKEN_URL, now = Date.now } = options;
  const doFetch = options.fetch ?? fetch;
  let access: { value: string; until: number } | undefined;

  const post = (url: string, headers: Record<string, string>, body: string | URLSearchParams) =>
    doFetch(url, { method: "POST", headers, body, redirect: "error", signal: AbortSignal.timeout(3000) });

  /** The service account's access token, kept until five minutes before it ends (it lives an hour). */
  async function accessToken(): Promise<string> {
    if (access && access.until > now()) return access.value;
    const issued = Math.floor(now() / 1000);
    const assertion = await new SignJWT({ scope: SCOPE })
      .setProtectedHeader({ alg: "RS256", typ: "JWT", ...(config.keyId ? { kid: config.keyId } : {}) })
      .setIssuer(config.clientEmail)
      .setAudience(TOKEN_URL)
      .setIssuedAt(issued)
      .setExpirationTime(issued + 3600)
      .sign(config.key);
    const res = await post(tokenUrl, {}, new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }));
    if (!res.ok) throw new Error(`token_${res.status}`);
    const body = z.object({ access_token: z.string().min(1), expires_in: z.number() }).parse(await res.json());
    access = { value: body.access_token, until: now() + (body.expires_in - 300) * 1000 };
    return access.value;
  }

  /** Google's answer, or null when it says the token isn't one it can decode for this app. */
  async function decode(token: string): Promise<unknown> {
    const headers = { authorization: `Bearer ${await accessToken()}`, "content-type": "application/json" };
    const res = await post(`${apiUrl}/v1/${config.packageName}:decodeIntegrityToken`, headers, JSON.stringify({ integrity_token: token }));
    if (res.status === 400) return null;
    if (res.status === 401) access = undefined;
    if (!res.ok) throw new Error(`decode_${res.status}`);
    return res.json();
  }

  return async function check({ token, email, action }) {
    const refused = (problem: string) => {
      logger.warn("integrity.refused", { action: `integrity.${action}`, outcome: "refused", error_code: problem });
      return refuse("precondition", "captcha_invalid");
    };
    const value = token.slice(PREFIX.length);
    if (!value || token.length > MAX_INTEGRITY_TOKEN) throw refused("bad_token");
    let decoded: unknown;
    try {
      decoded = await decode(value);
    } catch (e) {
      const code = e instanceof Error && /^(token|decode)_\d+$/.test(e.message) ? e.message : e instanceof Error ? e.name : "unknown";
      logger.warn("integrity.unavailable", { action: `integrity.${action}`, outcome: "error", error_code: code });
      throw refuse("unavailable", "captcha_unavailable");
    }
    const problem = decoded === null ? "not_decodable" : verdictProblem(decoded, { packageName: config.packageName, requestHash: integrityHash(email, action) }, now());
    if (problem) throw refused(problem);
  };
}
