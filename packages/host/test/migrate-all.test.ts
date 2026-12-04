import { mkdtempSync, rmSync, symlinkSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createDb, PLATFORM_MIGRATIONS } from "@skilient/platform/db";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { applySchema, DATA_SERVICES, parseGrants, type DbGrant } from "../src/migrate-all";

const repo = resolve(dirname(fileURLToPath(import.meta.url)), "../../..");
const OID_A = "11111111-2222-3333-4444-555555555555";
const OID_R = "66666666-7777-8888-9999-000000000000";

describe("parseGrants", () => {
  it("reads Bicep's DB_GRANTS and refuses anything else", () => {
    expect(parseGrants(undefined)).toEqual([]);
    expect(parseGrants(JSON.stringify([{ principal: "skilient-core-a-id", oid: OID_A, services: ["identity", "people"] }]))).toEqual([
      { principal: "skilient-core-a-id", oid: OID_A, services: ["identity", "people"] },
    ]);
    expect(() => parseGrants("{}")).toThrow(/array/);
    expect(() => parseGrants(JSON.stringify([{ principal: "x; drop role", oid: OID_A, services: ["identity"] }]))).toThrow(/principal/);
    expect(() => parseGrants(JSON.stringify([{ principal: "a", oid: "nope", services: ["identity"] }]))).toThrow(/oid/);
    expect(() => parseGrants(JSON.stringify([{ principal: "a", oid: OID_A, services: ["postgres"] }]))).toThrow(/unknown service/);
    expect(() => parseGrants(JSON.stringify([{ principal: "a", oid: OID_A, services: [] }]))).toThrow(/empty/);
  });
});

describe("applySchema (the migrate job, password-admin half)", () => {
  let db: TestDatabase;
  let root: string;
  const password = "test-only-password";
  const grants: DbGrant[] = [
    { principal: "skilient-core-a-id", oid: OID_A, services: ["identity", "people"] },
    { principal: "skilient-realtime-id", oid: OID_R, services: ["realtime"] },
  ];

  beforeAll(async () => {
    db = await startPostgres();
    // The image's layout: /app/migrations/{platform,<service>} (packages/host/Dockerfile).
    root = mkdtempSync(join(tmpdir(), "migrations-"));
    symlinkSync(PLATFORM_MIGRATIONS, join(root, "platform"));
    for (const svc of DATA_SERVICES) symlinkSync(join(repo, "services", svc, "migrations"), join(root, svc));
    // Stand-ins for the Postgres users the Entra admin creates for the containers' managed identities.
    for (const g of grants) await db.admin.unsafe(`create role "${g.principal}" login password '${password}'`);
  }, 180_000);

  afterAll(async () => {
    await db?.stop();
    if (root) rmSync(root, { recursive: true, force: true });
  });

  function connectAs(user: string, role: string) {
    return createDb({
      host: db.container.getHost(),
      port: db.container.getPort(),
      database: db.container.getDatabase(),
      user,
      role,
      password,
      max: 1,
    }).sql;
  }

  it("creates every role and schema, grants each identity only its services, and is idempotent", async () => {
    const first = await applySchema(db.admin, root, grants);
    expect(Object.keys(first.applied)).toEqual(["platform", ...DATA_SERVICES]);
    expect(first.granted).toEqual({ "skilient-core-a-id": ["svc_identity", "svc_people"], "skilient-realtime-id": ["svc_realtime"] });

    const second = await applySchema(db.admin, root, grants);
    for (const applied of Object.values(second.applied)) expect(applied).toEqual([]);

    const roles = await db.admin<{ rolname: string }[]>`select rolname from pg_roles where rolname like 'svc\\_%' order by 1`;
    expect(roles.map((r) => r.rolname)).toEqual(expect.arrayContaining([...DATA_SERVICES.map((s) => `svc_${s}`), "svc_realtime"]));
  }, 180_000);

  it("lets an identity sign in and switch into its service role at connection start, and no other", async () => {
    const identity = connectAs("skilient-core-a-id", "svc_identity");
    try {
      const [me] = await identity<{ current_user: string; session_user: string }[]>`select current_user, session_user`;
      expect(me).toEqual({ current_user: "svc_identity", session_user: "skilient-core-a-id" });
      // Its own role reaches only its own schema (names passed as values: this test reads no service's tables).
      const own = "identity";
      const other = "people";
      const [access] = await identity<{ own: boolean; other: boolean }[]>`
        select has_schema_privilege(${own}, 'usage') as own, has_schema_privilege(${other}, 'usage') as other`;
      expect(access).toEqual({ own: true, other: false });
    } finally {
      await identity.end({ timeout: 1 });
    }

    const work = connectAs("skilient-core-a-id", "svc_work");
    try {
      await expect(work`select 1`).rejects.toThrow(/permission denied to set role/);
    } finally {
      await work.end({ timeout: 1 });
    }

    const realtime = connectAs("skilient-realtime-id", "svc_realtime");
    try {
      const [me] = await realtime<{ current_user: string }[]>`select current_user`;
      expect(me?.current_user).toBe("svc_realtime");
    } finally {
      await realtime.end({ timeout: 1 });
    }
  }, 60_000);

  it("refuses a grant for an identity the Entra admin step did not create", async () => {
    await expect(applySchema(db.admin, root, [{ principal: "skilient-core-b-id", oid: OID_A, services: ["work"] }])).rejects.toThrow(
      /no Postgres user skilient-core-b-id/,
    );
  }, 60_000);
});
