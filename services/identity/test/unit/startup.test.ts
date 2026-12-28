/** What identity needs to start: production's rule for Google's secret, and what a preview may leave out. */
import { randomBytes } from "node:crypto";
import { createLogger, type ServiceDeps } from "@skilient/platform";
import { afterEach, beforeAll, describe, expect, it, vi } from "vitest";
import identity from "../../src/index";
import { generateSigningKey } from "../../src/keys";
import { startFakeGoogle } from "../fake-google";

describe("identity's start", () => {
  let base: Record<string, string>;
  let integritySecret = "";
  beforeAll(async () => {
    base = { "identity-signing-key-k1": await generateSigningKey(), "identity-refresh-pepper": "pepper", "identity-totp-key": randomBytes(32).toString("base64url") };
    const google = await startFakeGoogle();
    integritySecret = google.integritySecret;
    await google.close();
  });
  afterEach(() => vi.unstubAllEnvs());

  /** Starts identity in this environment with these secrets; returns the reasons it logged. */
  async function start(environment: string | undefined, secrets: Record<string, string> = {}): Promise<unknown[]> {
    vi.stubEnv("SKILIENT_ENV", environment);
    vi.stubEnv("IDENTITY_SIGNING_KIDS", "k1");
    vi.stubEnv("IDENTITY_JOBS", "off");
    vi.stubEnv("IDENTITY_MAILER", "mailpit");
    vi.stubEnv("GOOGLE_CLIENT_ID", "client.apps.test");
    const all = { ...base, ...secrets };
    const lines: Record<string, unknown>[] = [];
    await identity.create({
      database: () => ({}),
      logger: createLogger({ write: (l) => lines.push(JSON.parse(l) as Record<string, unknown>) }),
      secrets: { get: (name: string) => (all[name] ? Promise.resolve(all[name]) : Promise.reject(new Error(`secret ${name} is not set`))) },
      http: { get: () => undefined },
    } as unknown as ServiceDeps);
    return lines.map((l) => [l["msg"], l["error_code"]]);
  }

  it("needs Google's client secret in production, named or not, as before", async () => {
    await expect(start("production")).rejects.toThrow(/google-oauth-client-secret/);
    await expect(start(undefined)).rejects.toThrow(/google-oauth-client-secret/);
    expect(await start("production", { "google-oauth-client-secret": "s" })).toEqual([]);
  });

  it("starts in a preview that holds only the public client id", async () => {
    expect(await start("preview")).toEqual([["google.code_flow_off", "secret_missing"]]);
  });

  it("starts with Play Integrity off when its secret is a placeholder, and on when it is whole", async () => {
    const google = { "google-oauth-client-secret": "s" };
    expect(await start("production", { ...google, "identity-play-integrity": "placeholder" })).toEqual([["integrity.off", "secret_invalid"]]);
    expect(await start("production", { ...google, "identity-play-integrity": integritySecret })).toEqual([]);
  });
});
