import type postgres from "postgres";

/**
 * Shared cutover row-import helper (W14). Schema-agnostic so every service's `src/store/import.ts`
 * calls it for its own schema only (preserving the no-foreign-schema rule and per-service DB roles).
 *
 * Features:
 * - Matches columns by name via `jsonb_populate_recordset`, ignoring generated columns and extra export keys
 *   so missing columns take table defaults.
 * - Detects `GENERATED ALWAYS AS IDENTITY` columns automatically, emits `OVERRIDING SYSTEM VALUE`, and
 *   advances the underlying sequence to `max(col)` after insert so future writes never collide.
 * - Encodes `Buffer` / `Uint8Array` as Postgres hex bytea (`\x...`) and `Date` / `BigInt` safely for JSONB.
 * - Supports topological ordering for self-referential FKs (e.g. `parent_id`, `reply_to_id`, `corrects_id`).
 * - Supports `ignore` (`on conflict do nothing`) and `upsert` (`on conflict (...) do update`) modes.
 */
export type ImportRow = Record<string, unknown>;
export type ImportSql = postgres.Sql | postgres.TransactionSql;

export interface ImportTableOptions {
  /** Primary key / unique conflict columns. Pass `null` for tables with no unique/PK constraint. */
  conflict?: readonly string[] | null;
  /** `ignore` (default) skips existing rows; `upsert` overwrites non-key columns (for seeded config/plans/copies). */
  mode?: "ignore" | "upsert";
  /** Self-referential FK pair: inserts parent rows before children without disabling constraints. */
  selfRef?: { id: string; parent: string };
  /**
   * Self-referential FK columns that may form mutual cycles (e.g. `record_entries.supersedes`/`superseded_by`,
   * `swaps.mutual_of`). Inserted as NULL first, then patched via UPDATE inside the same call.
   */
  deferredSelfRef?: { id: string; columns: readonly string[] };
  /** Chunk size per statement (default 500). */
  batchSize?: number;
  /**
   * Source/extra column names explicitly allowed to be dropped during import.
   * By default `importTableRows` is strict and refuses any row key that is neither a target column
   * nor listed here, so a missing rename in `table-map.yaml` can never silently drop data.
   */
  droppedColumns?: readonly string[];
}

export interface TableImportSpec extends ImportTableOptions {
  table: string;
}

const IDENT = /^[a-z_][a-z0-9_]*$/;

function assertIdent(name: string, label: string): void {
  if (!IDENT.test(name)) throw new Error(`invalid ${label}: ${name}`);
}

function serializeValue(v: unknown): unknown {
  if (v === undefined) return null;
  if (v === null) return null;
  if (Buffer.isBuffer(v)) return `\\x${v.toString("hex")}`;
  if (v instanceof Uint8Array) return `\\x${Buffer.from(v).toString("hex")}`;
  if (v instanceof Date) return v.toISOString();
  if (typeof v === "bigint") return v.toString();
  if (Array.isArray(v)) return v.map(serializeValue);
  if (typeof v === "object") {
    const out: Record<string, unknown> = {};
    for (const [k, val] of Object.entries(v as Record<string, unknown>)) {
      if (val !== undefined) out[k] = serializeValue(val);
    }
    return out;
  }
  return v;
}

function normalizeRows(rows: readonly ImportRow[]): ImportRow[] {
  return rows.map((row) => {
    const out: ImportRow = {};
    for (const [k, v] of Object.entries(row)) {
      if (v !== undefined) out[k] = serializeValue(v);
    }
    return out;
  });
}

/** Order rows so parents appear before children for self-referential foreign keys. */
export function topoSortSelfRef(rows: readonly ImportRow[], idCol: string, parentCol: string): ImportRow[] {
  if (rows.length <= 1) return [...rows];
  const byId = new Map<string, ImportRow>();
  for (const r of rows) {
    const id = r[idCol];
    if (id !== null && id !== undefined) byId.set(String(id), r);
  }
  const visited = new Set<string>();
  const visiting = new Set<string>();
  const ordered: ImportRow[] = [];

  function visit(row: ImportRow): void {
    const id = row[idCol] != null ? String(row[idCol]) : null;
    if (id && visited.has(id)) return;
    if (id && visiting.has(id)) return; // cycle guard
    if (id) visiting.add(id);
    const parentId = row[parentCol] != null ? String(row[parentCol]) : null;
    if (parentId && parentId !== id && byId.has(parentId) && !visited.has(parentId)) {
      visit(byId.get(parentId)!);
    }
    if (id) {
      visiting.delete(id);
      visited.add(id);
    }
    ordered.push(row);
  }

  for (const r of rows) visit(r);
  return ordered;
}

interface ColMeta {
  name: string;
  is_generated: string;
  is_identity: string;
  identity_generation: string | null;
  column_default: string | null;
}

/**
 * Validate that every key present across `rows` is either a known column on `schema.table`
 * or explicitly listed in `droppedColumns`. Throws with table and column names on any mismatch.
 */
export function assertKnownRowColumns(
  schema: string,
  table: string,
  rows: readonly ImportRow[],
  targetColumns: ReadonlySet<string>,
  droppedColumns: readonly string[] = [],
): void {
  const allowedDrop = new Set(droppedColumns);
  const unknown = new Set<string>();
  for (const row of rows) {
    for (const [k, v] of Object.entries(row)) {
      if (v === undefined) continue;
      if (!targetColumns.has(k) && !allowedDrop.has(k)) unknown.add(k);
    }
  }
  if (unknown.size > 0) {
    const list = [...unknown].sort().join(", ");
    throw new Error(`strict import refused ${schema}.${table}: unrecognized column(s): ${list}`);
  }
}

