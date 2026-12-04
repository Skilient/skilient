import type { MappedTarget, TableMapDoc } from "./table-map";
import { mappedTargets } from "./table-map";

/**
 * Generates deterministic staging-to-service SQL from `tools/cutover/table-map.yaml`
 * (docs/azure/prd.md, "Implementation plan" §2: "A data-only dump is loaded into a staging schema,
 * then moved by generated SQL. Ids are kept.").
 *
 * Staging schemas map `public` -> `<stagingPrefix>_public` and `private` -> `<stagingPrefix>_private`
 * (or read directly from `public` / `private` when `stagingPrefix` is empty, e.g. against a read-only
 * restored staging database).
 */
export interface GeneratedTableSql {
  source: string;
  target: string;
  service: string;
  selectSql: string;
}

const IDENT = /^[a-z_][a-z0-9_]*$/;

function quoteIdent(name: string): string {
  if (!IDENT.test(name)) throw new Error(`invalid SQL identifier: ${name}`);
  return `"${name}"`;
}

export function stagedSchemaName(sourceSchema: string, stagingPrefix?: string): string {
  if (!stagingPrefix) return sourceSchema;
  return `${stagingPrefix}_${sourceSchema}`;
}

/**
 * Build the SELECT query that reads rows from a staged source table, applying any split predicate
 * and deterministic ordering by `key_columns`. Column renames and drops are applied in the projection
 * when `sourceColumns` are known, or handled by each service's `src/store/import.ts`.
 */
export function buildExtractSql(
  mapping: MappedTarget,
  options: { stagingPrefix?: string; sourceColumns?: readonly string[]; columnTypes?: Readonly<Record<string, string>> } = {},
): string {
  const [srcSchema, srcTable] = mapping.source.split(".") as [string, string];
  const stagedSchema = stagedSchemaName(srcSchema, options.stagingPrefix);
  const qualified = `${quoteIdent(stagedSchema)}.${quoteIdent(srcTable)}`;

  let selectExpr = "*";
  if (options.sourceColumns && options.sourceColumns.length > 0) {
    const drops = new Set(Object.keys(mapping.dropped_columns));
    const types = options.columnTypes ?? {};
    const cols: string[] = [];
    for (const c of options.sourceColumns) {
      if (drops.has(c)) continue;
      const tgt = mapping.column_renames[c] ?? c;
      const dt = types[c];
      let expr = quoteIdent(c);
      // Preserve exact microsecond precision for timestamps (avoid JS Date millisecond truncation).
      if (dt === "timestamp with time zone") {
        expr = `to_char(${quoteIdent(c)} at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"')`;
      } else if (dt === "timestamp without time zone") {
        expr = `to_char(${quoteIdent(c)}, 'YYYY-MM-DD"T"HH24:MI:SS.US')`;
      } else if (dt === "date") {
        expr = `to_char(${quoteIdent(c)}, 'YYYY-MM-DD')`;
      }
      cols.push(expr === quoteIdent(tgt) ? expr : `${expr} as ${quoteIdent(tgt)}`);
    }
    selectExpr = cols.length > 0 ? cols.join(", ") : "*";
  }

  let where = "";
  if (mapping.splitWhen) {
    const eventsTable = `${quoteIdent(stagedSchemaName("public", options.stagingPrefix))}."events"`;
    if (mapping.source === "public.events") {
      where = mapping.splitWhen.includes("is not null") ? " where society_id is not null" : " where society_id is null";
    } else if (mapping.source === "public.event_registrations" || mapping.source === "private.event_secrets") {
      where = mapping.splitWhen.includes("is not null")
        ? ` where event_id in (select id from ${eventsTable} where society_id is not null)`
        : ` where event_id in (select id from ${eventsTable} where society_id is null)`;
    }
  }

  return `select ${selectExpr} from ${qualified}${where}`;
}

/** Generate per-service extraction SQL statements for every mapped table in `table-map.yaml`. */
export function generateServiceSql(
  doc: TableMapDoc,
  service: string,
  options: { stagingPrefix?: string } = {},
): GeneratedTableSql[] {
  return mappedTargets(doc)
    .filter((m) => m.service === service && (m.source.startsWith("public.") || m.source.startsWith("private.")))
    .map((m) => ({
      source: m.source,
      target: m.target,
      service: m.service,
      selectSql: buildExtractSql(m, options),
    }));
}

/**
 * Generates the SQL commands to initialize staging schemas for loading a `pg_dump --data-only` archive
 * before transformation, leaving production schemas untouched.
 */
export function generateStagingInitSql(stagingPrefix = "cutover_staging"): string {
  const pub = quoteIdent(`${stagingPrefix}_public`);
  const priv = quoteIdent(`${stagingPrefix}_private`);
  return [
    `create schema if not exists ${pub};`,
    `create schema if not exists ${priv};`,
  ].join("\n");
}
