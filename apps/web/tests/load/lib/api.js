/**
 * ConnectRPC unary JSON over HTTP/1.1 client for k6 load tests (W15 Azure backend).
 *
 * Matches `@skilient/platform` wire contract exactly:
 *   - Endpoint: `POST <CORE_URL>/skilient.<service>.v1.<Service>/<Method>`
 *   - Headers (packages/platform/src/context.ts):
 *       Content-Type: application/json
 *       Connect-Protocol-Version: 1
 *       x-skilient-service: <60s HS256 JWT; iss="skilient-service:web", aud="<service>">
 *       x-skilient-depth: 1
 *       x-request-id: <8..64 [A-Za-z0-9_-]>
 *       idempotency-key: <8..200 [A-Za-z0-9_-]> (on writes and counted reads)
 *       Authorization: Bearer <user Ed25519 JWT> (when authenticated)
 *   - Token signing (packages/platform/src/auth/service-token.ts):
 *       HS256 signed with base64url-decoded SERVICE_TOKEN_KEY (>= 32 bytes),
 *       lifetime 60s, cached 45s per audience per VU.
 */
import crypto from "k6/crypto";
import encoding from "k6/encoding";
import exec from "k6/execution";
import http from "k6/http";
import { check, fail } from "k6";
import { Trend } from "k6/metrics";

export const CORE_URL = (__ENV.CORE_URL || "http://skilprev-load-core:8081").replace(/\/$/, "");
export const CORE_A_URL = (__ENV.CORE_A_URL || "").replace(/\/$/, "");
export const CORE_B_URL = (__ENV.CORE_B_URL || "").replace(/\/$/, "");
export const APP_URL = (__ENV.APP_URL || "http://127.0.0.1:3100").replace(/\/$/, "");
export const PASSWORD = __ENV.LOAD_PASSWORD || "";
export const AUTH_MODE = (__ENV.LOAD_AUTH_MODE || "preminted").trim().toLowerCase();
export const CALLER = (__ENV.LOAD_CALLER || "web").trim();
export const RPC_TIMEOUT = __ENV.LOAD_RPC_TIMEOUT || "10s";

const SERVICE_TOKEN_KEY_RAW = (__ENV.SERVICE_TOKEN_KEY || "").trim();
const ISSUER_PREFIX = "skilient-service:";
const TOKEN_LIFETIME_S = 60;
const TOKEN_REUSE_MS = 45_000;

const SERVICE_TYPES = {
  identity: "skilient.identity.v1.IdentityService",
  people: "skilient.people.v1.PeopleService",
  content: "skilient.content.v1.ContentService",
  messaging: "skilient.messaging.v1.MessagingService",
  work: "skilient.work.v1.WorkService",
  community: "skilient.community.v1.CommunityService",
  credentials: "skilient.credentials.v1.CredentialsService",
  ranking: "skilient.ranking.v1.RankingService",
  market: "skilient.market.v1.MarketService",
  notify: "skilient.notify.v1.NotifyService",
};

const CORE_A_SERVICES = new Set(["identity", "people", "content", "notify", "trust", "media"]);

const JWT_HEADER_B64 = encoding.b64encode(JSON.stringify({ alg: "HS256" }), "rawurl");

let decodedServiceKey = null;
const serviceTokenCache = Object.create(null);
let idSeq = 0;

function getServiceKeyBytes() {
  if (decodedServiceKey) return decodedServiceKey;
  if (!SERVICE_TOKEN_KEY_RAW) {
    fail("SERVICE_TOKEN_KEY is required for ConnectRPC API load calls");
  }
  const unpadded = SERVICE_TOKEN_KEY_RAW.replace(/=+$/, "");
  const bytes = encoding.b64decode(unpadded, "rawurl", "b");
  if (!bytes || bytes.byteLength < 32) {
    fail("SERVICE_TOKEN_KEY must decode to at least 32 bytes (base64url)");
  }
  decodedServiceKey = bytes;
  return decodedServiceKey;
}

/**
 * Mints (or returns a <=45s cached) 60s HS256 `x-skilient-service` JWT for `audience`.
 * Exact match for `packages/platform/src/auth/service-token.ts` (`createServiceSigner`).
 */
export function serviceToken(audience) {
  const nowMs = Date.now();
  const cached = serviceTokenCache[audience];
  if (cached && cached.until > nowMs) return cached.token;

  const iat = Math.floor(nowMs / 1000);
  const payloadB64 = encoding.b64encode(
    JSON.stringify({
      iss: `${ISSUER_PREFIX}${CALLER}`,
      aud: audience,
      iat,
      exp: iat + TOKEN_LIFETIME_S,
    }),
    "rawurl",
  );
  const signingInput = `${JWT_HEADER_B64}.${payloadB64}`;
  const sigB64 = crypto.hmac("sha256", getServiceKeyBytes(), signingInput, "base64rawurl");
  const token = `${signingInput}.${sigB64}`;
  serviceTokenCache[audience] = { token, until: nowMs + TOKEN_REUSE_MS };
  return token;
}

