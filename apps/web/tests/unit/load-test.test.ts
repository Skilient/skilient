import { createPublicKey, verify as edVerify } from "node:crypto";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { createUserTokenVerifier, USER_TOKEN_AUDIENCE, USER_TOKEN_ISSUER } from "@skilient/platform";
import { describe, expect, it } from "vitest";
import {
  ARGON2ID_PARAMS,
  checkTarget,
  departmentHash,
  deterministicCredentialsSigningKey,
  deterministicRecordCode,
  dmKey,
  eventUuid,
  generateTestEd25519KeyPair,
  hashLoadPassword,
  loadEmail,
  loadUsername,
  mintLoadAccessToken,
  officerEmail,
  officerUsername,
  officerUuid,
  pairOf,
  sealEventTicketSecret,
  seeded,
  signRecordEnvelope,
  societyUuid,
  studentEmail,
  studentUuid,
  threadUuid,
  verifyLoadPassword,
} from "../../scripts/load/lib.mjs";
import { partnerOf, userEmail } from "../load/lib/users.js";
import { PROFILES, THRESHOLDS, thresholdsFor } from "../load/lib/thresholds.js";

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;

describe("load seeder helpers", () => {
  it("names accounts the way the k6 journeys address them", () => {
    expect(loadEmail(7, "nutech.edu.pk")).toBe("load-00007@nutech.edu.pk");
    expect(studentEmail(7, "nutech.edu.pk")).toBe("load-00007@nutech.edu.pk");
    expect(loadUsername(4321)).toBe("load_04321");
    expect(officerEmail(3, "nutech.edu.pk")).toBe("load-officer-03@nutech.edu.pk");
    expect(officerUsername(3)).toBe("load_officer_03");
    for (const n of [1, 2, 300, 4999, 5000]) {
      expect(userEmail(n, "nutech.edu.pk")).toBe(loadEmail(n, "nutech.edu.pk"));
    }
  });

  it("pairs every student with one partner, both ways, and never with themselves", () => {
    for (const users of [10, 61, 5000]) {
      for (let n = 1; n <= users; n++) {
        const p = pairOf(n, users);
        expect(p).not.toBe(n);
        expect(p).toBeGreaterThanOrEqual(1);
        expect(p).toBeLessThanOrEqual(users);
        expect(partnerOf(n, users)).toBe(p);
        if (users % 2 === 0) expect(pairOf(p, users)).toBe(n);
      }
    }
  });

  it("generates deterministic RFC 4122 v5 UUIDs and canonical DM keys", () => {
    expect(studentUuid(1)).toMatch(UUID_RE);
    expect(studentUuid(1)).toBe(studentUuid(1));
    expect(studentUuid(1)).not.toBe(studentUuid(2));
    expect(officerUuid(1)).toMatch(UUID_RE);
    expect(officerUuid(1)).not.toBe(studentUuid(1));
    expect(societyUuid(1)).toMatch(UUID_RE);
    expect(eventUuid(1)).toMatch(UUID_RE);

    // threadUuid is symmetric regardless of argument order for both numbers and UUIDs
    expect(threadUuid(1, 2501)).toBe(threadUuid(2501, 1));
    expect(threadUuid(studentUuid(1), studentUuid(2501))).toBe(threadUuid(studentUuid(2501), studentUuid(1)));
    expect(dmKey(studentUuid(1), studentUuid(2))).toBe(dmKey(studentUuid(2), studentUuid(1)));
    expect(departmentHash("Computer Science")).toMatch(/^[0-9a-f]{64}$/);
  });

  it("is deterministic for PRNG sequences", () => {
    const a = seeded(13);
    const b = seeded(13);
    expect([a(), a(), a()]).toEqual([b(), b(), b()]);
  });
});

