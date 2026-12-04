/**
 * Cutover import tests for credentials (W14): signing_keys, cv_records, record_entries, and
 * credentials.codes population, verified via credentials' own verifyCv, verifyEntry, and publicKeys reads.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { cvEnvelopeOf, generateSigningKey, newCode, recordEnvelopeOf, sign } from "../../src/signing/sign";
import { publicKeys, verifyCv } from "../../src/store/cv";
import { importOwned } from "../../src/store/import";
import { verifyEntry } from "../../src/store/record";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const USER = "8d000000-0000-4000-8000-000000000001";
const SRC = "8d000000-0000-4000-8000-000000000002";

describe("cutover import into credentials", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("credentials", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports signing_keys, cv_records, record_entries, populates credentials.codes, and verifies both codes", async () => {
    const key = generateSigningKey(new Date("2026-11-10T00:00:00Z"));
    const cvCode = newCode();
    const recCode = newCode();
    const issuedAt = "2026-11-15T12:00:00Z";
    const expiresAt = "2027-11-15T12:00:00Z";
    const snapshot = { full_name: "Test Student", skills: [] };
    const cvSig = sign(cvEnvelopeOf({ code: cvCode, key_id: key.keyId, issued_at: issuedAt, expires_at: expiresAt, snapshot }), key.privateKey);
    const payload = { title: "Built Project" };
    const recSig = sign(recordEnvelopeOf({ code: recCode, key_id: key.keyId, signed_at: issuedAt, payload }), key.privateKey);

    const report = await importOwned(sql, {
      signing_keys: [{ key_id: key.keyId, public_key: key.publicKey, created_at: "2026-11-10T00:00:00Z" }],
      cv_records: [
        {
          id: "8d000000-0000-4000-8000-000000000010",
          user_id: USER,
          version: 1,
          code: cvCode,
          key_id: key.keyId,
          snapshot,
          content_hash: cvSig.hash,
          snapshot_hash: cvSig.hash,
          signature: cvSig.signature,
          source: "first",
          issued_at: issuedAt,
          expires_at: expiresAt,
        },
      ],
      record_entries: [
        {
          id: "8d000000-0000-4000-8000-000000000011",
          user_id: USER,
          kind: "venture_completed",
          title: "Built Project",
          issuer_type: "skilient",
          issuer_name: "Skilient",
          source: "venture",
          source_id: SRC,
          occurred_on: "2026-11-14",
          payload,
          code: recCode,
          key_id: key.keyId,
          envelope_hash: recSig.hash,
          signature: recSig.signature,
          signed_at: issuedAt,
          status: "sealed",
        },
      ],
    });
    expect(report.signing_keys).toBe(1);
    expect(report.cv_records).toBe(1);
    expect(report.record_entries).toBe(1);
    expect(report.codes).toBe(2);

    // Codes index holds both kinds and store verify functions resolve them cleanly.
    const codeRows = await sql<{ code: string; kind: string }[]>`select code, kind from credentials.codes order by kind`;
    expect(codeRows).toEqual([
      { code: cvCode, kind: "cv" },
      { code: recCode, kind: "record" },
    ]);

    const cvFound = await verifyCv(sql, cvCode, null);
    expect(cvFound).toHaveLength(1);
    expect(cvFound[0]?.["code"]).toBe(cvCode);

    const recFound = await verifyEntry(sql, recCode);
    expect(recFound?.["code"]).toBe(recCode);

    const keysJson = JSON.parse(await publicKeys(sql)) as { keys: { key_id: string }[] };
    expect(keysJson.keys.some((k) => k.key_id === key.keyId)).toBe(true);
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { cv_settings: [{ user_id: USER, bad_setting: 1 }] }),
    ).rejects.toThrow(/strict import refused credentials\.cv_settings: unrecognized column\(s\): bad_setting/);
  });
});