/** Generates a unique `[A-Za-z0-9_-]` identifier (<= 48 chars) valid for both x-request-id and idempotency-key. */
function uniqueKey(prefix) {
  idSeq += 1;
  let vu = 0;
  try {
    vu = exec.vu.idInTest || 0;
  } catch {
    vu = 0;
  }
  const rand = crypto.hexEncode(crypto.randomBytes(6));
  return `${prefix}_${vu}_${idSeq}_${rand}`;
}

export function sha256Hex(value) {
  return crypto.sha256(String(value), "hex");
}

/** Resolves the HTTP/1.1 base URL for a given service name. */
export function serviceBaseUrl(service) {
  const envKey = `SERVICE_URL_${service.toUpperCase().replace(/-/g, "_")}`;
  if (__ENV[envKey]) return __ENV[envKey].replace(/\/$/, "");
  if (CORE_A_SERVICES.has(service) && CORE_A_URL) return CORE_A_URL;
  if (!CORE_A_SERVICES.has(service) && CORE_B_URL) return CORE_B_URL;
  return CORE_URL;
}

/** Builds the full ConnectRPC unary URL for `(service, method)`. */
export function rpcUrl(service, method) {
  const typeName = SERVICE_TYPES[service];
  if (!typeName) fail(`Unknown ConnectRPC service "${service}"`);
  return `${serviceBaseUrl(service)}/${typeName}/${method}`;
}

/**
 * Builds ConnectRPC unary JSON headers for `(service, token)`.
 * Attaches a fresh `idempotency-key` by default unless `idempotency: false` is passed,
 * covering all writes AND counted reads (`SearchPeople`, `GetProfile`, `SurveyForPosts`).
 */
export function rpcHeaders(service, token, opts = {}) {
  const headers = {
    "Content-Type": "application/json",
    "Connect-Protocol-Version": "1",
    "x-skilient-service": serviceToken(service),
    "x-skilient-depth": "1",
    "x-request-id": opts.requestId || uniqueKey("req"),
  };
  if (opts.idempotency !== false) {
    headers["idempotency-key"] = typeof opts.idempotency === "string" ? opts.idempotency : uniqueKey("idem");
  }
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }
  return headers;
}

/** Safely parses a JSON response body (returns `{}` on empty or invalid body). */
export function jsonBody(res) {
  if (!res || !res.body) return {};
  try {
    return res.json() || {};
  } catch {
    return {};
  }
}

/** Parses ConnectRPC responses whose payload is a Protobuf JSON-string wrapper (`{ json: "{...}" }`). */
export function wrappedJson(res) {
  const body = jsonBody(res);
  if (typeof body.json === "string" && body.json.length > 0) {
    try {
      return JSON.parse(body.json);
    } catch {
      return {};
    }
  }
  return body;
}

/** Builds a single `http.batch` request tuple for a ConnectRPC unary JSON call. */
export function rpcRequest(who, service, method, payload = {}, opts = {}) {
  const token = typeof who === "string" ? who : who?.token || "";
  const url = rpcUrl(service, method);
  const tagName = opts.tagName || `${service}.${method}`;
  return [
    "POST",
    url,
    JSON.stringify(payload),
    {
      headers: rpcHeaders(service, token, opts),
      timeout: opts.timeout || RPC_TIMEOUT,
      tags: { name: tagName, service, method, kind: opts.kind || "rpc" },
    },
  ];
}

/** Executes one ConnectRPC unary JSON call and checks for HTTP 200 (unless `opts.check === false`). */
export function rpc(who, service, method, payload = {}, opts = {}) {
  const token = typeof who === "string" ? who : who?.token || "";
  const url = rpcUrl(service, method);
  const tagName = opts.tagName || `${service}.${method}`;
  const res = http.post(url, JSON.stringify(payload), {
    headers: rpcHeaders(service, token, opts),
    timeout: opts.timeout || RPC_TIMEOUT,
    tags: { name: tagName, service, method, kind: opts.kind || "rpc" },
  });
  if (opts.check !== false) {
    const ok = check(res, { [`${service}.${method} ok`]: (r) => r.status === 200 });
    if (!ok) {
      const detail = typeof res.body === "string" ? res.body.slice(0, 180) : "";
      console.warn(`rpc ${service}.${method} failed: status=${res.status} body=${detail}`);
    }
  }
  return res;
}

/**
 * Signs in via `skilient.identity.v1.IdentityService/SignInPassword` (Argon2id + session issuance).
 * Uses deterministic 64-hex `deviceHash` and per-email `ipHash` so `identity`'s Zod schema and
 * rate-limit buckets match real browser sign-ins cleanly.
 */
