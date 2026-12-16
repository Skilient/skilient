/**
 * Shared pure & cryptographic helpers for the Azure W15 load seeder (scripts/load/seed.mjs)
 * and unit-tested in tests/unit/load-test.test.ts.
 *
 * Zero Supabase dependencies. Uses Node built-in `node:crypto` for deterministic UUIDs, Ed25519
 * access tokens, event ticket sealing, and Record entry signing, and `hash-wasm` Argon2id
 * matching `services/identity/src/domain/password.ts`.
 *
 * The k6 journeys (tests/load/lib/users.js) import `loadEmail`, `loadUsername`, `officerEmail`,
 * and `pairOf` from here so account names and chat pairs never drift.
 */
import {
  createCipheriv,
  createHash,
  createPrivateKey,
  createPublicKey,
  generateKeyPairSync,
  randomBytes,
  sign as edSign,
} from "node:crypto";
import { createRequire } from "node:module";

export const DEFAULT_LOAD_DOMAIN = "nutech.edu.pk";
export const USER_TOKEN_ISSUER = "skilient-identity";
export const USER_TOKEN_AUDIENCE = "skilient";
export const DEFAULT_ACCESS_TOKEN_TTL_SECONDS = 7200; // 2h for load runs

/** Exact OWASP Argon2id parameters from services/identity/src/domain/password.ts. */
export const ARGON2ID_PARAMS = Object.freeze({
  memorySize: 19_456,
  iterations: 2,
  parallelism: 1,
  hashLength: 32,
});

/** Crockford base32 alphabet matching services/credentials/src/signing/sign.ts. */
export const RECORD_CODE_ALPHABET = "0123456789ABCDEFGHJKMNPQRSTVWXYZ";

const pad = (n, width = 5) => String(n).padStart(width, "0");

// ---------------------------------------------------------------------------
// Deterministic naming & pairing helpers
// ---------------------------------------------------------------------------

/** The n-th synthetic student email (1-based). */
export const loadEmail = (n, domain = DEFAULT_LOAD_DOMAIN) => `load-${pad(n)}@${domain}`;
export const studentEmail = loadEmail;

/** The n-th synthetic student username / handle (1-based). */
export const loadUsername = (n) => `load_${pad(n)}`;
export const studentUsername = loadUsername;

/** The s-th officer account email (1-based); two per society. */
export const officerEmail = (s, domain = DEFAULT_LOAD_DOMAIN) => `load-officer-${pad(s, 2)}@${domain}`;
export const officerUsername = (s) => `load_officer_${pad(s, 2)}`;

/** The k6 chat partner of student n: the student half the population away, so pairs never overlap. */
export function pairOf(n, users) {
  const half = Math.floor(users / 2);
  return ((n - 1 + half) % users) + 1;
}

export const pick = (list, i) => list[i % list.length];

