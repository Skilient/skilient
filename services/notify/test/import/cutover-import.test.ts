/**
 * Cutover import tests for notify (W14): notifications, prefs, push_prefs, activity, email_sends,
 * and blocks copies, read back via notify's own myNotifications, unreadCount, and mySettings reads.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { myNotifications, mySettings, unreadCount } from "../../src/store/bell";
import { importCopies, importOwned } from "../../src/store/import";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const U1 = "91000000-0000-4000-8000-000000000001";
const U2 = "91000000-0000-4000-8000-000000000002";
const N1 = "91000000-0000-4000-8000-000000000010";

describe("cutover import into notify", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("notify", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports notifications, prefs, activity, and blocks, and reads back through notify store", async () => {
    const report = await importOwned(sql, {
      notifications: [
        { id: N1, user_id: U1, actor_id: U2, type: "friend_request", entity_type: "profile", entity_id: U2, data: {} },
      ],
      prefs: [{ user_id: U1, category: "comments", channel: "digest" }],
      activity: [{ user_id: U1, last_active_at: "2026-11-20T09:00:00Z" }],
    });
    expect(report.notifications).toBe(1);
    expect(report.prefs).toBe(1);
    expect(report.activity).toBe(1);

    const beforeBlock = await myNotifications(sql, U1, null, 20);
    expect(beforeBlock.map((n) => n["id"])).toEqual([N1]);
    expect(await unreadCount(sql, U1)).toBe(1);

    await importCopies(sql, { blocks: [{ blocker_id: U1, blocked_id: U2 }] });
    // After importing the block copy, notifications from the blocked actor are hidden.
    expect(await myNotifications(sql, U1, null, 20)).toEqual([]);

    const settings = await mySettings(sql, U1);
    expect(settings.find((s) => s.category === "comments")?.channel).toBe("digest");
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { email_sends: [{ id: N1, resend_id: "legacy-id" }] }),
    ).rejects.toThrow(/strict import refused notify\.email_sends: unrecognized column\(s\): resend_id/);
  });
});
