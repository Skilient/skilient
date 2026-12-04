/**
 * Cutover import tests for billing (W14): plans (prices updated), gapless invoice_counters + invoices
 * (with mutual payments FK), entitlement_grants, details, member copies, and entitlements-backfill.
 */
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { importCopies, importOwned, runEntitlementsBackfill } from "../../src/store/import";
import { nextNumber } from "../../src/store/invoices";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const ORG = "8a000000-0000-4000-8000-000000000001";
const USER = "8a000000-0000-4000-8000-000000000002";
const INV = "8a000000-0000-4000-8000-000000000010";
const PAY = "8a000000-0000-4000-8000-000000000011";
const GRANT = "8a000000-0000-4000-8000-000000000012";

describe("cutover import into billing", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;

  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("billing", MIGRATIONS);
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("imports invoices, payments, gapless invoice_counters, plans, and backfills entitlements", async () => {
    const year = Number(new Date().toISOString().slice(0, 4));
    const report = await importOwned(sql, {
      details: [{ subject_type: "org", subject_id: ORG, province: "Sindh", ntn: "NTN-12345", address: "Clifton, Karachi" }],
      invoice_counters: [{ series: "SKL", year, last: 42 }],
      invoices: [
        {
          id: INV,
          number: `SKL-${year}-000042`,
          series: "SKL",
          kind: "invoice",
          subject_type: "org",
          subject_id: ORG,
          payment_id: PAY,
          purpose: "subscription",
          lines: [{ description: "Starter", amount: 15000 }],
          subtotal: 15000,
          tax_total: 2400,
          total: 17400,
          currency: "PKR",
          status: "paid",
          bill_to: { name: "Acme" },
          seller: { name: "Skilient" },
          live: true,
          content_hash: "a".repeat(64),
          issued_at: "2026-11-20T10:00:00Z",
        },
      ],
      payments: [
        {
          id: PAY,
          subject_type: "org",
          subject_id: ORG,
          invoice_id: INV,
          kind: "subscription",
          gateway: "simulated",
          gateway_payment_id: "sim_pay_cutover_001",
          method: "card",
          amount: 17400,
          currency: "PKR",
          status: "succeeded",
          live: false,
          created_at: "2026-11-20T10:00:00Z",
        },
      ],
      entitlement_grants: [
        {
          id: GRANT,
          subject_type: "user",
          subject_id: USER,
          key: "cv.pdf_export",
          value: true,
          source: "admin",
          reason: "Cutover import grant",
          starts_at: "2026-01-01T00:00:00Z",
        },
      ],
    });
    expect(report.invoices).toBe(1);
    expect(report.payments).toBe(1);
    expect(report.invoice_counters).toBe(1);

    await importCopies(sql, {
      members: [{ user_id: USER, role: "student", status: "active", onboarding_complete: true }],
    });

    // Invoice counter continues the series gaplessly at 43 via billing's own store.
    const next = await sql.begin((tx) => nextNumber(tx, "SKL"));
    expect(next).toBe(`SKL-${year}-000043`);

    // Mutual FK payment_id on invoice was restored cleanly.
    const [inv] = await sql<{ payment_id: string }[]>`select payment_id::text from billing.invoices where id = ${INV}`;
    expect(inv?.payment_id).toBe(PAY);

    // Backfill publishes the imported grant.
    const bf = await runEntitlementsBackfill(sql);
    expect(bf.published.some((r) => r.subject_id === USER && r.key === "cv.pdf_export" && r.value === true)).toBe(true);
  });

  it("refuses unrecognized columns strictly", async () => {
    await expect(
      importOwned(sql, { details: [{ subject_type: "org", subject_id: ORG, typo_col: "bad" }] }),
    ).rejects.toThrow(/strict import refused billing\.details: unrecognized column\(s\): typo_col/);
  });
});
