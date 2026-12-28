/**
 * The Google the Android app's sign-in meets, as one local server with its own keys: the ID-token keys, the token
 * endpoint for a service account, and Play Integrity's decode method. No real network.
 */
import { createHash } from "node:crypto";
import { createServer, type Server } from "node:http";
import type { AddressInfo } from "node:net";
import { exportJWK, exportPKCS8, generateKeyPair, jwtVerify, SignJWT, type CryptoKey } from "jose";
import { integrityHash, type HumanAction } from "../src/domain/play-integrity";

export const APP_CLIENT_ID = "app-web-client.apps.test";
export const PACKAGE = "com.skilient.app";
const ACCOUNT = "play-integrity@skilient-test.iam.gserviceaccount.com";

export const sha256 = (v: string) => createHash("sha256").update(v).digest("hex");

export interface IdTokenOptions {
  /** The claim Google puts in the token; null for none. Defaults to the hash of `nonce`. */
  nonceClaim?: string | null;
  audience?: string;
  issuer?: string;
  expires?: string;
  key?: "google" | "other";
}

export interface FakeGoogle {
  url: string;
  jwksUrl: string;
  tokenUrl: string;
  /** The Key Vault secret `identity-play-integrity`, for this server's service account. */
  integritySecret: string;
  /** An ID token as Android's Credential Manager returns it, for the value the app sends as `nonce`. */
  idToken(claims: Record<string, unknown>, nonce: string, options?: IdTokenOptions): Promise<string>;
  /** A `pi1:` token for this email and action; `change` edits what Google will say about it. */
  integrityToken(email: string, action: HumanAction, change?: (payload: Payload) => void): string;
  /** The next decode answers with this status instead. */
  failDecode(status: number): void;
  /** Requests received, by path. */
  hits: Record<string, number>;
  close(): Promise<void>;
}

interface Payload {
  requestDetails: { requestPackageName: string; requestHash: string; timestampMillis: string };
  appIntegrity: { appRecognitionVerdict: string; packageName?: string; certificateSha256Digest?: string[]; versionCode?: string };
  deviceIntegrity: { deviceRecognitionVerdict?: string[] };
  accountDetails: { appLicensingVerdict: string };
}

export async function startFakeGoogle(): Promise<FakeGoogle> {
  const google = await generateKeyPair("RS256", { extractable: true });
  const other = await generateKeyPair("RS256");
  const account = await generateKeyPair("RS256", { extractable: true });
  const jwk = { ...(await exportJWK(google.publicKey)), kid: "g1", alg: "RS256", use: "sig" };
  const payloads = new Map<string, Payload>();
  const hits: Record<string, number> = {};
  let failing: number | undefined;
  let n = 0;

  const server: Server = createServer((req, res) => {
    const chunks: Buffer[] = [];
    req.on("data", (c: Buffer) => chunks.push(c));
    req.on("end", () => {
      void (async () => {
        const path = new URL(req.url ?? "/", "http://fake").pathname;
        const body = Buffer.concat(chunks).toString();
        const answer = (status: number, value: unknown) => res.writeHead(status, { "content-type": "application/json" }).end(JSON.stringify(value));
        hits[path] = (hits[path] ?? 0) + 1;
        if (path === "/jwks") return answer(200, { keys: [jwk] });
        if (path === "/token") {
          const form = new URLSearchParams(body);
          const ok = await jwtVerify(form.get("assertion") ?? "", account.publicKey, { issuer: ACCOUNT, audience: "https://oauth2.googleapis.com/token", algorithms: ["RS256"] }).then(
            (v) => v.payload["scope"] === "https://www.googleapis.com/auth/playintegrity" && v.protectedHeader.kid === "sa1",
            () => false,
          );
          if (!ok || form.get("grant_type") !== "urn:ietf:params:oauth:grant-type:jwt-bearer") return answer(400, { error: "invalid_grant" });
          return answer(200, { access_token: "fake-access", expires_in: 3599, token_type: "Bearer" });
        }
        if (path === `/v1/${PACKAGE}:decodeIntegrityToken`) {
          if (req.headers.authorization !== "Bearer fake-access") return answer(401, { error: { status: "UNAUTHENTICATED" } });
          if (failing) {
            const status = failing;
            failing = undefined;
            return answer(status, { error: { code: status } });
          }
          const token = (JSON.parse(body) as { integrity_token: string }).integrity_token;
          const payload = payloads.get(token);
          if (!payload) return answer(400, { error: { status: "INVALID_ARGUMENT" } });
          // Google clears the verdicts of a token it is asked to decode again (its automatic replay protection).
          payloads.set(token, { ...payload, appIntegrity: { appRecognitionVerdict: "UNEVALUATED" }, deviceIntegrity: {}, accountDetails: { appLicensingVerdict: "UNEVALUATED" } });
          return answer(200, { tokenPayloadExternal: payload });
        }
        answer(404, {});
      })();
    });
  });
  await new Promise<void>((r) => server.listen(0, "127.0.0.1", r));
  const url = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;

  return {
    url,
    jwksUrl: `${url}/jwks`,
    tokenUrl: `${url}/token`,
    integritySecret: JSON.stringify({
      package_name: PACKAGE,
      service_account: { type: "service_account", project_id: "skilient-test", private_key_id: "sa1", private_key: await exportPKCS8(account.privateKey), client_email: ACCOUNT },
    }),
    async idToken(claims, nonce, options = {}) {
      const claim = options.nonceClaim === undefined ? sha256(nonce) : options.nonceClaim;
      const key: CryptoKey = options.key === "other" ? other.privateKey : google.privateKey;
      return new SignJWT({ azp: "app-android-client.apps.test", email_verified: true, ...claims, ...(claim === null ? {} : { nonce: claim }) })
        .setProtectedHeader({ alg: "RS256", kid: "g1" })
        .setIssuer(options.issuer ?? "https://accounts.google.com")
        .setAudience(options.audience ?? APP_CLIENT_ID)
        .setIssuedAt()
        .setExpirationTime(options.expires ?? "1h")
        .sign(key);
    },
    integrityToken(email, action, change) {
      const payload: Payload = {
        requestDetails: { requestPackageName: PACKAGE, requestHash: integrityHash(email, action), timestampMillis: String(Date.now()) },
        appIntegrity: { appRecognitionVerdict: "PLAY_RECOGNIZED", packageName: PACKAGE, certificateSha256Digest: ["6a6a1474b5cbbb2b1aa57e0bc3"], versionCode: "42" },
        deviceIntegrity: { deviceRecognitionVerdict: ["MEETS_DEVICE_INTEGRITY"] },
        accountDetails: { appLicensingVerdict: "LICENSED" },
      };
      change?.(payload);
      const token = `integrity-${++n}`;
      payloads.set(token, payload);
      return `pi1:${token}`;
    },
    failDecode(status) {
      failing = status;
    },
    hits,
    close: () => new Promise((r) => server.close(() => r())),
  };
}
