/**
 * Cutover import tests for market (W14): organizations, org_members, api_webhooks sealing plaintext secrets
 * under market-webhook-key (verified via openSecret), recruiter_prefs, and university_owners.
 */
import { randomBytes } from "node:crypto";
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { openSecret } from "../../src/domain/webhooks";
import { apiSettings } from "../../src/store/api";
import { importOwned } from "../../src/store/import";
import { myOrg } from "../../src/store/orgs";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const USER = "8e000000-0000-4000-8000-000000000001";
const ORG = "8e000000-0000-4000-8000-000000000010";
const HOOK = "8e000000-0000-4000-8000-000000000011";
const UNI = "8e000000-0000-4000-8000-000000000012";

describe("cutover import into market", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("market", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports orgs, seals api_webhooks secrets under market-webhook-key, and reads back via store", async () => {
    const webhookKey = randomBytes(32);
    const plainSecret = "whsec_market_import_plaintext_secret_32b";

    const report = await importOwned(
      sql,
      {
        organizations: [
          {
            id: ORG,
            slug: "cutover-org",
            name: "Cutover Org",
            domain: "cutover-org.pk",
            website: "https://cutover-org.pk",
            industry: "software",
            size: "11-50",
            city: "Lahore",
            signer_role: "CTO",
            status: "verified",
            created_by: USER,
          },
        ],
        org_members: [{ org_id: ORG, user_id: USER, role: "admin" }],
        api_webhooks: [
          {
            id: HOOK,
            org_id: ORG,
            url: "https://hooks.cutover-org.pk/events",
            secret: plainSecret,
            events: ["application.created"],
            created_by: USER,
          },
        ],
        recruiter_prefs: [{ user_id: USER, availability: ["internship"], city: "Lahore", remote_ok: true }],
        university_owners: [{ university_id: UNI, owner_id: USER, claimed_at: "2026-11-01T00:00:00Z" }],
      },
      { webhookKey },
    );
    expect(report.organizations).toBe(1);
    expect(report.api_webhooks).toBe(1);
    expect(report.recruiter_prefs).toBe(1);
    expect(report.university_owners).toBe(1);

    const org = await myOrg(sql, USER);
    expect(org?.["name"]).toBe("Cutover Org");

    const api = await apiSettings(sql, ORG);
    expect((api["webhooks"] as unknown[]).length).toBe(1);

    // Sealed webhook secret opens cleanly with market-webhook-key to the exact plaintext secret.
    const [wh] = await sql<{ secret_sealed: Uint8Array }[]>`select secret_sealed from market.api_webhooks where id = ${HOOK}`;
    expect(wh?.secret_sealed).toBeDefined();
    expect(openSecret(webhookKey, wh!.secret_sealed, HOOK)).toBe(plainSecret);
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { recruiter_prefs: [{ user_id: USER, unknown_pref: "x" }] }),
    ).rejects.toThrow(/strict import refused market\.recruiter_prefs: unrecognized column\(s\): unknown_pref/);
  });
});