describe("checkTarget safety guard", () => {
  it("allows preview + load on Azure preview Postgres", () => {
    expect(checkTarget({ env: "preview", dbName: "load" })).toBeNull();
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgresql://skiladmin:secret@skilprev-pg.postgres.database.azure.com:5432/load?sslmode=require",
      }),
    ).toBeNull();
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        host: "skilprev-pg.postgres.database.azure.com",
      }),
    ).toBeNull();
  });

  it("allows localhost/127.0.0.1 only when allowLocalTest is true", () => {
    const localUrl = "postgres://postgres:postgres@127.0.0.1:5432/load";
    expect(checkTarget({ env: "preview", dbName: "load", databaseUrl: localUrl })).toMatch(/allowLocalTest/);
    expect(checkTarget({ env: "preview", dbName: "load", databaseUrl: "postgres://postgres:postgres@localhost:5432/load" })).toMatch(
      /allowLocalTest/,
    );
    expect(checkTarget({ env: "preview", dbName: "load", databaseUrl: localUrl, allowLocalTest: true })).toBeNull();
    expect(checkTarget({ env: "preview", dbName: "load", host: "127.0.0.1", allowLocalTest: true })).toBeNull();
  });

  it("refuses missing env, non-preview env, main, skilient, skilient.com, skilient-rg, and prod hosts", () => {
    expect(checkTarget(undefined)).toMatch(/requires/);
    expect(checkTarget({ dbName: "load" })).toMatch(/SKILIENT_ENV/);
    expect(checkTarget({ env: "production", dbName: "load" })).toMatch(/preview/);
    expect(checkTarget({ env: "staging", dbName: "load" })).toMatch(/preview/);
    expect(checkTarget({ env: "preview" })).toMatch(/DB_NAME/);
    expect(checkTarget({ env: "preview", dbName: "main" })).toMatch(/staging|main/);
    expect(checkTarget({ env: "preview", dbName: "skilient" })).toMatch(/production|skilient/);
    expect(checkTarget({ env: "preview", dbName: "pr_42" })).toMatch(/load/);

    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgres://u:p@skilprev-pg.postgres.database.azure.com:5432/skilient",
      }),
    ).toMatch(/skilient/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgres://u:p@skilprev-pg.postgres.database.azure.com:5432/main",
      }),
    ).toMatch(/main/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgres://u:p@skilient.com:5432/load",
      }),
    ).toMatch(/skilient\.com/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgres://u:p@db.skilient.com:5432/load",
      }),
    ).toMatch(/skilient\.com/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgres://u:p@skilient-pg.postgres.database.azure.com:5432/load",
      }),
    ).toMatch(/production/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "postgres://u:p@skilient-rg-pg.postgres.database.azure.com:5432/load",
      }),
    ).toMatch(/skilient-rg/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        resourceGroup: "skilient-rg",
      }),
    ).toMatch(/skilient-rg/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "https://skilprev-pg.postgres.database.azure.com/load",
      }),
    ).toMatch(/protocol/);
    expect(
      checkTarget({
        env: "preview",
        dbName: "load",
        databaseUrl: "not-a-url",
      }),
    ).toMatch(/valid URL/);
  });
});

describe("Ed25519 access-token minting", () => {
  it("mints tokens verified by @skilient/platform createUserTokenVerifier and node:crypto", async () => {
    const kp = generateTestEd25519KeyPair("load-k1");
    const uid = studentUuid(42);
    const email = studentEmail(42, "nutech.edu.pk");
    const verifier = createUserTokenVerifier({ keys: [kp.publicJwk] });

    // Supports JWK JSON string (Key Vault format), PEM, and base64 PKCS#8 DER
    for (const keyInput of [JSON.stringify(kp.privateJwk), kp.privatePem, kp.privateDerB64]) {
      const token = mintLoadAccessToken({
        userId: uid,
        email,
        kid: kp.kid,
        privateKeyPemOrB64: keyInput,
        ttlSeconds: 7200,
      });

      const [headerB64, payloadB64, sigB64] = token.split(".");
      const header = JSON.parse(Buffer.from(headerB64, "base64url").toString("utf8"));
      const payload = JSON.parse(Buffer.from(payloadB64, "base64url").toString("utf8"));

      expect(header).toEqual({ alg: "EdDSA", kid: "load-k1" });
      expect(payload.iss).toBe(USER_TOKEN_ISSUER);
      expect(payload.aud).toBe(USER_TOKEN_AUDIENCE);
      expect(payload.sub).toBe(uid);
      expect(payload.email).toBe(email);
      expect(payload.aal).toBe("aal1");
      expect(payload.tv).toBe(0);
      expect(payload.exp - payload.iat).toBe(7200);
      expect(payload.gate.onboarding_complete).toBe(true);
      expect(payload.gate.agreement_accepted).toBe(true);

      // Verify raw Ed25519 signature via node:crypto
      const pubObj = createPublicKey({ key: kp.publicJwk, format: "jwk" });
      const rawOk = edVerify(null, Buffer.from(`${headerB64}.${payloadB64}`, "utf8"), pubObj, Buffer.from(sigB64, "base64url"));
      expect(rawOk).toBe(true);

      // Verify end-to-end with @skilient/platform's production JWT verifier
      const verified = await verifier.verify(token);
      expect(verified).not.toBeNull();
      expect(verified?.id).toBe(uid);
      expect(verified?.aal).toBe("aal1");
      expect(verified?.tokenVersion).toBe(0);
    }

    // Tampered token or mismatched key must be rejected
    const otherKp = generateTestEd25519KeyPair("load-k1");
    const wrongVerifier = createUserTokenVerifier({ keys: [otherKp.publicJwk] });
    const tok = mintLoadAccessToken({ userId: uid, email, kid: kp.kid, privateKeyPemOrB64: kp.privatePem, ttlSeconds: 7200 });
    expect(await wrongVerifier.verify(tok)).toBeNull();
  });
});