/** Deterministic PRNG (mulberry32), so re-runs build the same graph and content. */
export function seeded(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// ---------------------------------------------------------------------------
// Deterministic RFC 4122 v5-shaped UUIDs & canonical keys
// ---------------------------------------------------------------------------

/** Deterministic UUID derived from SHA-256("skilient-load:<namespace>:<key>"). */
export function deterministicUuid(namespace, key) {
  const bytes = createHash("sha256").update(`skilient-load:${namespace}:${key}`, "utf8").digest().subarray(0, 16);
  bytes[6] = (bytes[6] & 0x0f) | 0x50; // version 5
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
  const hex = bytes.toString("hex");
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20, 32)}`;
}

export const universityUuid = (domain = DEFAULT_LOAD_DOMAIN) => deterministicUuid("university", domain.toLowerCase());
export const studentUuid = (i) => deterministicUuid("student", String(i));
export const officerUuid = (s) => deterministicUuid("officer", String(s));
export const societyUuid = (s) => deterministicUuid("society", String(s));
export const eventUuid = (i) => deterministicUuid("event", String(i));
export const pastEventUuid = (s, k) => deterministicUuid("past-event", `${s}:${k}`);
export const eventSessionUuid = (eventId, pos = 1) => deterministicUuid("event-session", `${eventId}:${pos}`);
export const eventTicketTypeUuid = (eventId, pos = 1) => deterministicUuid("event-ticket-type", `${eventId}:${pos}`);
export const postUuid = (i) => deterministicUuid("post", String(i));
export const commentUuid = (i) => deterministicUuid("comment", String(i));
export const ventureUuid = (i) => deterministicUuid("venture", String(i));
export const ventureRoleUuid = (ventureId, pos = 1) => deterministicUuid("venture-role", `${ventureId}:${pos}`);
export const ideaUuid = (i) => deterministicUuid("idea", String(i));
export const ideaCommentUuid = (i) => deterministicUuid("idea-comment", String(i));
export const recordEntryUuid = (userId, sourceId, kind = "attended") =>
  deterministicUuid("record-entry", `${userId}:${sourceId}:${kind}`);

/** Canonical DM key (`least:greatest`), matching messaging.threads.dm_key. */
export function dmKey(a, b) {
  const sa = String(a);
  const sb = String(b);
  return sa < sb ? `${sa}:${sb}` : `${sb}:${sa}`;
}

/** Deterministic DM thread UUID for any pair (student indices or user UUIDs, order-independent). */
export function threadUuid(a, b) {
  if (typeof a === "number" && typeof b === "number") {
    const [lo, hi] = a < b ? [a, b] : [b, a];
    return deterministicUuid("dm-thread", `${lo}:${hi}`);
  }
  return deterministicUuid("dm-thread", dmKey(a, b));
}

export const dmMessageUuid = (threadId, seq = 1) => deterministicUuid("dm-message", `${threadId}:${seq}`);

/** Exact SHA-256 department hash matching services/people/src/store/publish.ts. */
export function departmentHash(department) {
  return createHash("sha256").update(department, "utf8").digest("hex");
}

// ---------------------------------------------------------------------------
// Strict target safety guard (never touch production, staging/main, or unconfirmed hosts)
// ---------------------------------------------------------------------------

const LOCAL_HOSTS = new Set(["127.0.0.1", "localhost", "::1", "[::1]"]);

function checkHost(rawHost, allowLocalTest) {
  const host = String(rawHost).trim().toLowerCase();
  if (!host) return "database host is empty";
  if (host.includes("skilient-rg")) return `host ${host} references production resource group skilient-rg`;
  if (host === "skilient.com" || host.endsWith(".skilient.com")) {
    return `host ${host} is a skilient.com production domain`;
  }
  if (
    host === "skilient-pg.postgres.database.azure.com" ||
    host.startsWith("skilient-pg.") ||
    host.startsWith("skilient.private.") ||
    host.startsWith("skilient-prod")
  ) {
    return `host ${host} is a production Postgres host`;
  }
  if (LOCAL_HOSTS.has(host) && !allowLocalTest) {
    return `local host ${host} is refused unless allowLocalTest is true`;
  }
  return null;
}

/**
 * Refuses every target except `SKILIENT_ENV === "preview"` AND `DB_NAME === "load"`.
 * Also validates `databaseUrl` (must be postgres://.../load and not a prod host or disallowed local host),
 * optional `host` (PGHOST/DB_HOST), and optional `resourceGroup`.
 * Returns a human-readable refusal reason, or `null` when safe to proceed.
 */
export function checkTarget(opts) {
  if (!opts || typeof opts !== "object") {
    return "checkTarget requires { env, dbName, databaseUrl?, allowLocalTest? }";
  }
  const { env, dbName, databaseUrl, host, resourceGroup, allowLocalTest = false } = opts;

  if (!env) return "SKILIENT_ENV is missing (must be 'preview')";
  if (env !== "preview") return `SKILIENT_ENV (${env}) must be 'preview'`;

  if (!dbName) return "DB_NAME is missing (must be 'load')";
  if (dbName === "skilient") return "DB_NAME 'skilient' is the production database";
  if (dbName === "main") return "DB_NAME 'main' is the staging database, not 'load'";
  if (dbName !== "load") return `DB_NAME (${dbName}) must be 'load'`;

  if (resourceGroup && String(resourceGroup).toLowerCase().includes("skilient-rg")) {
    return `resource group ${resourceGroup} is production (skilient-rg)`;
  }

  if (databaseUrl !== undefined && databaseUrl !== null && databaseUrl !== "") {
    if (typeof databaseUrl !== "string") return "DATABASE_URL must be a string";
    if (databaseUrl.toLowerCase().includes("skilient-rg")) {
      return "DATABASE_URL references production resource group skilient-rg";
    }
    let parsed;
    try {
      parsed = new URL(databaseUrl);
    } catch {
      return "DATABASE_URL is not a valid URL";
    }
    if (parsed.protocol !== "postgres:" && parsed.protocol !== "postgresql:") {
      return `DATABASE_URL protocol (${parsed.protocol}) must be postgres: or postgresql:`;
    }
    const urlDb = decodeURIComponent(parsed.pathname.replace(/^\/+/, ""));
    if (urlDb === "skilient") return "DATABASE_URL targets production database /skilient";
    if (urlDb === "main") return "DATABASE_URL targets staging database /main";
    if (urlDb !== "load") return `DATABASE_URL database path (/${urlDb}) must be /load`;

    const hostErr = checkHost(parsed.hostname, allowLocalTest);
    if (hostErr) return hostErr;
  }

  if (host !== undefined && host !== null && host !== "") {
    const hostErr = checkHost(host, allowLocalTest);
    if (hostErr) return hostErr;
  }

  return null;
}

// ---------------------------------------------------------------------------
// Ed25519 access-token minting (100% compatible with packages/platform & services/identity)
// ---------------------------------------------------------------------------

// Fixed 16-byte PKCS#8 DER header for a raw 32-byte Ed25519 private seed (RFC 8410).
const ED25519_PKCS8_PREFIX = Buffer.from("302e020100300506032b657004220420", "hex");

/**
 * Parses an Ed25519 private key from any of:
 * - KeyObject (passed straight through)
 * - JWK object or JSON string (`{"kty":"OKP","crv":"Ed25519","d":"...","x":"..."}` — Key Vault format)
 * - PEM string (`-----BEGIN PRIVATE KEY-----...`)
 * - Base64 or Base64url PKCS#8 DER bytes, or raw 32-byte Ed25519 seed
 */
export function parseEd25519PrivateKey(privateKeyPemOrB64) {
  if (!privateKeyPemOrB64) throw new Error("Ed25519 private key is required");
  if (typeof privateKeyPemOrB64 === "object" && typeof privateKeyPemOrB64.asymmetricKeyType === "string") {
    if (privateKeyPemOrB64.asymmetricKeyType !== "ed25519") {
      throw new Error(`expected ed25519 key, got ${privateKeyPemOrB64.asymmetricKeyType}`);
    }
    return privateKeyPemOrB64;
  }
  if (typeof privateKeyPemOrB64 === "object") {
    return createPrivateKey({ key: privateKeyPemOrB64, format: "jwk" });
  }
  const trimmed = String(privateKeyPemOrB64).trim();
  if (trimmed.startsWith("{")) {
    const jwk = JSON.parse(trimmed);
    if (jwk.kty !== "OKP" || jwk.crv !== "Ed25519" || !jwk.d) {
      throw new Error("JWK must be a private Ed25519 OKP key");
    }
    return createPrivateKey({ key: jwk, format: "jwk" });
  }
  if (trimmed.includes("-----BEGIN")) {
    return createPrivateKey({ key: trimmed, format: "pem" });
  }
  const encoding = /[-_]/.test(trimmed) && !/[+/]/.test(trimmed) ? "base64url" : "base64";
  const raw = Buffer.from(trimmed, encoding);
  if (raw.length === 32) {
    return createPrivateKey({ key: Buffer.concat([ED25519_PKCS8_PREFIX, raw]), format: "der", type: "pkcs8" });
  }
  return createPrivateKey({ key: raw, format: "der", type: "pkcs8" });
}

/**
 * Mints a signed Ed25519 (EdDSA) user access JWT matching `services/identity/src/keys.ts`
 * and verified by `packages/platform/src/auth/user-token.ts`.
 */
export function mintLoadAccessToken({
  userId,
  email,
  kid,
  privateKeyPemOrB64,
  ttlSeconds = DEFAULT_ACCESS_TOKEN_TTL_SECONDS,
  universityId = null,
  agreementVersion = 1,
  role = "student",
  aal = "aal1",
  tv = 0,
  sid = undefined,
  gate = undefined,
  now = Date.now(),
}) {
  if (!userId) throw new Error("mintLoadAccessToken: userId is required");
  if (!kid) throw new Error("mintLoadAccessToken: kid is required");
  const key = parseEd25519PrivateKey(privateKeyPemOrB64);
  const iat = Math.floor(now / 1000);
  const exp = iat + Math.trunc(ttlSeconds);
  const sessionId = sid ?? deterministicUuid("session", userId);

  const gateClaims = gate ?? {
    has_profile: true,
    role,
    university_id: universityId,
    onboarding_complete: true,
    onboarding_step: 6,
    agreement_version: agreementVersion,
    agreement_accepted: true,
    email_allowed: true,
    status: "active",
    portals: { recruiter: false, university: false },
  };

  const header = { alg: "EdDSA", kid };
  const payload = {
    iss: USER_TOKEN_ISSUER,
    aud: USER_TOKEN_AUDIENCE,
    sub: userId,
    iat,
    exp,
    aal,
    tv,
    sid: sessionId,
    ...(email ? { email } : {}),
    gate: gateClaims,
  };

  const headerB64 = Buffer.from(JSON.stringify(header), "utf8").toString("base64url");
  const payloadB64 = Buffer.from(JSON.stringify(payload), "utf8").toString("base64url");
  const signingInput = `${headerB64}.${payloadB64}`;
  const sig = edSign(null, Buffer.from(signingInput, "utf8"), key).toString("base64url");
  return `${signingInput}.${sig}`;
}

/** Exports the public JWK `{ kty, crv, x, kid, alg: "EdDSA", use: "sig" }` for an Ed25519 private key. */
export function publicJwkFromPrivateKey(privateKeyPemOrB64, kid) {
  const priv = parseEd25519PrivateKey(privateKeyPemOrB64);
  const pub = createPublicKey(priv).export({ format: "jwk" });
  return { kty: pub.kty, crv: pub.crv, x: pub.x, kid, alg: "EdDSA", use: "sig" };
}

// ---------------------------------------------------------------------------
// Argon2id password hashing (exact match with services/identity/src/domain/password.ts)
// ---------------------------------------------------------------------------

let hashWasmPromise;
async function loadHashWasm() {
  if (!hashWasmPromise) {
    hashWasmPromise = (async () => {
      try {
        return await import("hash-wasm");
      } catch {
        const req = createRequire(new URL("../../../../services/identity/package.json", import.meta.url));
        return req("hash-wasm");
      }
    })();
  }
  return hashWasmPromise;
}

/**
 * Hashes a password with OWASP Argon2id (19 MiB, 2 passes, 1 lane, 32-byte hash) in PHC format,
 * byte-for-byte compatible with `services/identity/src/domain/password.ts`.
 * Call once in `seed.mjs` and reuse the hash across all synthetic load accounts.
 */
export async function hashLoadPassword(password, salt = randomBytes(16)) {
  if (typeof password !== "string" || password.length === 0) {
    throw new Error("hashLoadPassword: non-empty password is required");
  }
  const { argon2id } = await loadHashWasm();
  return argon2id({
    password,
    salt,
    ...ARGON2ID_PARAMS,
    outputType: "encoded",
  });
}

/** Verifies a password against an Argon2id PHC hash. */
export async function verifyLoadPassword(hash, password) {
  const { argon2Verify } = await loadHashWasm();
  return argon2Verify({ password, hash });
}

// ---------------------------------------------------------------------------
// Community event ticket secret sealing (matches services/community/src/domain/ticket.ts)
// ---------------------------------------------------------------------------

const TICKET_SECRET_VERSION = 1;

/** Seals a 32-byte event ticket secret with AES-256-GCM under community-ticket-key (AAD = eventId). */
export function sealEventTicketSecret(ticketKeyBuf, eventId, secretBuf) {
  if (ticketKeyBuf.length !== 32) throw new Error("community-ticket-key must be 32 bytes");
  const secret = secretBuf ?? createHash("sha256").update(`skilient-load:ticket-secret:${eventId}`, "utf8").digest();
  const iv = createHash("sha256").update(`skilient-load:ticket-iv:${eventId}`, "utf8").digest().subarray(0, 12);
  const cipher = createCipheriv("aes-256-gcm", ticketKeyBuf, iv);
  cipher.setAAD(Buffer.from(eventId, "utf8"));
  const body = Buffer.concat([cipher.update(secret), cipher.final()]);
  return Buffer.concat([Buffer.from([TICKET_SECRET_VERSION]), iv, cipher.getAuthTag(), body]);
}

// ---------------------------------------------------------------------------
// Credentials Record entry signing (matches services/credentials/src/signing/sign.ts)
// ---------------------------------------------------------------------------

/** RFC 8785 JSON Canonicalization Scheme (matching services/credentials/src/signing/canonical.ts). */
export function canonicalizeJson(value) {
  if (value === null) return "null";
  if (typeof value === "boolean") return value ? "true" : "false";
  if (typeof value === "number") {
    if (!Number.isFinite(value)) throw new Error("non-finite number");
    return JSON.stringify(value);
  }
  if (typeof value === "string") return JSON.stringify(value);
  if (Array.isArray(value)) return `[${value.map((v) => canonicalizeJson(v)).join(",")}]`;
  if (typeof value === "object") {
    const keys = Object.keys(value)
      .filter((k) => value[k] !== undefined)
      .sort();
    return `{${keys.map((k) => `${JSON.stringify(k)}:${canonicalizeJson(value[k])}`).join(",")}}`;
  }
  throw new Error(`cannot canonicalize ${typeof value}`);
}

/** Deterministic 10-char Crockford base32 code matching credentials.codes constraint. */
export function deterministicRecordCode(seedKey) {
  const bytes = createHash("sha256").update(`skilient-load:record-code:${seedKey}`, "utf8").digest();
  let out = "";
  for (let i = 0; i < 10; i++) out += RECORD_CODE_ALPHABET[bytes[i] & 31];
  return out;
}

/** Extracts raw 32-byte Ed25519 public key (base64url) from a PKCS#8 base64 private key. */
export function credentialsPublicKeyOf(privateKeyPkcs8Base64) {
  const priv = createPrivateKey({ key: Buffer.from(privateKeyPkcs8Base64, "base64"), format: "der", type: "pkcs8" });
  const spki = createPublicKey(priv).export({ format: "der", type: "spki" });
  return Buffer.from(spki.subarray(spki.length - 32)).toString("base64url");
}

/** Generates a deterministic load-only credentials signing key (when CREDENTIALS_SIGNING_KEY is unset). */
export function deterministicCredentialsSigningKey() {
  const seed = createHash("sha256").update("skilient-load:credentials-signing-key:v1", "utf8").digest();
  const priv = createPrivateKey({ key: Buffer.concat([ED25519_PKCS8_PREFIX, seed]), format: "der", type: "pkcs8" });
  const privateKey = priv.export({ format: "der", type: "pkcs8" }).toString("base64");
  const publicKey = credentialsPublicKeyOf(privateKey);
  const keyHash = createHash("sha256").update(Buffer.from(publicKey, "base64url")).digest("hex").slice(0, 8);
  return { keyId: `cv-20260101-${keyHash}`, publicKey, privateKey };
}

/** Signs a RecordEnvelope identically to services/credentials/src/signing/sign.ts. */
export function signRecordEnvelope(envelope, privateKeyPkcs8Base64) {
  const priv = createPrivateKey({ key: Buffer.from(privateKeyPkcs8Base64, "base64"), format: "der", type: "pkcs8" });
  const hashBytes = createHash("sha256").update(canonicalizeJson(envelope), "utf8").digest();
  const signature = edSign(null, hashBytes, priv).toString("base64url");
  return { hash: hashBytes.toString("hex"), signature };
}

/** Generates a fresh Ed25519 key pair for tests. */
export function generateTestEd25519KeyPair(kid = "test-kid-1") {
  const { privateKey } = generateKeyPairSync("ed25519");
  const privateJwk = privateKey.export({ format: "jwk" });
  const privatePem = privateKey.export({ format: "pem", type: "pkcs8" });
  const privateDerB64 = privateKey.export({ format: "der", type: "pkcs8" }).toString("base64");
  const publicJwk = publicJwkFromPrivateKey(privateKey, kid);
  return { kid, privateKey, privateJwk, privatePem, privateDerB64, publicJwk };
}
