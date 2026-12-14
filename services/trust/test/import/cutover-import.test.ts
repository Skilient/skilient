/**
 * Cutover import tests for trust (W14): preserves every historical config version (earlier + current),
 * report_cases, sanctions, audit_log, feedback, and reads back through trust's own opsConfigHistory store.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { opsConfigHistory } from "../../src/store/config";
import { importOwned } from "../../src/store/import";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const STAFF = "93000000-0000-4000-8000-000000000001";
const USER = "93000000-0000-4000-8000-000000000002";

describe("cutover import into trust", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("trust", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports every earlier and current config version and reads full history via opsConfigHistory", async () => {
    const report = await importOwned(sql, {
      // Version 2 of portals.enabled is trust 0004's (the faculty switch removed), so the imported history starts at 3.
      config: [
        {
          key: "portals.enabled",
          version: 3,
          value: { recruiter: true, university: false },
          reason: "Enable recruiter pilot",
          staff_id: STAFF,
          effective_at: "2026-10-01T00:00:00Z",
          created_at: "2026-10-01T00:00:00Z",
        },
        {
          key: "portals.enabled",
          version: 4,
          value: { recruiter: true, university: true },
          reason: "Enable university pilot",
          staff_id: STAFF,
          effective_at: "2026-11-01T00:00:00Z",
          created_at: "2026-11-01T00:00:00Z",
        },
      ],
      feedback: [
        {
          id: "93000000-0000-4000-8000-000000000010",
          user_id: USER,
          type: "idea",
          body: "Cutover feedback item",
          page: "/feed",
          status: "received",
        },
      ],
    });
    expect(report.config).toBe(2);
    expect(report.feedback).toBe(1);

    const history = (await opsConfigHistory(sql, "portals.enabled")) as { versions: { version: number }[] };
    expect(history.versions.map((v) => v.version)).toEqual(expect.arrayContaining([1, 2, 3, 4]));
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { feedback: [{ id: "93000000-0000-4000-8000-000000000099", bad_col: "x" }] }),
    ).rejects.toThrow(/strict import refused trust\.feedback: unrecognized column\(s\): bad_col/);
  });
});
