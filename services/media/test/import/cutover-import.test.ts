/**
 * Cutover import tests for media (W14): imports storage objects across public, private, and receipt buckets
 * into media.files (status = 'stored') and reads usage back through media's own storageUsage store helper.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { storageUsage } from "../../src/store/files";
import { importFiles } from "../../src/store/import";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const U1 = "8f000000-0000-4000-8000-000000000001";
const U2 = "8f000000-0000-4000-8000-000000000002";
const U3 = "8f000000-0000-4000-8000-000000000003";

describe("cutover import into media", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("media", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports synced storage files as stored rows and reports them in storageUsage", async () => {
    const res = await importFiles(sql, [
      { bucket: "avatars", path: `${U1}/${U2}.webp`, owner_id: U1, mime: "image/webp", bytes: 4096 },
      { bucket: "cv-exports", path: `${U1}/${U3}.pdf`, owner_id: U1, mime: "application/pdf", bytes: 12000 },
      { bucket: "event-receipts", path: `${U1}/${U2}/${U3}.webp`, owner_id: U1, mime: "image/webp", bytes: 2048 },
      { bucket: "unknown-bucket", path: `${U1}/${U2}.webp`, owner_id: U1, mime: "image/webp", bytes: 10 },
    ]);
    expect(res).toEqual({ imported: 3, skipped: 1 });

    const usage = await storageUsage(sql);
    const byBucket = new Map(usage.map((u) => [u.bucket, u]));
    expect(byBucket.get("avatars")).toEqual({ bucket: "avatars", objects: 1, bytes: 4096 });
    expect(byBucket.get("cv-exports")).toEqual({ bucket: "cv-exports", objects: 1, bytes: 12000 });
    expect(byBucket.get("event-receipts")).toEqual({ bucket: "event-receipts", objects: 1, bytes: 2048 });
  });
});