describe("Argon2id password hashing & signing helpers", () => {
  it("hashes and verifies LOAD_PASSWORD with identity's exact OWASP Argon2id parameters", async () => {
    const hash = await hashLoadPassword("LoadTestPass#2026");
    expect(hash).toMatch(
      new RegExp(
        `^\\$argon2id\\$v=19\\$m=${ARGON2ID_PARAMS.memorySize},t=${ARGON2ID_PARAMS.iterations},p=${ARGON2ID_PARAMS.parallelism}\\$[A-Za-z0-9+/]+\\$[A-Za-z0-9+/]+$`,
      ),
    );
    expect(await verifyLoadPassword(hash, "LoadTestPass#2026")).toBe(true);
    expect(await verifyLoadPassword(hash, "wrong-password")).toBe(false);
  });

  it("produces valid Record signing envelopes and AES-256-GCM ticket secrets", () => {
    const code = deterministicRecordCode("student-1:event-1");
    expect(code).toMatch(/^[0-9ABCDEFGHJKMNPQRSTVWXYZ]{10}$/);

    const key = deterministicCredentialsSigningKey();
    expect(key.keyId).toMatch(/^cv-[0-9]{8}-[0-9a-f]{8}$/);
    expect(key.publicKey).toMatch(/^[A-Za-z0-9_-]{43}$/);
    const signed = signRecordEnvelope(
      { v: 1, type: "record_entry", code, key_id: key.keyId, issued_at: "2026-12-16T00:00:00Z", entry: { id: "x" } },
      key.privateKey,
    );
    expect(signed.hash).toMatch(/^[0-9a-f]{64}$/);
    expect(signed.signature).toMatch(/^[A-Za-z0-9_-]{86}$/);

    const sealed = sealEventTicketSecret(Buffer.alloc(32, 7), eventUuid(1));
    expect(sealed.length).toBe(1 + 12 + 16 + 32);
    expect(sealed[0]).toBe(1);
  });

  it("ships a schema-agnostic db-report.sql with W15 budgets and vCPU calculation", () => {
    const sql = readFileSync(resolve(import.meta.dirname, "../../scripts/load/db-report.sql"), "utf8");
    expect(sql).not.toContain("extensions.pg_stat_statements");
    expect(sql).not.toContain("public.%(");
    expect(sql).toContain("pg_stat_statements");
    expect(sql).toContain("pg_roles");
    expect(sql).toContain(":run_duration_ms");
    expect(sql).toContain(":peak_vus");
    expect(sql).toContain("0.008");
    expect(sql).toContain("max_connections");
  });
});

