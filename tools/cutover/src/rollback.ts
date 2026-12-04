import type postgres from "postgres";
import type { ImportRow } from "@skilient/platform/import";
import { importTableRows } from "@skilient/platform/import";
import { loadTableMap, mappedTargets, type TableMapDoc } from "./table-map";

/**
 * Rollback reverse-copy script (docs/azure/prd.md, "Implementation plan" §6).
 *
 * Within 24 hours of cutover, moves rows created or modified on Azure Postgres back into Supabase's
 * `public` and `private` schemas (preserving IDs, reversing column renames, upserting by primary key),
 * so Cloudflare can safely return to Vercel without losing post-cutover writes.
 *
 * Refuses to run past `maxWindowHours` (default 24h) unless `forcePastWindow: true` is explicitly passed,
 * matching PRD §6 ("After 24 hours: fix forward. The reverse copy is not trusted past a day of new writes.").
 */
const TIMESTAMP_COLUMNS = [
  "updated_at",
  "created_at",
  "signed_at",
  "issued_at",
  "paid_at",
  "revoked_at",
  "sent_at",
  "registered_at",
  "joined_at",
  "assigned_at",
  "checked_in_at",
  "occurred_at",
  "taken_at",
  "received_at",
  "started_at",
  "computed_at",
  "published_at",
] as const;

/** Append-only / immutable tables in Supabase (e.g. `private.invoice_immutable()` trigger refuses UPDATE). */
const IMMUTABLE_TABLES = new Set([
  "invoices",
  "ops_audit_log",
  "university_audit_log",
  "society_audit_log",
  "security_events",
  "platform_config",
  "cv_records",
]);

const IDENT = /^[a-z_][a-z0-9_]*$/;
function quoteIdent(name: string): string {
  if (!IDENT.test(name)) throw new Error(`invalid identifier: ${name}`);
  return `"${name}"`;
}

export interface ReverseCopyOptions {
  /** Per-service connections to Azure Postgres (each service's own role `svc_<name>`). */
  azureSqls: Readonly<Record<string, postgres.Sql>>;
  /** Writable admin connection to Supabase Postgres (target of rollback). */
  supabaseSql: postgres.Sql;
  /** Cutover freeze timestamp; rows written on or after `since` are copied back. */
  since: Date | string;
  /** Maximum rollback window in hours (PRD §6: 24). */
  maxWindowHours?: number;
  /** Must remain false in production; only for emergency override. */
  forcePastWindow?: boolean;
  /** Optional override for current time (for testing the 24h guard). */
  now?: Date;
  tableMap?: TableMapDoc;
}

export interface ReverseCopyReport {
  since: string;
  durationMs: number;
  tablesProcessed: number;
  totalRowsCopied: number;
  perTable: Record<string, number>;
}

async function tableColumns(sql: postgres.Sql, schema: string, table: string): Promise<string[]> {
  const rows = await sql<{ column_name: string }[]>`
    select column_name from information_schema.columns
     where table_schema = ${schema} and table_name = ${table} and is_generated = 'NEVER'
     order by ordinal_position`;
  return rows.map((r) => r.column_name);
}

function reverseRowRenames(row: ImportRow, renames: Record<string, string>): ImportRow {
  if (Object.keys(renames).length === 0) return row;
  const inv = new Map<string, string>();
  for (const [srcCol, tgtCol] of Object.entries(renames)) inv.set(tgtCol, srcCol);
  const out: ImportRow = {};
  for (const [k, v] of Object.entries(row)) {
    out[inv.get(k) ?? k] = v;
  }
  return out;
}

/**
 * Copy rows written on Azure at or after `since` back into Supabase, in `import_order`.
 */
async function primaryKeyColumns(sql: postgres.Sql, schema: string, table: string): Promise<string[]> {
  const rows = await sql<{ col: string }[]>`
    select a.attname as col
      from pg_constraint con
      join pg_class c on c.oid = con.conrelid
      join pg_namespace n on n.oid = c.relnamespace
      join unnest(con.conkey) with ordinality as k(attnum, ord) on true
      join pg_attribute a on a.attrelid = con.conrelid and a.attnum = k.attnum
     where n.nspname = ${schema} and c.relname = ${table} and con.contype = 'p'
     order by k.ord`;
  return rows.map((r) => r.col);
}

