/**
 * Cutover import tests for messaging (W14): threads, members, out-of-order self-ref replied messages,
 * pins, and profile copies, read back via messaging's own myThreads, threadMessages, and threadPins reads.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { importCopies, importOwned } from "../../src/store/import";
import { threadMessages, threadPins } from "../../src/store/messages";
import { myThreads } from "../../src/store/threads";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const U1 = "90000000-0000-4000-8000-000000000001";
const U2 = "90000000-0000-4000-8000-000000000002";
const THREAD = "90000000-0000-4000-8000-000000000010";
const M1 = "90000000-0000-4000-8000-000000000011";
const M2 = "90000000-0000-4000-8000-000000000012";

describe("cutover import into messaging", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("messaging", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports threads, members, out-of-order reply messages, and pins, and reads back via store", async () => {
    await importCopies(sql, {
      profiles: [
        { user_id: U1, visibility: "global", read_receipts: true, status: "active" },
        { user_id: U2, visibility: "global", read_receipts: true, status: "active" },
      ],
    });

    const report = await importOwned(sql, {
      threads: [{ id: THREAD, type: "dm", dm_key: `${U1}:${U2}`, last_message_at: "2026-11-20T10:01:00Z" }],
      members: [
        { thread_id: THREAD, user_id: U1 },
        { thread_id: THREAD, user_id: U2 },
      ],
      // Reply before root message to verify topological self-ref ordering.
      messages: [
        { id: M2, thread_id: THREAD, sender_id: U2, body: "Reply message", reply_to_id: M1, created_at: "2026-11-20T10:01:00Z" },
        { id: M1, thread_id: THREAD, sender_id: U1, body: "First message", reply_to_id: null, created_at: "2026-11-20T10:00:00Z" },
      ],
      pins: [{ message_id: M1, thread_id: THREAD, pinned_by: U1 }],
    });
    expect(report.threads).toBe(1);
    expect(report.messages).toBe(2);
    expect(report.pins).toBe(1);

    const threads = await myThreads(sql, U1);
    expect(threads.map((t) => t.id)).toContain(THREAD);

    const msgs = await threadMessages(sql, U1, THREAD, null, 20);
    expect(msgs.map((m) => m.id)).toEqual(expect.arrayContaining([M1, M2]));

    const pins = await threadPins(sql, U1, THREAD);
    expect(pins.map((p) => p.message_id)).toEqual([M1]);
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { threads: [{ id: THREAD, fair_id: "should-be-dropped" }] }),
    ).rejects.toThrow(/strict import refused messaging\.threads: unrecognized column\(s\): fair_id/);
  });
});