export async function importTableRows(
  sql: ImportSql,
  schema: string,
  table: string,
  rows: readonly ImportRow[],
  options: ImportTableOptions = {},
): Promise<number> {
  assertIdent(schema, "schema");
  assertIdent(table, "table");
  if (rows.length === 0) return 0;

  const allMeta = await sql<ColMeta[]>`
    select column_name as name, is_generated, is_identity, identity_generation, column_default
      from information_schema.columns
     where table_schema = ${schema} and table_name = ${table}
     order by ordinal_position`;
  if (allMeta.length === 0) throw new Error(`table not found: ${schema}.${table}`);

  const allTargetCols = new Set(allMeta.map((c) => c.name));
  assertKnownRowColumns(schema, table, rows, allTargetCols, options.droppedColumns);

  const meta = allMeta.filter((c) => c.is_generated === "NEVER");

  const baseOrdered = options.selfRef ? topoSortSelfRef(rows, options.selfRef.id, options.selfRef.parent) : rows;
  const deferCols = options.deferredSelfRef?.columns ?? [];
  const ordered =
    deferCols.length > 0
      ? baseOrdered.map((r) => {
          const copy = { ...r };
          for (const c of deferCols) {
            if (c in copy) copy[c] = null;
          }
          return copy;
        })
      : baseOrdered;
  const presentCols = meta.filter((c) => ordered.some((r) => c.name in r && r[c.name] !== undefined));
  if (presentCols.length === 0) return 0;

  const colNames = presentCols.map((c) => c.name);
  const quotedCols = colNames.map((c) => `"${c}"`).join(", ");
  const hasAlwaysIdentity = presentCols.some((c) => c.identity_generation === "ALWAYS");
  const overriding = hasAlwaysIdentity ? "overriding system value" : "";

  const conflict = options.conflict;
  let conflictClause = "on conflict do nothing";
  if (conflict === null) {
    conflictClause = "on conflict do nothing";
  } else if (conflict && conflict.length > 0) {
    for (const c of conflict) assertIdent(c, "conflict column");
    const target = `(${conflict.map((c) => `"${c}"`).join(", ")})`;
    if (options.mode === "upsert") {
      const conflictSet = new Set(conflict);
      const updatable = colNames.filter((c) => !conflictSet.has(c));
      conflictClause =
        updatable.length > 0
          ? `on conflict ${target} do update set ${updatable.map((c) => `"${c}" = excluded."${c}"`).join(", ")}`
          : `on conflict ${target} do nothing`;
    } else {
      conflictClause = `on conflict ${target} do nothing`;
    }
  }

  const batchSize = options.batchSize ?? 500;
  let total = 0;
  for (let i = 0; i < ordered.length; i += batchSize) {
    const chunk = normalizeRows(ordered.slice(i, i + batchSize));
    try {
      const res = await sql.unsafe(
        `insert into "${schema}"."${table}" (${quotedCols}) ${overriding}
         select ${quotedCols} from jsonb_populate_recordset(null::"${schema}"."${table}", $1::text::jsonb)
         ${conflictClause}`,
        [JSON.stringify(chunk)],
      );
      total += res.count;
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      throw new Error(`import ${schema}.${table} failed: ${msg}`, { cause: err });
    }
  }

  if (options.deferredSelfRef && deferCols.length > 0) {
    const idCol = options.deferredSelfRef.id;
    assertIdent(idCol, "deferredSelfRef id");
    for (const c of deferCols) assertIdent(c, "deferredSelfRef column");
    for (const r of baseOrdered) {
      const idVal = r[idCol];
      if (idVal == null) continue;
      const updates: { col: string; val: unknown }[] = [];
      for (const c of deferCols) {
        if (r[c] != null) updates.push({ col: c, val: r[c] });
      }
      if (updates.length === 0) continue;
      const setSql = updates.map((u, idx) => `"${u.col}" = $${idx + 2}`).join(", ");
      const params = [idVal, ...updates.map((u) => u.val)] as postgres.ParameterOrJSON<never>[];
      await sql.unsafe(`update "${schema}"."${table}" set ${setSql} where "${idCol}" = $1`, params);
    }
  }

  // Advance identity/serial sequences when the calling role has UPDATE privilege on the sequence.
  const seqCols = presentCols.filter((c) => c.is_identity === "YES" || (c.column_default ?? "").includes("nextval("));
  for (const col of seqCols) {
    const [priv] = await sql<{ seq: string | null; ok: boolean }[]>`
      select pg_get_serial_sequence(${`${schema}.${table}`}, ${col.name}) as seq,
             coalesce(has_sequence_privilege(current_user, pg_get_serial_sequence(${`${schema}.${table}`}, ${col.name}), 'UPDATE'), false) as ok`;
    if (priv?.seq && priv.ok) {
      await sql.unsafe(
        `select setval(
           $1,
           greatest(coalesce((select max("${col.name}")::bigint from "${schema}"."${table}"), 1), 1),
           (select count(*) > 0 from "${schema}"."${table}")
         )`,
        [priv.seq],
      );
    }
  }

  return total;
}

/**
 * Import an ordered list of tables belonging to one service inside a single transaction.
 * Tables not present in `data` (or empty) are skipped cleanly.
 */
export async function importServiceTables(
  sql: postgres.Sql,
  schema: string,
  specs: readonly TableImportSpec[],
  data: Readonly<Record<string, readonly ImportRow[] | undefined>>,
): Promise<Record<string, number>> {
  assertIdent(schema, "schema");
  const counts: Record<string, number> = {};
  await sql.begin(async (tx) => {
    for (const spec of specs) {
      const rows = data[spec.table];
      if (!rows || rows.length === 0) {
        counts[spec.table] = 0;
        continue;
      }
      counts[spec.table] = await importTableRows(tx, schema, spec.table, rows, spec);
    }
  });
  return counts;
}
