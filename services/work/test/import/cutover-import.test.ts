/**
 * Cutover import tests for work (W14): ventures, venture_members, applications, application_messages
 * (with bigint identity ID & renamed application_id), out-of-order self-ref contributions (corrects_id),
 * and member copies read back via work's own ventureTitles and ventureCards store helpers.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { importCopies, importOwned } from "../../src/store/import";
import { ventureCards, ventureTitles } from "../../src/store/reads";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const UNI = "94000000-0000-4000-8000-000000000001";
const U1 = "94000000-0000-4000-8000-000000000002";
const U2 = "94000000-0000-4000-8000-000000000003";
const VENTURE = "94000000-0000-4000-8000-000000000010";
const APP = "94000000-0000-4000-8000-000000000011";
const C1 = "94000000-0000-4000-8000-000000000012";
const C2 = "94000000-0000-4000-8000-000000000013";

describe("cutover import into work", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("work", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports ventures, applications, application_messages, and self-ref contributions and reads via store", async () => {
    await importCopies(sql, {
      members: [
        { user_id: U1, role: "student", university_id: UNI, visibility: "global", status: "active", onboarding_complete: true },
        { user_id: U2, role: "student", university_id: UNI, visibility: "global", status: "active", onboarding_complete: true },
      ],
    });

    const report = await importOwned(sql, {
      ventures: [
        {
          id: VENTURE,
          type: "project",
          owner_id: U1,
          university_id: UNI,
          title: "Cutover Venture",
          description: "Venture imported during W14 cutover test.",
          status: "in_progress",
          visibility: "public",
        },
      ],
      venture_members: [{ venture_id: VENTURE, user_id: U1, team_role: "lead" }],
      applications: [{ id: APP, venture_id: VENTURE, candidate_id: U2, owner_id: U1, status: "accepted", message: "Count me in" }],
      application_messages: [{ id: 501, application_id: APP, sender_id: U2, body: "Ready to start" }],
      // Correction placed BEFORE original contribution to verify self-ref ordering.
      contributions: [
        { id: C2, venture_id: VENTURE, user_id: U1, kind: "code", source: "manual", description: "Corrected entry", corrects_id: C1 },
        { id: C1, venture_id: VENTURE, user_id: U1, kind: "code", source: "manual", description: "Original entry", corrects_id: null },
      ],
    });
    expect(report.ventures).toBe(1);
    expect(report.application_messages).toBe(1);
    expect(report.contributions).toBe(2);

    const titles = await ventureTitles(sql, [VENTURE]);
    expect(titles).toEqual([{ venture_id: VENTURE, title: "Cutover Venture" }]);

    const cards = await ventureCards(sql, U1, [VENTURE]);
    expect(cards).toHaveLength(1);
    expect(cards[0]?.title).toBe("Cutover Venture");
  });

  it("refuses unrecognized columns strictly (e.g. unrenamed thread_id or dropped idea_id)", async () => {
    await expect(
      importOwned(sql, { application_messages: [{ id: 502, thread_id: APP, sender_id: U2, body: "bad" }] }),
    ).rejects.toThrow(/strict import refused work\.application_messages: unrecognized column\(s\): thread_id/);
  });
});
