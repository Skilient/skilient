import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import YAML from "yaml";
import { z } from "zod";

const SchemaTable = z.string().regex(/^[a-z_][a-z0-9_]*\.[a-z_][a-z0-9_]*$/, "expected schema.table");
const PLACEHOLDER_REASON = /^(todo|tbd|n\/a|none|dropped|unused|placeholder|wip|fixme)\.?$/i;
const DropReason = z
  .string()
  .trim()
  .min(10, "dropped column reason must explain why")
  .refine((v) => !PLACEHOLDER_REASON.test(v), "dropped column reason must not be a placeholder");

export const SplitBranch = z.discriminatedUnion("status", [
  z.object({
    when: z.string().min(1),
    status: z.literal("mapped"),
    service: z.string().min(1),
    target: SchemaTable,
    key_columns: z.array(z.string().min(1)).min(1),
    column_renames: z.record(z.string(), z.string()).optional(),
    dropped_columns: z.record(z.string(), DropReason).optional(),
    fill_columns: z.record(z.string(), z.string().min(5)).optional(),
    checksum_skip_columns: z.array(z.string().min(1)).optional(),
    transforms: z.array(z.string()).optional(),
    reversible: z.boolean().optional(),
  }),
  z.object({
    when: z.string().min(1),
    status: z.literal("dropped"),
    reason: z.string().min(5),
  }),
]);
export type SplitBranch = z.infer<typeof SplitBranch>;

export const TableMapEntry = z.discriminatedUnion("status", [
  z.object({
    source: SchemaTable,
    status: z.literal("mapped"),
    service: z.string().min(1),
    target: SchemaTable,
    key_columns: z.array(z.string().min(1)).min(1),
    column_renames: z.record(z.string(), z.string()).optional(),
    dropped_columns: z.record(z.string(), DropReason).optional(),
    fill_columns: z.record(z.string(), z.string().min(5)).optional(),
    checksum_skip_columns: z.array(z.string().min(1)).optional(),
    transforms: z.array(z.string()).optional(),
    extra_targets: z.array(SchemaTable).optional(),
    copies: z.array(SchemaTable).optional(),
    reversible: z.boolean().optional(),
    notes: z.string().optional(),
  }),
  z.object({
    source: SchemaTable,
    status: z.literal("split"),
    splits: z.array(SplitBranch).min(2),
    notes: z.string().optional(),
  }),
  z.object({
    source: SchemaTable,
    status: z.literal("dropped"),
    reason: z.string().min(5),
    dropped_in_migration: z.string().optional(),
  }),
]);
export type TableMapEntry = z.infer<typeof TableMapEntry>;

export const CronMapEntry = z.union([
  z.object({ source: z.string().min(1), owner: z.string().min(1), name: z.string().min(1) }),
  z.object({ source: z.string().min(1), dropped: z.literal(true), reason: z.string().min(5) }),
]);
export type CronMapEntry = z.infer<typeof CronMapEntry>;

export const QueueMapEntry = z.object({
  queue: z.string().min(1),
  owner: z.string().min(1),
  kind: z.string().min(1),
});
export type QueueMapEntry = z.infer<typeof QueueMapEntry>;

export const TableMapDoc = z.object({
  version: z.literal(1),
  summary: z.object({
    supabase_migration_tables: z.number().int().positive(),
    platform_source_tables: z.number().int().nonnegative(),
    mapped: z.number().int().nonnegative(),
    split: z.number().int().nonnegative(),
    dropped: z.number().int().nonnegative(),
  }),
  import_order: z.array(z.string().min(1)).min(1),
  tables: z.array(TableMapEntry).min(1),
  cron_map: z.array(CronMapEntry).min(1),
  queue_map: z.array(QueueMapEntry).min(1),
});
export type TableMapDoc = z.infer<typeof TableMapDoc>;

export function repoRoot(): string {
  return resolve(dirname(fileURLToPath(import.meta.url)), "../../..");
}