describe("k6 thresholds", () => {
  it("map every PRD 10 load-testable target", () => {
    const keys = Object.keys(THRESHOLDS).join(" ");
    for (const metric of [
      "http_req_failed",
      "checks",
      "page_data",
      "feed_first_page",
      "feed_next_page",
      "survey_saved",
      "chat_delivered",
      "search_results",
      "badge_update",
      "pdf_ready",
      "browser_web_vital_lcp",
      "browser_web_vital_inp",
      "browser_web_vital_cls",
      "openings_ready",
      "record_ready",
      "event_registered",
      "event_checked_in",
      "oversold",
    ]) {
      expect(keys).toContain(metric);
    }
    expect(THRESHOLDS.http_req_failed).toEqual(["rate<0.001"]);
    expect(THRESHOLDS.chat_delivered).toEqual(["p(95)<1000"]);
    expect(THRESHOLDS.search_results).toEqual(["p(95)<300"]);
    expect(THRESHOLDS.pdf_ready).toEqual(["p(95)<10000"]);
  });

  it("builds PRD 10 launch gates via thresholdsFor with vitals toggled", () => {
    const apiOnly = thresholdsFor({ profile: "prd", vitals: false, mode: "api" });
    expect(apiOnly.http_req_failed).toEqual(["rate<0.001"]);
    expect(apiOnly.checks).toEqual(["rate>0.999"]);
    expect(apiOnly.page_data).toEqual(["p(75)<600"]);
    expect(apiOnly.feed_first_page).toEqual(["p(75)<1500"]);
    expect(apiOnly.feed_next_page).toEqual(["p(75)<400"]);
    expect(apiOnly.survey_saved).toEqual(["p(75)<500"]);
    expect(apiOnly.chat_delivered).toEqual(["p(95)<1000"]);
    expect(apiOnly.search_results).toEqual(["p(95)<300"]);
    expect(apiOnly.badge_update).toEqual(["p(75)<2000"]);
    expect(apiOnly.event_registered).toEqual(["p(75)<500"]);
    expect(apiOnly.event_checked_in).toEqual(["p(75)<500"]);
    expect(apiOnly.oversold).toEqual(["count==0"]);
    expect(apiOnly.double_checkin).toEqual(["count==0"]);
    expect(apiOnly.pdf_ready).toBeUndefined();
    expect(apiOnly.browser_web_vital_lcp).toBeUndefined();
    expect(apiOnly.browser_web_vital_inp).toBeUndefined();
    expect(apiOnly.browser_web_vital_cls).toBeUndefined();

    const withVitals = thresholdsFor({ profile: "prd", vitals: true, mode: "api" });
    expect(withVitals.pdf_ready).toEqual(["p(95)<10000"]);
    expect(withVitals.browser_web_vital_lcp).toEqual(["p(75)<2500"]);
    expect(withVitals.browser_web_vital_inp).toEqual(["p(75)<200"]);
    expect(withVitals.browser_web_vital_cls).toEqual(["p(75)<0.1"]);
    expect(withVitals).toEqual(THRESHOLDS);
  });

  it("enforces W15 Azure server p95 budgets in strict profile", () => {
    const strictApi = thresholdsFor({ profile: "strict", vitals: false, mode: "api" });
    expect(strictApi.http_req_failed).toEqual(["rate<0.001"]);
    expect(strictApi.checks).toEqual(["rate>0.999"]);
    expect(strictApi.page_data).toEqual(["p(95)<250"]);
    expect(strictApi.feed_first_page).toEqual(["p(95)<120"]);
    expect(strictApi.feed_next_page).toEqual(["p(95)<60"]);
    expect(strictApi.survey_saved).toEqual(["p(95)<40"]);
    expect(strictApi.chat_delivered).toEqual(["p(95)<150"]);
    expect(strictApi.search_results).toEqual(["p(95)<80"]);
    expect(strictApi.badge_update).toEqual(["p(95)<500"]);
    expect(strictApi.event_checked_in).toEqual(["p(95)<60"]);
    expect(strictApi.oversold).toEqual(["count==0"]);
    expect(strictApi.double_checkin).toEqual(["count==0"]);
    expect(strictApi.pdf_ready).toBeUndefined();

    const strictVitals = thresholdsFor({ profile: "strict", vitals: true, mode: "api" });
    expect(strictVitals.pdf_ready).toEqual(["p(95)<10000"]);
    expect(strictVitals.browser_web_vital_lcp).toEqual(["p(75)<2500"]);
    expect(strictVitals.browser_web_vital_inp).toEqual(["p(75)<200"]);
    expect(strictVitals.browser_web_vital_cls).toEqual(["p(75)<0.1"]);

    expect(PROFILES.prd).toBeDefined();
    expect(PROFILES.strict).toBeDefined();
  });

  it("supports vitals-only mode, none profile, and rejects unknown profiles", () => {
    const vitalsOnly = thresholdsFor({ profile: "prd", vitals: true, mode: "vitals" });
    expect(Object.keys(vitalsOnly).sort()).toEqual([
      "browser_web_vital_cls",
      "browser_web_vital_inp",
      "browser_web_vital_lcp",
      "checks",
      "http_req_failed",
      "pdf_ready",
    ]);
    expect(thresholdsFor({ profile: "none" })).toEqual({});
    expect(() => thresholdsFor({ profile: "bogus" as never })).toThrow(/LOAD_THRESHOLDS/);
    expect(() => thresholdsFor({ profile: "prd", mode: "bogus" as never })).toThrow(/LOAD_MODE/);
  });
});