export async function runReverseCopy(options: ReverseCopyOptions): Promise<ReverseCopyReport> {
  const startedAt = Date.now();
  const sinceDate = typeof options.since === "string" ? new Date(options.since) : options.since;
  if (Number.isNaN(sinceDate.getTime())) throw new Error(`invalid since timestamp: ${String(options.since)}`);

  const now = options.now ?? new Date();
  const maxHours = options.maxWindowHours ?? 24;
  const elapsedHours = (now.getTime() - sinceDate.getTime()) / 3_600_000;
  if (elapsedHours > maxHours && !options.forcePastWindow) {
    throw new Error(
      `rollback refused: ${elapsedHours.toFixed(1)}h elapsed since cutover exceeds the ${maxHours}h reverse-copy window (PRD §6: fix forward after 24 hours)`,
    );
  }

  const doc = options.tableMap ?? loadTableMap();
  const orderIdx = new Map(doc.import_order.map((s, i) => [s, i]));
  const targets = mappedTargets(doc)
    .filter((m) => m.reversible && (m.source.startsWith("public.") || m.source.startsWith("private.")))
    .sort((a, b) => (orderIdx.get(a.service) ?? 99) - (orderIdx.get(b.service) ?? 99));

  const perTable: Record<string, number> = {};
  let totalRowsCopied = 0;

  for (const m of targets) {
    const azSql = options.azureSqls[m.service];
    if (!azSql) continue;

    const [srcSchema, srcTable] = m.source.split(".") as [string, string];
    const [tgtSchema, tgtTable] = m.target.split(".") as [string, string];

    const [azCols, supaCols] = await Promise.all([
      tableColumns(azSql, tgtSchema, tgtTable),
      tableColumns(options.supabaseSql, srcSchema, srcTable),
    ]);
    if (azCols.length === 0 || supaCols.length === 0) continue;

    // Pick timestamp columns present on the Azure table to scope delta rows written since cutover.
    const tsCols = TIMESTAMP_COLUMNS.filter((c) => azCols.includes(c));
    let rows: ImportRow[];
    if (tsCols.length > 0) {
      const cond = tsCols.map((c) => `${quoteIdent(c)} >= $1::timestamptz`).join(" or ");
      rows = await azSql.unsafe<ImportRow[]>(
        `select * from ${quoteIdent(tgtSchema)}.${quoteIdent(tgtTable)} where ${cond}`,
        [sinceDate.toISOString()],
      );
    } else {
      // Join/edge tables without timestamps (e.g. friendships, blocks, poll_votes): copy full set idempotently.
      rows = await azSql.unsafe<ImportRow[]>(`select * from ${quoteIdent(tgtSchema)}.${quoteIdent(tgtTable)}`);
    }

    if (rows.length === 0) {
      perTable[m.source] = (perTable[m.source] ?? 0) + 0;
      continue;
    }

    const supaColSet = new Set(supaCols);
    // Keep only columns that exist on the Supabase target table (drops Azure-only columns like email_domain, disputed_at, service).
    const mappedRows = rows.map((r) => {
      const renamed = reverseRowRenames(r, m.column_renames);
      const out: ImportRow = {};
      for (const [k, v] of Object.entries(renamed)) {
        if (supaColSet.has(k)) out[k] = v;
      }
      return out;
    });
    const pkCols = await primaryKeyColumns(options.supabaseSql, srcSchema, srcTable);
    const conflictCols = pkCols.filter((c) => supaColSet.has(c));

    // Self-ref ordering for tables with self-referential foreign keys
    const selfRef =
      srcTable === "post_comments"
        ? { id: "id", parent: "parent_id" }
        : srcTable === "chat_messages"
          ? { id: "id", parent: "reply_to_id" }
          : srcTable === "contributions"
            ? { id: "id", parent: "corrects_id" }
            : srcTable === "skills"
              ? { id: "id", parent: "parent_id" }
              : srcTable === "society_payment_methods"
                ? { id: "id", parent: "replaces_id" }
                : srcTable === "cv_records"
                  ? { id: "id", parent: "superseded_by" }
                  : srcTable === "invoices"
                    ? { id: "id", parent: "credits_invoice_id" }
                    : undefined;
    const deferredSelfRef =
      srcTable === "record_entries"
        ? { id: "id", columns: ["supersedes", "superseded_by"] }
        : srcTable === "swaps"
          ? { id: "id", columns: ["mutual_of"] }
          : undefined;

    const copied = await importTableRows(options.supabaseSql, srcSchema, srcTable, mappedRows, {
      conflict: conflictCols.length > 0 ? conflictCols : null,
      mode: conflictCols.length > 0 && !IMMUTABLE_TABLES.has(srcTable) ? "upsert" : "ignore",
      selfRef,
      deferredSelfRef,
    });
    perTable[m.source] = (perTable[m.source] ?? 0) + copied;
    totalRowsCopied += copied;
  }

  return {
    since: sinceDate.toISOString(),
    durationMs: Date.now() - startedAt,
    tablesProcessed: Object.keys(perTable).length,
    totalRowsCopied,
    perTable,
  };
}
