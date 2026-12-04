/**
 * Cutover import tests for community (W14): societies, events, event_payments (case_id -> disputed_at),
 * event_secrets sealed under community-ticket-key and verified via openSecret, plus member copies.
 */
import { randomBytes } from "node:crypto";
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { openSecret } from "../../src/domain/ticket";
import { importCopies, importOwned } from "../../src/store/import";
import { card } from "../../src/store/societies";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const UNI = "8b000000-0000-4000-8000-000000000001";
const USER = "8b000000-0000-4000-8000-000000000002";
const SOC = "8b000000-0000-4000-8000-000000000010";
const EVT = "8b000000-0000-4000-8000-000000000011";

describe("cutover import into community", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("community", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports societies, events, seals event secrets under community-ticket-key, and reads back via store", async () => {
    const ticketKey = randomBytes(32);
    const rawSecret = randomBytes(32);

    const report = await importOwned(
      sql,
      {
        societies: [
          {
            id: SOC,
            university_id: UNI,
            slug: "cutover-tech-soc",
            name: "Cutover Tech Society",
            name_key: "cutover tech society",
            category: "technology",
            about: "Society imported during the W14 cutover test suite.",
            status: "verified",
            created_by: USER,
          },
        ],
        society_members: [{ society_id: SOC, user_id: USER, role: "president" }],
        events: [
          {
            id: EVT,
            university_id: UNI,
            society_id: SOC,
            created_by: USER,
            type: "workshop",
            scope: "university",
            title: "Cutover Ticket Event",
            description: "Workshop verifying sealed ticket secrets.",
            location: "Hall 1",
            starts_at: "2026-12-20T10:00:00Z",
            ends_at: "2026-12-20T12:00:00Z",
            status: "published",
          },
        ],
      },
      { ticketKey, eventSecrets: [{ event_id: EVT, secret: rawSecret }] },
    );
    expect(report.societies).toBe(1);
    expect(report.events).toBe(1);
    expect(report.event_secrets).toBe(1);

    await importCopies(sql, {
      members: [{ user_id: USER, role: "student", university_id: UNI, status: "active", onboarding_complete: true }],
    });

    // Read back through community's own store.
    const socCard = await card(sql, SOC);
    expect(socCard["name"]).toBe("Cutover Tech Society");

    // Sealed ticket secret opens cleanly with community-ticket-key to the exact raw bytes.
    const [secRow] = await sql<{ sealed: Uint8Array }[]>`select sealed from community.event_secrets where event_id = ${EVT}`;
    expect(secRow?.sealed).toBeDefined();
    expect(openSecret(ticketKey, secRow!.sealed, EVT).equals(rawSecret)).toBe(true);
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { societies: [{ id: SOC, unknown_field: 123 }] }),
    ).rejects.toThrow(/strict import refused community\.societies: unrecognized column\(s\): unknown_field/);
  });
});
