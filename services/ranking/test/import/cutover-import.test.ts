/**
 * Cutover import tests for ranking (W14): ranking_scores, ranking_snapshots, exam_periods,
 * anti_gaming_flags, and member/formula copies, read back via ranking's own tiersFor and myScore reads.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { myScore, tiersFor } from "../../src/store/boards";
import { importCopies, importOwned } from "../../src/store/import";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const UNI = "92000000-0000-4000-8000-000000000001";
const U1 = "92000000-0000-4000-8000-000000000002";

describe("cutover import into ranking", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("ranking", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports ranking_scores and member copies and reads back via tiersFor and myScore", async () => {
    await importCopies(sql, {
      members: [
        {
          user_id: U1,
          role: "student",
          university_id: UNI,
          graduation_year: 2027,
          status: "active",
          onboarding_complete: true,
          leaderboard_opt_out: false,
        },
      ],
    });

    const report = await importOwned(sql, {
      ranking_scores: [
        {
          user_id: U1,
          formula_version: 1,
          components: { work: 150, skills: 120 },
          proof: 380,
          momentum: 40.5,
          adjustments: 0,
          total: 420.5,
          ranked: true,
          tier: "flare",
          computed_at: "2026-11-20T03:00:00Z",
          published_at: "2026-11-20T03:05:00Z",
        },
      ],
      ranking_snapshots: [
        {
          user_id: U1,
          week: "2026-11-16",
          formula_version: 1,
          components: { work: 150, skills: 120 },
          total: 420.5,
          ranked: true,
          tier: "flare",
        },
      ],
    });
    expect(report.ranking_scores).toBe(1);
    expect(report.ranking_snapshots).toBe(1);

    const tiers = await tiersFor(sql, U1, [U1]);
    expect(tiers).toEqual([{ user_id: U1, tier: "flare" }]);

    const score = (await myScore(sql, U1)) as Record<string, unknown>;
    expect(score["tier"]).toBe("flare");
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { ranking_runs: [{ id: "92000000-0000-4000-8000-000000000099", job_run_id: 1 }] }),
    ).rejects.toThrow(/strict import refused ranking\.ranking_runs: unrecognized column\(s\): job_run_id/);
  });
});
