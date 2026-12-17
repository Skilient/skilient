/**
 * Default-deny refusal tests for every billing table (prd.md, "Rules for the new code": no table without an owning
 * service, default-deny row-level security, and a refusal test). Another service's role can neither read nor write any
 * of them; billing's own role can. Ported from the stack's billing RLS refusals (pgTAP 44): there, every billing table
 * had row-level security on with no policy for `anon` or `authenticated` beyond reading plans and the registry, and
 * writes went through functions; here nobody but billing touches them. Documents and gateway events are append-only:
 * billing's role may not delete them, an issued invoice's content never changes, and the registry is read-only.
 */
import { mkdtempSync, readdirSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const SQL = readdirSync(MIGRATIONS)
  .filter((f) => f.endsWith(".sql"))
  .sort()
  .map((f) => readFileSync(join(MIGRATIONS, f), "utf8"))
  .join("\n");
const FIRST = Object.fromEntries([...SQL.matchAll(/create table billing\.([a-z_0-9]+) \(\n\s+"?([a-z_]+)"?/gi)].map((m) => [m[1]!, m[2]!]));
const TABLES = Object.keys(FIRST);

describe("billing tables refuse every other service", () => {
  let pg: TestDatabase;
  let billing: postgres.Sql;
  let market: postgres.Sql;
  beforeAll(async () => {
    pg = await startPostgres();
    billing = await pg.service("billing", MIGRATIONS);
    market = await pg.service("market", mkdtempSync(join(tmpdir(), "mig-")));
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("has every table under forced row-level security with one policy, for billing's role", async () => {
    expect(TABLES.length).toBe(26);
    const rows = await pg.admin<{ relname: string; rls: boolean; forced: boolean; policies: string[] }[]>`
      select c.relname, c.relrowsecurity as rls, c.relforcerowsecurity as forced,
             coalesce((select array_agg(array_to_string(p.roles::text[], ',')) from pg_policies p where p.schemaname = 'billing' and p.tablename = c.relname), '{}') as policies
        from pg_class c join pg_namespace n on n.oid = c.relnamespace
       where n.nspname = 'billing' and c.relkind = 'r' and c.relname <> '_migrations'`;
    expect(rows.map((r) => r.relname).sort()).toEqual([...TABLES].sort());
    for (const r of rows) expect([r.relname, r.rls, r.forced, r.policies]).toEqual([r.relname, true, true, ["svc_billing"]]);
  });

  it.each(TABLES)("%s: another service cannot read, write or delete", async (table) => {
    await expect(market.unsafe(`select * from billing.${table} limit 1`)).rejects.toThrow(/permission denied/);
    await expect(market.unsafe(`delete from billing.${table}`)).rejects.toThrow(/permission denied/);
    await expect(market.unsafe(`insert into billing.${table} default values`)).rejects.toThrow(/permission denied/);
    await expect(market.unsafe(`update billing.${table} set ${FIRST[table]!} = null`)).rejects.toThrow(/permission denied/);
  });

  it("billing's own role reads its tables", async () => {
    for (const table of TABLES) await expect(billing.unsafe(`select count(*) from billing.${table}`)).resolves.toBeDefined();
  });

  it("invoices, their counters and gateway events are never deleted; the registry is read-only", async () => {
    for (const t of ["invoices", "invoice_counters", "webhook_events", "tax_rates", "audit_log", "payments", "subscriptions", "checkout_sessions", "ticket_ledger_entries"])
      await expect(billing.unsafe(`delete from billing.${t}`)).rejects.toThrow(/permission denied/);
    await expect(billing.unsafe(`update billing.ticket_ledger_entries set amount_pkr = 0`)).rejects.toThrow(/permission denied/);
    for (const t of ["entitlement_keys", "entitlement_key_aliases"]) {
      await expect(billing.unsafe(`update billing.${t} set ${FIRST[t]!} = ${FIRST[t]!}`)).rejects.toThrow(/permission denied/);
      await expect(billing.unsafe(`delete from billing.${t}`)).rejects.toThrow(/permission denied/);
    }
    await expect(billing.unsafe(`update billing.tax_rates set rate = 0`)).rejects.toThrow(/permission denied/);
  });

  it("an issued invoice keeps its content; only its status changes, and a deleted account's id is cleared", async () => {
    const subject = crypto.randomUUID();
    const [i] = await billing<{ id: string }[]>`
      insert into billing.invoices (number, series, kind, subject_type, subject_id, purpose, lines, subtotal, total, currency, status, bill_to, seller, live, content_hash)
      values ('TEST-2026-000001', 'TEST', 'invoice', 'org', ${subject}, 'hire_fee', '[]', 10, 10, 'PKR', 'issued', '{}', '{}', false, ${"a".repeat(64)})
      returning id::text`;
    await expect(billing`update billing.invoices set total = 1 where id = ${i!.id}`).rejects.toThrow(/an issued invoice can't change/);
    await expect(billing`update billing.invoices set subject_id = ${crypto.randomUUID()} where id = ${i!.id}`).rejects.toThrow(/an issued invoice can't change/);
    await billing`update billing.invoices set status = 'void', voided_at = now(), void_reason = 'test' where id = ${i!.id}`;
    await billing`update billing.invoices set subject_id = null where id = ${i!.id}`;
    const [after] = await billing<{ status: string; subject_id: string | null }[]>`select status, subject_id from billing.invoices where id = ${i!.id}`;
    expect(after).toEqual({ status: "void", subject_id: null });
  });

  it("a grant must fit its key (the stack's check_grant)", async () => {
    const g = (type: string, key: string, value: string, source = "admin") =>
      billing.unsafe(`insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, reason) values ($1, gen_random_uuid(), $2, $3::text::jsonb, $4, 'test grant')`, [type, key, value, source]);
    await expect(g("user", "org.seats", "2")).rejects.toThrow(/belongs to a org subject/);
    await expect(g("org", "org.seats", "1.5")).rejects.toThrow(/doesn't fit entitlement org.seats/);
    await expect(g("org", "org.plan", '"platinum"')).rejects.toThrow(/doesn't fit entitlement org.plan/);
    await expect(g("org", "api.access", "true", "add_on")).rejects.toThrow(/add-ons only top up limits/);
    await expect(g("org", "org.seats", "3")).resolves.toBeDefined();
  });

  it("the web app has no database role at all: billing's rows are reachable only through its methods", async () => {
    const [row] = await pg.admin<{ n: number }[]>`select count(*)::int as n from pg_roles where rolname in ('anon', 'authenticated', 'svc_web')`;
    expect(row!.n).toBe(0);
  });
});
