import { existsSync } from "node:fs";
import { join } from "node:path";
import { createDb, entraPassword, migrate, readMigrations } from "@skilient/platform/db";
import postgres from "postgres";

/**
 * The migrate job (W14; deploy/modules/apps.bicep `migrateJob`). Run once per deploy, before the containers serve:
 *
 * 1. As the server's Entra admin (the jobs identity, DB_ENTRA_ADMIN) in database `postgres`: create a Postgres user
 *    for each container identity in DB_GRANTS, by object id. Only an Entra admin may.
 * 2. As the password admin (DB_ADMIN_USER and DB_ADMIN_PASSWORD, or PLATFORM_ADMIN_DB_URL locally) in DB_NAME:
 *    the platform migrations, then each service's role svc_<name>, schema and migrations (as tools/e2e-stack does),
 *    the realtime role, and each identity's membership in exactly the roles its container hosts.
 *
 * Every step is idempotent, so the job is safe to run on every deploy.
 */

/** Every service that owns a schema, in the order the e2e stack applies them. */
export const DATA_SERVICES = [
  "identity", "people", "content", "notify", "trust", "media",
  "messaging", "work", "ranking", "community", "credentials", "market", "billing",
] as const;

/** Services that need a role but own no schema or migrations. */
const ROLE_ONLY_SERVICES = ["realtime"] as const;

export interface DbGrant {
  /** The Postgres user a container signs in as: its managed identity's name. */
  principal: string;
  /** The identity's object (principal) id, for pgaadauth_create_principal_with_oid. */
  oid: string;
  /** The services the container hosts; it may SET ROLE to each svc_<name>. */
  services: string[];
}

const NAME = /^[a-z][a-z0-9-]{0,62}$/;
const SERVICE = /^[a-z][a-z0-9_-]{0,40}$/;
const OID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const KNOWN = new Set<string>([...DATA_SERVICES, ...ROLE_ONLY_SERVICES]);

/** Parses and checks DB_GRANTS (built by Bicep from each container's SERVICES). Refuses anything unexpected. */
export function parseGrants(raw: string | undefined): DbGrant[] {
  if (!raw) return [];
  const value: unknown = JSON.parse(raw);
  if (!Array.isArray(value)) throw new Error("DB_GRANTS must be a JSON array");
  return value.map((g: unknown, i) => {
    const o = g as Partial<DbGrant>;
    if (typeof o.principal !== "string" || !NAME.test(o.principal)) throw new Error(`DB_GRANTS[${i}].principal is invalid`);
    if (typeof o.oid !== "string" || !OID.test(o.oid)) throw new Error(`DB_GRANTS[${i}].oid is invalid`);
    if (!Array.isArray(o.services) || o.services.length === 0) throw new Error(`DB_GRANTS[${i}].services is empty`);
    for (const s of o.services) {
      if (typeof s !== "string" || !SERVICE.test(s) || !KNOWN.has(s)) throw new Error(`DB_GRANTS[${i}] names unknown service ${String(s)}`);
    }
    return { principal: o.principal, oid: o.oid, services: o.services as string[] };
  });
}

export function roleFor(service: string): string {
  return `svc_${service.replace(/-/g, "_")}`;
}

/** Double-quoted identifier (names were checked above; this also escapes defensively). */
function q(ident: string): string {
  return `"${ident.replace(/"/g, '""')}"`;
}

/** The password admin: DDL, roles and the platform purge. */
export function adminDb(env: NodeJS.ProcessEnv): postgres.Sql {
  if (env["PLATFORM_ADMIN_DB_URL"]) return postgres(env["PLATFORM_ADMIN_DB_URL"], { max: 1, onnotice: () => {} });
  const user = env["DB_ADMIN_USER"];
  if (!env["DB_HOST"] || !env["DB_NAME"] || !user) throw new Error("admin database: set DB_HOST, DB_NAME and DB_ADMIN_USER");
  const password = env["DB_ADMIN_PASSWORD"];
  return createDb({
    host: env["DB_HOST"],
    database: env["DB_NAME"],
    user,
    // The password admin in Azure; without one, the managed identity's Entra token (an Entra admin login).
    password: password ? password : entraPassword(env),
    ssl: true,
    max: 1,
  }).sql;
}

/** Step 1: the containers' Postgres users, created by the Entra admin in database `postgres`. */
export async function createPrincipals(env: NodeJS.ProcessEnv, grants: DbGrant[]): Promise<string[]> {
  const entraAdmin = env["DB_ENTRA_ADMIN"];
  if (!entraAdmin || grants.length === 0) return [];
  if (!env["DB_HOST"]) throw new Error("principals: set DB_HOST");
  const sql = createDb({ host: env["DB_HOST"], database: "postgres", user: entraAdmin, password: entraPassword(env), ssl: true, max: 1 }).sql;
  const created: string[] = [];
  try {
    for (const g of grants) {
      const [exists] = await sql`select 1 from pg_roles where rolname = ${g.principal}`;
      if (exists) continue;
      await sql`select * from pgaadauth_create_principal_with_oid(${g.principal}, ${g.oid}, 'service', false, false)`;
      created.push(g.principal);
    }
  } finally {
    await sql.end({ timeout: 5 });
  }
  return created;
}