export function signInPassword(email, password = PASSWORD) {
  if (!password) fail(`LOAD_PASSWORD is required to sign in ${email}`);
  const normalizedEmail = String(email).trim().toLowerCase();
  const res = rpc(
    null,
    "identity",
    "SignInPassword",
    {
      email: normalizedEmail,
      password,
      deviceHash: sha256Hex(`k6-load-device:${normalizedEmail}`),
      ipHash: sha256Hex(`k6-load-ip:${normalizedEmail}`),
      userAgent: "skilient-k6-load/1.0",
      captchaToken: "",
    },
    { kind: "auth", tagName: "identity.SignInPassword", check: false },
  );
  const ok = check(res, { "identity.SignInPassword ok": (r) => r.status === 200 });
  if (!ok) {
    fail(`identity.SignInPassword failed for ${normalizedEmail}: status=${res.status} body=${String(res.body || "").slice(0, 200)}`);
  }
  const body = jsonBody(res);
  const session = body.session || {};
  const accessToken = session.accessToken || session.access_token || "";
  if (!accessToken) {
    fail(`identity.SignInPassword returned no accessToken for ${normalizedEmail}`);
  }
  return {
    token: accessToken,
    refreshToken: session.refreshToken || session.refresh_token || "",
    sessionId: session.sessionId || session.session_id || "",
    email: normalizedEmail,
  };
}

/**
 * Resolves a VU session for a fixture student/officer.
 * Uses pre-minted Ed25519 JWT when `LOAD_AUTH_MODE !== "signin"` and `actor.accessToken` is present;
 * otherwise performs a real `identity.SignInPassword` call.
 */
export function resolveSession(actor) {
  if (!actor) fail("resolveSession called with empty actor");
  const usePreminted = AUTH_MODE !== "signin" && Boolean(actor.accessToken);
  if (usePreminted) {
    return {
      token: actor.accessToken,
      userId: actor.userId,
      email: actor.email,
      username: actor.username || actor.handle || "",
      samplePostId: actor.samplePostId || null,
      authSource: "preminted",
    };
  }
  const signed = signInPassword(actor.email, PASSWORD);
  return {
    token: signed.token,
    refreshToken: signed.refreshToken,
    sessionId: signed.sessionId,
    userId: actor.userId,
    email: actor.email,
    username: actor.username || actor.handle || "",
    samplePostId: actor.samplePostId || null,
    authSource: "signin",
  };
}

/**
 * Exercises a real `identity.SignInPassword` call for the 2% live-auth slice even in `preminted` mode.
 * Only replaces `who.token` when running in `signin` mode so a 15-minute live access token never
 * clobbers a 2-hour preminted token mid-run. No-ops gracefully when `LOAD_PASSWORD` is unset.
 */
export function exerciseSignIn(who) {
  if (!PASSWORD || !who || !who.email) return null;
  const signed = signInPassword(who.email, PASSWORD);
  if (who.authSource !== "preminted") {
    who.token = signed.token;
    who.refreshToken = signed.refreshToken;
    who.sessionId = signed.sessionId;
  }
  return signed;
}

/**
 * Replicates web's `<= 3` parallel service calls for one signed-in page load (`docs/azure/prd.md`):
 *   - Web verifies the session token locally (zero DB/RPC trip).
 *   - Web fires `people.GetShell` + up to 2 page service reads in parallel via `http.batch`.
 *
 * `calls` is an array of `[service, method, payload?, opts?]` tuples (at most 2 entries).
 * Records total parallel wall-clock time into `page_data` (and `extra` trend if provided).
 * Returns the array of responses matching `calls` (excluding `people.GetShell`).
 */
export const pageData = new Trend("page_data", true);

export function page(who, name, calls = [], extra = null) {
  if (calls.length > 2) {
    console.warn(`page ${name}: ${calls.length + 1} parallel calls exceeds PRD <=3 calls/page rule`);
  }
  const batchSpecs = [
    ["people", "GetShell", {}, { kind: "page", tagName: "people.GetShell", idempotency: false }],
    ...calls.map(([service, method, payload = {}, opts = {}]) => [
      service,
      method,
      payload,
      { kind: "page", tagName: `${service}.${method}`, ...opts },
    ]),
  ];

  const start = Date.now();
  const responses = http.batch(
    batchSpecs.map(([service, method, payload, opts]) => rpcRequest(who, service, method, payload, opts)),
  );
  const ms = Date.now() - start;

  pageData.add(ms, { page: name });
  if (extra) extra.add(ms, { page: name });

  const failed = [];
  for (let i = 0; i < responses.length; i++) {
    const r = responses[i];
    if (!r || r.status !== 200) {
      const [svc, meth] = batchSpecs[i];
      const detail = r && typeof r.body === "string" && r.body.length > 0 ? `(${r.body.slice(0, 160)})` : "";
      failed.push(`${svc}.${meth}:${r ? r.status : "none"}${detail}`);
    }
  }
  if (!check(failed, { [`${name} page data`]: (f) => f.length === 0 })) {
    console.warn(`page ${name} failed: ${failed.join(", ")}`);
  }

  return responses.slice(1);
}