export function defaultTableMapPath(): string {
  return join(repoRoot(), "tools/cutover/table-map.yaml");
}

export function loadTableMap(filePath = defaultTableMapPath()): TableMapDoc {
  const raw = readFileSync(filePath, "utf8");
  const parsed = YAML.parse(raw);
  return TableMapDoc.parse(parsed);
}

/** Column metadata parsed from plain SQL migrations (final state after all CREATE/ALTER/DROP). */
export interface ParsedColumn {
  name: string;
  notNull: boolean;
  hasDefault: boolean;
  isGenerated: boolean;
  isIdentity: boolean;
}

function stripSqlComments(sql: string): string {
  return sql.replace(/\/\*[\s\S]*?\*\//g, "").replace(/--[^\n]*/g, "");
}

function splitTopLevelCommas(body: string): string[] {
  const parts: string[] = [];
  let part = "";
  let depth = 0;
  let inStr = false;
  for (let i = 0; i < body.length; i++) {
    const ch = body[i]!;
    if (ch === "'") {
      if (inStr && body[i + 1] === "'") {
        part += "''";
        i++;
        continue;
      }
      inStr = !inStr;
    } else if (!inStr) {
      if (ch === "(") depth++;
      else if (ch === ")") depth--;
      else if (ch === "," && depth === 0) {
        parts.push(part.trim());
        part = "";
        continue;
      }
    }
    part += ch;
  }
  if (part.trim()) parts.push(part.trim());
  return parts;
}

function parseColumnDef(def: string): ParsedColumn | null {
  const m = /^"?([a-z_][a-z0-9_]*)"?\s+([\s\S]+)$/i.exec(def.trim());
  if (!m) return null;
  const name = m[1]!.toLowerCase();
  const rest = m[2]!;
  const isGenerated = /\bgenerated\s+always\s+as\s*\(/i.test(rest);
  const isIdentity = /\bgenerated\s+(?:always|by\s+default)\s+as\s+identity\b/i.test(rest) || /\b(?:big|small)?serial\b/i.test(rest);
  const hasDefault = /\bdefault\b/i.test(rest) || isIdentity;
  const notNull = /\bnot\s+null\b/i.test(rest) || /\bprimary\s+key\b/i.test(rest);
  return { name, notNull, hasDefault, isGenerated, isIdentity };
}

/**
 * Parse every table's final column definitions from an ordered list of SQL migration files,
 * applying `CREATE TABLE`, `ALTER TABLE ADD/DROP/RENAME/ALTER COLUMN`, and `DROP TABLE`.
 */
export function parseSqlTableColumns(files: readonly string[], defaultSchema: string): Map<string, Map<string, ParsedColumn>> {
  const tables = new Map<string, Map<string, ParsedColumn>>();
  for (const f of files) {
    const raw = stripSqlComments(readFileSync(f, "utf8"));
    const createRe =
      /create\s+(?:unlogged\s+)?table\s+(?:if\s+not\s+exists\s+)?(?:(?:"?([a-z_][a-z0-9_]*)"?)\.)?"?([a-z_][a-z0-9_]*)"?\s*\(/gi;
    let m: RegExpExecArray | null;
    while ((m = createRe.exec(raw))) {
      const schema = (m[1] ?? defaultSchema).toLowerCase();
      const name = m[2]!.toLowerCase();
      const key = `${schema}.${name}`;
      let depth = 1;
      let i = m.index + m[0].length;
      let inStr = false;
      while (i < raw.length && depth > 0) {
        if (raw[i] === "'") {
          if (inStr && raw[i + 1] === "'") {
            i += 2;
            continue;
          }
          inStr = !inStr;
        } else if (!inStr) {
          if (raw[i] === "(") depth++;
          else if (raw[i] === ")") depth--;
        }
        i++;
      }
      const body = raw.slice(m.index + m[0].length, i - 1);
      const cols = tables.get(key) ?? new Map<string, ParsedColumn>();
      const pkCols: string[] = [];
      for (const p of splitTopLevelCommas(body)) {
        const pkm = /^(?:constraint\s+\S+\s+)?primary\s+key\s*\(([^)]+)\)/i.exec(p);
        if (pkm) {
          for (const c of pkm[1]!.split(",")) pkCols.push(c.trim().replace(/"/g, "").toLowerCase());
          continue;
        }
        if (/^(constraint|primary|unique|foreign|check|exclude)\b/i.test(p)) continue;
        const col = parseColumnDef(p);
        if (col) cols.set(col.name, col);
      }
      for (const pc of pkCols) {
        const hit = cols.get(pc);
        if (hit) hit.notNull = true;
      }
      tables.set(key, cols);
    }

    const alterRe =
      /alter\s+table\s+(?:if\s+exists\s+)?(?:only\s+)?(?:(?:"?([a-z_][a-z0-9_]*)"?)\.)?"?([a-z_][a-z0-9_]*)"?\s+([\s\S]*?);/gi;
    while ((m = alterRe.exec(raw))) {
      const key = `${(m[1] ?? defaultSchema).toLowerCase()}.${m[2]!.toLowerCase()}`;
      const cols = tables.get(key);
      if (!cols) continue;
      for (const act of splitTopLevelCommas(m[3]!)) {
        let am: RegExpExecArray | null;
        if ((am = /^add\s+(?:column\s+)?(?:if\s+not\s+exists\s+)?(?!(?:constraint|primary|unique|foreign|check)\b)([\s\S]+)$/i.exec(act))) {
          const col = parseColumnDef(am[1]!);
          if (col) cols.set(col.name, col);
        } else if ((am = /^drop\s+column\s+(?:if\s+exists\s+)?"?([a-z_][a-z0-9_]*)"?/i.exec(act))) {
          cols.delete(am[1]!.toLowerCase());
        } else if ((am = /^rename\s+column\s+"?([a-z_][a-z0-9_]*)"?\s+to\s+"?([a-z_][a-z0-9_]*)"?/i.exec(act))) {
          const from = am[1]!.toLowerCase();
          const to = am[2]!.toLowerCase();
          const prev = cols.get(from);
          if (prev) {
            cols.delete(from);
            cols.set(to, { ...prev, name: to });
          }
        } else if ((am = /^alter\s+(?:column\s+)?"?([a-z_][a-z0-9_]*)"?\s+([\s\S]+)$/i.exec(act))) {
          const prev = cols.get(am[1]!.toLowerCase());
          if (prev) {
            const action = am[2]!;
            if (/set\s+not\s+null/i.test(action)) prev.notNull = true;
            if (/drop\s+not\s+null/i.test(action)) prev.notNull = false;
            if (/set\s+default/i.test(action)) prev.hasDefault = true;
            if (/drop\s+default/i.test(action)) prev.hasDefault = false;
            if (/add\s+generated\s+(?:always|by\s+default)\s+as\s+identity/i.test(action)) {
              prev.isIdentity = true;
              prev.hasDefault = true;
            }
          }
        } else if ((am = /^add\s+(?:constraint\s+\S+\s+)?primary\s+key\s*\(([^)]+)\)/i.exec(act))) {
          for (const c of am[1]!.split(",")) {
            const hit = cols.get(c.trim().replace(/"/g, "").toLowerCase());
            if (hit) hit.notNull = true;
          }
        }
      }
    }

    for (const dm of raw.matchAll(/drop\s+table\s+(?:if\s+exists\s+)?(?:(?:"?([a-z_][a-z0-9_]*)"?)\.)?"?([a-z_][a-z0-9_]*)"?/gi)) {
      tables.delete(`${(dm[1] ?? defaultSchema).toLowerCase()}.${dm[2]!.toLowerCase()}`);
    }
  }
  return tables;
}

export function scanSupabaseTableColumns(root = repoRoot()): Map<string, Map<string, ParsedColumn>> {
  const dir = join(root, "apps/web/supabase/migrations");
  const files = readdirSync(dir)
    .filter((f) => f.endsWith(".sql"))
    .sort()
    .map((f) => join(dir, f));
  return parseSqlTableColumns(files, "public");
}

export function scanServiceTableColumns(root = repoRoot()): Map<string, Map<string, ParsedColumn>> {
  const servicesDir = join(root, "services");
  const out = new Map<string, Map<string, ParsedColumn>>();
  for (const svc of readdirSync(servicesDir).sort()) {
    const mdir = join(servicesDir, svc, "migrations");
    if (!existsSync(mdir)) continue;
    const files = readdirSync(mdir)
      .filter((f) => f.endsWith(".sql"))
      .sort()
      .map((f) => join(mdir, f));
    for (const [k, v] of parseSqlTableColumns(files, svc)) out.set(k, v);
  }
  return out;
}

/**
 * Extract every table created in `apps/web/supabase/migrations/*.sql` (both live and later-dropped tables),
 * plus which tables were dropped in a later migration, plus all pgmq queues and pg_cron jobs.
 */
export function scanSupabaseMigrations(root = repoRoot()): {
  allTables: Set<string>;
  droppedInMigration: Map<string, string>;
  liveTables: Set<string>;
  pgmqQueues: Set<string>;
  cronJobs: Set<string>;
} {
  const dir = join(root, "apps/web/supabase/migrations");
  const files = readdirSync(dir).filter((f) => f.endsWith(".sql")).sort();
  const allTables = new Set<string>();
  const droppedInMigration = new Map<string, string>();
  const pgmqQueues = new Set<string>();
  const cronJobs = new Set<string>();

  for (const f of files) {
    const raw = readFileSync(join(dir, f), "utf8");
    const sql = stripSqlComments(raw);
    for (const m of sql.matchAll(
      /create\s+(?:unlogged\s+)?table\s+(?:if\s+not\s+exists\s+)?(?:(?:"?([a-z_][a-z0-9_]*)"?)\.)?"?([a-z_][a-z0-9_]*)"?/gi,
    )) {
      const schema = (m[1] ?? "public").toLowerCase();
      const name = m[2]!.toLowerCase();
      allTables.add(`${schema}.${name}`);
    }
    for (const m of sql.matchAll(
      /drop\s+table\s+(?:if\s+exists\s+)?(?:(?:"?([a-z_][a-z0-9_]*)"?)\.)?"?([a-z_][a-z0-9_]*)"?/gi,
    )) {
      const schema = (m[1] ?? "public").toLowerCase();
      const name = m[2]!.toLowerCase();
      droppedInMigration.set(`${schema}.${name}`, f);
    }
    for (const m of raw.matchAll(/pgmq\.create(?:_non_partitioned)?\(\s*'([^']+)'/gi)) {
      pgmqQueues.add(m[1]!);
    }
    for (const m of raw.matchAll(/cron\.schedule\(\s*'([^']+)'/gi)) {
      cronJobs.add(m[1]!);
    }
  }
  const liveTables = new Set([...allTables].filter((t) => !droppedInMigration.has(t)));
  return { allTables, droppedInMigration, liveTables, pgmqQueues, cronJobs };
}

/** Extract every `<service>.<table>` defined across `services/<name>/migrations/*.sql`. */
export function scanServiceTables(root = repoRoot()): Set<string> {
  return new Set(scanServiceTableColumns(root).keys());
}

/** Flatten all mapped target entries (including mapped branches of split tables). */
export interface MappedTarget {
  source: string;
  service: string;
  target: string;
  key_columns: string[];
  column_renames: Record<string, string>;
  dropped_columns: Record<string, string>;
  fill_columns: Record<string, string>;
  checksum_skip_columns: string[];
  transforms: string[];
  extra_targets: string[];
  copies: string[];
  reversible: boolean;
  splitWhen?: string;
}

export function mappedTargets(doc: TableMapDoc): MappedTarget[] {
  const out: MappedTarget[] = [];
  for (const e of doc.tables) {
    if (e.status === "mapped") {
      out.push({
        source: e.source,
        service: e.service,
        target: e.target,
        key_columns: e.key_columns,
        column_renames: e.column_renames ?? {},
        dropped_columns: e.dropped_columns ?? {},
        fill_columns: e.fill_columns ?? {},
        checksum_skip_columns: e.checksum_skip_columns ?? [],
        transforms: e.transforms ?? [],
        extra_targets: e.extra_targets ?? [],
        copies: e.copies ?? [],
        reversible: e.reversible ?? true,
      });
    } else if (e.status === "split") {
      for (const b of e.splits) {
        if (b.status === "mapped") {
          out.push({
            source: e.source,
            service: b.service,
            target: b.target,
            key_columns: b.key_columns,
            column_renames: b.column_renames ?? {},
            dropped_columns: b.dropped_columns ?? {},
            fill_columns: b.fill_columns ?? {},
            checksum_skip_columns: b.checksum_skip_columns ?? [],
            transforms: b.transforms ?? [],
            extra_targets: [],
            copies: [],
            reversible: b.reversible ?? true,
            splitWhen: b.when,
          });
        }
      }
    }
  }
  return out;
}

/**
 * Validate column coverage for a single mapped/split entry against parsed source & target schemas.
 * Returns a list of human-readable error strings (empty when completely covered).
 */
export function validateTableColumns(
  m: MappedTarget,
  sourceCols: ReadonlyMap<string, ParsedColumn> | undefined,
  targetCols: ReadonlyMap<string, ParsedColumn> | undefined,
): string[] {
  const errors: string[] = [];
  if (!targetCols) {
    errors.push(`${m.source} -> ${m.target}: target table missing in service migrations`);
    return errors;
  }

  for (const [srcCol, tgtCol] of Object.entries(m.column_renames)) {
    if (sourceCols && !sourceCols.has(srcCol)) {
      errors.push(`${m.source} -> ${m.target}: column_renames references non-existent source column '${srcCol}'`);
    }
    if (!targetCols.has(tgtCol)) {
      errors.push(`${m.source} -> ${m.target}: column_renames references non-existent target column '${tgtCol}'`);
    }
  }

  for (const skipCol of m.checksum_skip_columns) {
    if (!targetCols.has(skipCol)) {
      errors.push(`${m.source} -> ${m.target}: checksum_skip_columns references non-existent target column '${skipCol}'`);
    }
  }

  for (const fillCol of Object.keys(m.fill_columns)) {
    if (!targetCols.has(fillCol)) {
      errors.push(`${m.source} -> ${m.target}: fill_columns references non-existent target column '${fillCol}'`);
    }
  }

  if (!sourceCols) return errors;

  for (const dropCol of Object.keys(m.dropped_columns)) {
    if (!sourceCols.has(dropCol)) {
      errors.push(`${m.source} -> ${m.target}: dropped_columns references non-existent source column '${dropCol}'`);
    }
  }

  const mappedTargetsSet = new Set<string>();
  for (const [colName, colInfo] of sourceCols) {
    if (colInfo.isGenerated) continue;
    if (Object.hasOwn(m.dropped_columns, colName)) continue;
    const tgtName = m.column_renames[colName] ?? colName;
    if (targetCols.has(tgtName)) {
      mappedTargetsSet.add(tgtName);
    } else {
      errors.push(
        `${m.source} -> ${m.target}: source column '${colName}' is neither mapped to target nor listed in dropped_columns`,
      );
    }
  }

  for (const [colName, colInfo] of targetCols) {
    if (colInfo.isGenerated || colInfo.isIdentity) continue;
    if (colInfo.notNull && !colInfo.hasDefault && !mappedTargetsSet.has(colName) && !Object.hasOwn(m.fill_columns, colName)) {
      errors.push(
        `${m.source} -> ${m.target}: target NOT NULL column '${colName}' (no default) has no mapped source column or fill_columns rule`,
      );
    }
  }

  return errors;
}
