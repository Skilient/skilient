/**
 * Cutover import tests for content (W14): posts, self-referential parent/child post_comments,
 * and member copies read back through content's own cardRows and postComments store helpers.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { cardRows } from "../../src/store/cards";
import { postComments } from "../../src/store/comments";
import { importCopies, importOwned } from "../../src/store/import";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const UNI = "8c000000-0000-4000-8000-000000000001";
const USER = "8c000000-0000-4000-8000-000000000002";
const POST = "8c000000-0000-4000-8000-000000000010";
const C1 = "8c000000-0000-4000-8000-000000000011";
const C2 = "8c000000-0000-4000-8000-000000000012";

describe("cutover import into content", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("content", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports posts and out-of-order parent/child comments and reads back through content store", async () => {
    await importCopies(sql, {
      members: [
        {
          user_id: USER,
          role: "student",
          university_id: UNI,
          visibility: "global",
          status: "active",
          onboarding_complete: true,
        },
      ],
    });

    const report = await importOwned(sql, {
      posts: [{ id: POST, author_id: USER, university_id: UNI, audience: "global", type: "general", body: "Imported post body" }],
      // Child passed BEFORE parent to prove topological self-ref ordering.
      post_comments: [
        { id: C2, post_id: POST, parent_id: C1, author_id: USER, body: "Child reply" },
        { id: C1, post_id: POST, parent_id: null, author_id: USER, body: "Parent comment" },
      ],
    });
    expect(report.posts).toBe(1);
    expect(report.post_comments).toBe(2);

    const rows = await cardRows(sql, USER, [POST]);
    expect(rows).toHaveLength(1);
    expect(rows[0]?.body).toBe("Imported post body");

    const comments = await postComments(sql, USER, POST);
    expect(comments.map((c) => c.id)).toEqual(expect.arrayContaining([C1, C2]));
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { posts: [{ id: POST, bad_col: true }] }),
    ).rejects.toThrow(/strict import refused content\.posts: unrecognized column\(s\): bad_col/);
  });
});
