import type postgres from "postgres";
import type { TableMapDoc } from "./table-map";
import { loadTableMap } from "./table-map";

/**
 * Freeze and unfreeze scripts for Supabase during the cutover maintenance window
 * (docs/azure/prd.md, "Implementation plan" §5 T+0 and §6 Rollback).
 *
 * Freeze:
 *   1. Revokes write privileges (`INSERT`, `UPDATE`, `DELETE`, `TRUNCATE`) on `public` and `private`
 *      tables from the Supabase app roles (`anon`, `authenticated`).
 *   2. Checks every `pgmq` queue in `table-map.yaml` and waits (or reports) until queues are drained.
 *   3. Returns the exact `frozenAt` timestamp used as the rollback watermark.
 *
 * Unfreeze:
 *   Restores `INSERT`, `UPDATE`, `DELETE` on `public` tables to `authenticated` (and `anon` if requested)
 *   if cutover aborts before Cloudflare switches or after a rollback reverse-copy completes.
 */
const DEFAULT_APP_ROLES = ["anon", "authenticated"] as const;
const IDENT = /^[a-z_][a-z0-9_]*$/;

function quoteIdent(name: string): string {
  if (!IDENT.test(name)) throw new Error(`invalid identifier: ${name}`);
  return `"${name}"`;
}

export interface FreezeReport {
  frozenAt: string;
  rolesRevoked: string[];
  queuesChecked: Record<string, number>;
  queuesDrained: boolean;
}

export interface UnfreezeReport {
  unfrozenAt: string;
  rolesRestored: string[];
}

async function existingRoles(sql: postgres.Sql, wanted: readonly string[]): Promise<string[]> {
  const rows = await sql<{ rolname: string }[]>`
    select rolname from pg_roles where rolname = any(${[...wanted]}) order by rolname`;
  return rows.map((r) => r.rolname);
}

/** Count remaining messages in every `pgmq` queue named in `table-map.yaml`. */
export async function checkPgmqDepths(sql: postgres.Sql, doc: TableMapDoc = loadTableMap()): Promise<Record<string, number>> {
  const depths: Record<string, number> = {};
  const [hasPgmq] = await sql<{ ok: boolean }[]>`
    select exists(select 1 from information_schema.schemata where schema_name = 'pgmq') as ok`;
  if (!hasPgmq?.ok) return depths;

  for (const q of doc.queue_map) {
    const qTable = `q_${q.queue}`;
    const [exists] = await sql<{ ok: boolean }[]>`
      select exists(
        select 1 from information_schema.tables where table_schema = 'pgmq' and table_name = ${qTable}
      ) as ok`;
    if (!exists?.ok) {
      depths[q.queue] = 0;
      continue;
    }
    const [row] = await sql.unsafe<{ n: string }[]>(`select count(*)::bigint as n from pgmq.${quoteIdent(qTable)}`);
    depths[q.queue] = Number(row?.n ?? 0);
  }
  return depths;
}

/**
 * Freeze writes on Supabase for the cutover window (T+0).
 * Safe to re-run (idempotent `REVOKE`).
 */
export async function freezeSupabase(
  sql: postgres.Sql,
  options: { roles?: readonly string[]; tableMap?: TableMapDoc; drainWaitMs?: number; pollMs?: number } = {},
): Promise<FreezeReport> {
  const doc = options.tableMap ?? loadTableMap();
  const roles = await existingRoles(sql, options.roles ?? DEFAULT_APP_ROLES);

  await sql.begin(async (tx) => {
    for (const role of roles) {
      const qRole = quoteIdent(role);
      await tx.unsafe(`revoke insert, update, delete, truncate on all tables in schema public from ${qRole}`);
      const [hasPrivate] = await tx<{ ok: boolean }[]>`
        select exists(select 1 from information_schema.schemata where schema_name = 'private') as ok`;
      if (hasPrivate?.ok) {
        await tx.unsafe(`revoke insert, update, delete, truncate on all tables in schema private from ${qRole}`);
      }
      await tx.unsafe(`revoke usage, update on all sequences in schema public from ${qRole}`);
    }
  });

  // Poll pgmq queues until empty or drainWaitMs elapses.
  const deadline = Date.now() + (options.drainWaitMs ?? 0);
  const pollMs = Math.max(50, options.pollMs ?? 250);
  let depths = await checkPgmqDepths(sql, doc);
  while (Object.values(depths).some((n) => n > 0) && Date.now() < deadline) {
    await new Promise((r) => setTimeout(r, pollMs));
    depths = await checkPgmqDepths(sql, doc);
  }

  return {
    frozenAt: new Date().toISOString(),
    rolesRevoked: roles,
    queuesChecked: depths,
    queuesDrained: Object.values(depths).every((n) => n === 0),
  };
}

/**
 * Restore write privileges on Supabase `public` tables & sequences (abort or post-rollback).
 */
export async function unfreezeSupabase(
  sql: postgres.Sql,
  options: { roles?: readonly string[] } = {},
): Promise<UnfreezeReport> {
  const roles = await existingRoles(sql, options.roles ?? DEFAULT_APP_ROLES);
  await sql.begin(async (tx) => {
    for (const role of roles) {
      const qRole = quoteIdent(role);
      await tx.unsafe(`grant insert, update, delete on all tables in schema public to ${qRole}`);
      await tx.unsafe(`grant usage, update on all sequences in schema public to ${qRole}`);
    }
  });
  return { unfrozenAt: new Date().toISOString(), rolesRestored: roles };
}
