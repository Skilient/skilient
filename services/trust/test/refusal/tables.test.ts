/**
 * Default-deny refusal tests for every trust table (prd.md, "Rules for the new code": no table without an owning
 * service, default-deny row-level security, and a refusal test). Another service's role can neither read nor write
 * any of them; trust's own role can, within its grants. Ported from the stack's pgTAP refusals (45 to 49, 54, 55):
 * the audit log and config versions are append-only, a sanction is only ever lifted, an appeal's decision and text
 * never change (appeals_guard, sanctions_role_limits, config_append_only, ops_audit_log_append_only).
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
const FIRST = Object.fromEntries([...SQL.matchAll(/create table trust\.([a-z_0-9]+) \(\n\s+"?([a-z_]+)"?/gi)].map((m) => [m[1]!, m[2]!]));
const TABLES = Object.keys(FIRST);

describe("trust tables refuse every other service", () => {
  let pg: TestDatabase;
  let trust: postgres.Sql;
  let content: postgres.Sql;
  beforeAll(async () => {
    pg = await startPostgres();
    trust = await pg.service("trust", MIGRATIONS);
    content = await pg.service("content", mkdtempSync(join(tmpdir(), "mig-")));
  });
  afterAll(async () => {
    await pg?.stop();
  });

  it("has every table under forced row-level security with one policy, for trust's role", async () => {
    expect(TABLES.length).toBe(18);
    const rows = await pg.admin<{ relname: string; rls: boolean; forced: boolean; policies: string[] }[]>`
      select c.relname, c.relrowsecurity as rls, c.relforcerowsecurity as forced,
             coalesce((select array_agg(array_to_string(p.roles::text[], ',')) from pg_policies p where p.schemaname = 'trust' and p.tablename = c.relname), '{}') as policies
        from pg_class c join pg_namespace n on n.oid = c.relnamespace
       where n.nspname = 'trust' and c.relkind = 'r' and c.relname <> '_migrations'`;
    expect(rows.map((r) => r.relname).sort()).toEqual([...TABLES].sort());
    for (const r of rows) expect([r.relname, r.rls, r.forced, r.policies]).toEqual([r.relname, true, true, ["svc_trust"]]);
  });

  it.each(TABLES)("%s: another service cannot read, write or delete", async (table) => {
    await expect(content.unsafe(`select * from trust.${table} limit 1`)).rejects.toThrow(/permission denied/);
    await expect(content.unsafe(`delete from trust.${table}`)).rejects.toThrow(/permission denied/);
    await expect(content.unsafe(`insert into trust.${table} default values`)).rejects.toThrow(/permission denied/);
    await expect(content.unsafe(`update trust.${table} set ${FIRST[table]!} = null`)).rejects.toThrow(/permission denied/);
  });

  it("trust's own role reads its tables, and the 43 config keys arrive with a value each", async () => {
    for (const table of TABLES) await expect(trust.unsafe(`select count(*) from trust.${table}`)).resolves.toBeDefined();
    const [r] = await trust<{ keys: number; values: number }[]>`
      select (select count(*)::int from trust.config_keys) as keys, (select count(distinct key)::int from trust.config) as values`;
    expect(r).toEqual({ keys: 43, values: 43 });
  });

  it("the audit log and config versions are append-only; a sanction is only lifted; an appeal's decision never changes", async () => {
    await trust`insert into trust.audit_log (id, staff_id, action, target_type, target_id) values (gen_random_uuid(), gen_random_uuid(), 'report.claim', 'report_case', 'x')`;
    await expect(trust`update trust.audit_log set reason = 'changed'`).rejects.toThrow(/permission denied/);
    await expect(trust`delete from trust.audit_log`).rejects.toThrow(/permission denied/);
    await expect(trust`update trust.config set reason = 'changed'`).rejects.toThrow(/permission denied/);
    await expect(trust`delete from trust.config`).rejects.toThrow(/permission denied/);
    await expect(trust`update trust.config_keys set description = 'changed'`).rejects.toThrow(/permission denied/);
    await trust`insert into trust.sanctions (id, user_id, kind, reason) values (gen_random_uuid(), gen_random_uuid(), 'warn', 'Be kind')`;
    await expect(trust`update trust.sanctions set kind = 'ban'`).rejects.toThrow(/permission denied/);
    await expect(trust`update trust.sanctions set until = now()`).rejects.toThrow(/permission denied/);
    await expect(trust`update trust.sanctions set lifted_at = now(), lift_reason = 'Lifted'`).resolves.toBeDefined();
    const staff = "11111111-1111-4111-8111-111111111111";
    await trust`
      insert into trust.appeals (id, decision_type, decision_id, appellant_id, body, original_staff_id, decider_role)
      values (gen_random_uuid(), 'sanction', gen_random_uuid(), gen_random_uuid(), 'A long enough appeal text.', ${staff}, 'moderator')`;
    await expect(trust`update trust.appeals set body = 'Another long enough text.'`).rejects.toThrow(/permission denied/);
    await expect(trust`update trust.appeals set decision_type = 'credential'`).rejects.toThrow(/permission denied/);
    await expect(trust`update trust.appeals set decided_by = ${staff}`).rejects.toThrow(/check constraint/);
    await expect(trust`update trust.appeals set claimed_by = ${staff}`).rejects.toThrow(/check constraint/);
  });

  it("the web app has no database role at all: trust's rows are reachable only through its methods", async () => {
    const [row] = await pg.admin<{ n: number }[]>`select count(*)::int as n from pg_roles where rolname in ('anon', 'authenticated', 'svc_web')`;
    expect(row!.n).toBe(0);
  });
});