/** Step 2: migrations, roles, schemas and memberships, as the password admin. */
export async function applySchema(admin: postgres.Sql, migrationsRoot: string, grants: DbGrant[]) {
  const applied: Record<string, string[]> = {};
  await admin`revoke all on schema public from public`;
  const platformDir = join(migrationsRoot, "platform");
  if (!existsSync(platformDir)) throw new Error(`no platform migrations in ${platformDir}`);
  applied["platform"] = await migrate(admin, "platform", readMigrations(platformDir));

  const ensureRole = async (role: string) => {
    const [exists] = await admin`select 1 from pg_roles where rolname = ${role}`;
    if (!exists) await admin.unsafe(`create role ${q(role)} nologin noinherit`);
    await admin.unsafe(`grant svc to ${q(role)} with inherit true`);
  };

  for (const svc of DATA_SERVICES) {
    const role = roleFor(svc);
    const dir = join(migrationsRoot, svc);
    if (!existsSync(dir)) throw new Error(`no migrations for ${svc} in ${dir}`);
    await ensureRole(role);
    await admin.unsafe(`create schema if not exists ${q(svc)}`);
    await admin.unsafe(`grant usage on schema ${q(svc)} to ${q(role)}`);
    applied[svc] = await migrate(admin, svc, readMigrations(dir));
  }
  for (const svc of ROLE_ONLY_SERVICES) await ensureRole(roleFor(svc));

  const granted: Record<string, string[]> = {};
  for (const g of grants) {
    const [exists] = await admin`select 1 from pg_roles where rolname = ${g.principal}`;
    if (!exists) throw new Error(`no Postgres user ${g.principal}: the Entra admin step did not create it`);
    const roles: string[] = [];
    for (const svc of g.services) {
      const role = roleFor(svc);
      // SET only: the identity acts as the service role it switches into, never with it inherited.
      await admin.unsafe(`grant ${q(role)} to ${q(g.principal)} with inherit false, set true`);
      roles.push(role);
    }
    granted[g.principal] = roles;
  }
  return { applied, granted };
}

// --- Preview databases (docs/azure/preview-envs.md) ------------------------------------------------------
// Each pull request gets its own database `pr_<n>` on the preview server, staging is `main`, and the load
// harness uses `load`. GitHub's runners cannot reach the private server, so the migrate job creates the
// database (DB_CREATE=1) and the preview-db-drop job removes it. Both refuse unless SKILIENT_ENV=preview
// and the name is a preview name, so neither can touch production's `skilient`.

const PREVIEW_DB = /^(pr_[0-9]{1,6}|main|load)$/;

export function assertPreviewDatabase(env: NodeJS.ProcessEnv): string {
  if (env["SKILIENT_ENV"] !== "preview") throw new Error("preview databases: SKILIENT_ENV must be preview");
  const name = env["DB_NAME"] ?? "";
  if (!PREVIEW_DB.test(name)) throw new Error(`preview databases: ${JSON.stringify(name)} is not pr_<n>, main, or load`);
  return name;
}

/** The password admin in database `postgres`, for CREATE and DROP DATABASE. */
function maintenanceDb(env: NodeJS.ProcessEnv): postgres.Sql {
  return adminDb({ ...env, DB_NAME: "postgres" });
}

/** Creates DB_NAME on the preview server if it is missing. Returns whether it was created. */
export async function ensurePreviewDatabase(env: NodeJS.ProcessEnv, sql: postgres.Sql = maintenanceDb(env)): Promise<boolean> {
  const name = assertPreviewDatabase(env);
  try {
    const [exists] = await sql`select 1 from pg_database where datname = ${name}`;
    if (exists) return false;
    await sql.unsafe(`create database ${q(name)} with encoding 'UTF8' template template0`);
    return true;
  } finally {
    await sql.end({ timeout: 5 });
  }
}

/** Drops DB_NAME on the preview server (its connections first). `main` only with DB_RESET=1. */
export async function dropPreviewDatabase(env: NodeJS.ProcessEnv, sql: postgres.Sql = maintenanceDb(env)): Promise<boolean> {
  const name = assertPreviewDatabase(env);
  if (name === "main" && env["DB_RESET"] !== "1") throw new Error("preview databases: dropping main needs DB_RESET=1");
  try {
    const [exists] = await sql`select 1 from pg_database where datname = ${name}`;
    if (!exists) return false;
    await sql.unsafe(`drop database ${q(name)} with (force)`);
    return true;
  } finally {
    await sql.end({ timeout: 5 });
  }
}

export async function migrateAll(env: NodeJS.ProcessEnv = process.env) {
  const grants = parseGrants(env["DB_GRANTS"]);
  const databaseCreated = env["DB_CREATE"] === "1" ? await ensurePreviewDatabase(env) : false;
  const created = await createPrincipals(env, grants);
  const admin = adminDb(env);
  try {
    const { applied, granted } = await applySchema(admin, env["MIGRATIONS_DIR"] ?? "/app/migrations", grants);
    return { databaseCreated, created, applied, granted };
  } finally {
    await admin.end({ timeout: 5 });
  }
}
