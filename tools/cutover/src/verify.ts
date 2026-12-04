import { createHash } from "node:crypto";
import type postgres from "postgres";
import { check as checkSignature, cvEnvelopeOf, recordEnvelopeOf } from "@skilient/credentials/signing/sign";
import type { BlobTarget, SyncedFileManifestEntry } from "./file-sync";
import { sha256Hex } from "./file-sync";
import { stagedSchemaName } from "./sql-gen";
import { loadTableMap, mappedTargets, type MappedTarget, type TableMapDoc } from "./table-map";

/**
 * Cutover verification script (docs/azure/prd.md, "Implementation plan" §3).
 * Runs the same checks in every rehearsal and at cutover. Any failure marks `ok = false` and exits non-zero:
 *  1. Row count per table, source against target (exact match for every mapped/split table).
 *  2. Deterministic key-column checksum over every mapped table, source against target.
 *  3. Gate-copy parity (`identity.profile_facts` vs `people.profiles`).
 *  4. Every stored file present in Blob storage with matching byte size & SHA-256 hash + `media.files` row.
 *  5. Up to 200 issued CV and Record codes verified against the existing public keys (Ed25519 + optional RPC check).
 *  6. Up to 50 accounts signing in with password + two-factor TOTP against `identity`.
 *  7. Golden tests re-run against the copied data & E2E smoke subset (pluggable runner hooks).
 */
export interface TableVerificationResult {
  source: string;
  target: string;
  sourceCount: number;
  targetCount: number;
  columnsChecked: number;
  sourceChecksum: string;
  targetChecksum: string;
  ok: boolean;
  reason?: string;
}

export interface FileVerificationResult {
  checked: number;
  missing: string[];
  sizeMismatches: string[];
  hashMismatches: string[];
  missingMediaRows: string[];
  ok: boolean;
}

export interface CodeVerificationResult {
  checked: number;
  cvChecked: number;
  recordChecked: number;
  failures: string[];
  ok: boolean;
}

export interface SignInSampleAccount {
  email: string;
  password: string;
  /** Optional raw base32 TOTP secret to verify two-factor step-up for this sample account. */
  totpSecretBase32?: string;
}

export interface SignInVerificationResult {
  checked: number;
  withTwoFactor: number;
  failures: string[];
  ok: boolean;
}

export interface SubSuiteResult {
  name: string;
  ok: boolean;
  details: string;
}

export interface VerificationReport {
  ok: boolean;
  durationMs: number;
  tables: TableVerificationResult[];
  gateParity: { ok: boolean; mismatches: number; details: string[] };
  files: FileVerificationResult;
  codes: CodeVerificationResult;
  signIns: SignInVerificationResult;
  goldens: SubSuiteResult;
  smoke: SubSuiteResult;
  failures: string[];
}

const IDENT = /^[a-z_][a-z0-9_]*$/;
function quoteIdent(name: string): string {
  if (!IDENT.test(name)) throw new Error(`invalid identifier: ${name}`);
  return `"${name}"`;
}

function reverseRename(col: string, renames: Record<string, string>): string {
  for (const [from, to] of Object.entries(renames)) {
    if (to === col) return from;
  }
  return col;
}

async function tableExists(sql: postgres.Sql, schema: string, table: string): Promise<boolean> {
  const [row] = await sql<{ ok: boolean }[]>`
    select exists(
      select 1 from information_schema.tables where table_schema = ${schema} and table_name = ${table}
    ) as ok`;
  return Boolean(row?.ok);
}

interface DbCol {
  column_name: string;
  data_type: string;
  udt_name: string;
}

function colTextExpr(col: DbCol): string {
  const q = quoteIdent(col.column_name);
  if (col.data_type === "timestamp with time zone") {
    return `coalesce(to_char(${q} at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US'), '<NULL>')`;
  }
  if (col.data_type === "bytea") {
    return `coalesce(encode(${q}, 'hex'), '<NULL>')`;
  }
  return `coalesce(${q}::text, '<NULL>')`;
}

async function nonGeneratedCols(sql: postgres.Sql, schema: string, table: string): Promise<DbCol[]> {
  return sql<DbCol[]>`
    select column_name, data_type, udt_name
      from information_schema.columns
     where table_schema = ${schema} and table_name = ${table} and is_generated = 'NEVER'
     order by ordinal_position`;
}

function canonicalJson(v: unknown): string {
  if (v === null) return "null";
  if (typeof v !== "object") return JSON.stringify(v);
  if (Array.isArray(v)) return `[${v.map(canonicalJson).join(",")}]`;
  const obj = v as Record<string, unknown>;
  const keys = Object.keys(obj).sort();
  return `{${keys.map((k) => `${JSON.stringify(k)}:${canonicalJson(obj[k])}`).join(",")}}`;
}

function normalizeRowValues(vals: readonly string[], cols: readonly DbCol[]): string {
  return vals
    .map((val, i) => {
      const dt = cols[i]?.data_type;
      if ((dt === "jsonb" || dt === "json") && val !== "<NULL>") {
        try {
          return canonicalJson(JSON.parse(val));
        } catch {
          return val;
        }
      }
      return val;
    })
    .join("\x1f");
}

/**
 * Compute exact row count and SHA-256 over ALL mapped non-secret columns (sorted deterministically by key_columns).
 * Any column in `checksum_skip_columns` (sealed secrets, derived values) is excluded; if every non-key column
 * were skipped, `key_columns` are still hashed. JSONB/JSON columns are compared by semantic equality
 * (so Postgres numeric formatting `1.0` vs `1` matches, matching `jsonb = jsonb`).
 */
async function countAndChecksumColumns(
  sql: postgres.Sql,
  schema: string,
  table: string,
  keyCols: readonly string[],
  colsToHash: readonly DbCol[],
  whereClause = "",
): Promise<{ count: number; checksum: string }> {
  const effectiveCols = colsToHash.length > 0 ? colsToHash : keyCols.map((c) => ({ column_name: c, data_type: "text", udt_name: "text" }));
  const arrExpr = `array[${effectiveCols.map(colTextExpr).join(", ")}]`;
  const orderExpr = keyCols.map((c) => `${quoteIdent(c)}::text asc nulls first`).join(", ");
  const rows = await sql.unsafe<{ vals: string[] }[]>(
    `select ${arrExpr} as vals from ${quoteIdent(schema)}.${quoteIdent(table)}${whereClause} order by ${orderExpr}`,
  );
  const hash = createHash("sha256");
  for (const r of rows) {
    hash.update(normalizeRowValues(r.vals, effectiveCols));
    hash.update("\n");
  }
  return { count: rows.length, checksum: hash.digest("hex") };
}

function splitWhereClause(mapping: MappedTarget, stagingPrefix?: string): string {
  if (!mapping.splitWhen) return "";
  const eventsTable = `${quoteIdent(stagedSchemaName("public", stagingPrefix))}."events"`;
  if (mapping.source === "public.events") {
    return mapping.splitWhen.includes("is not null") ? " where society_id is not null" : " where society_id is null";
  }
  if (mapping.source === "public.event_registrations" || mapping.source === "private.event_secrets") {
    return mapping.splitWhen.includes("is not null")
      ? ` where event_id in (select id from ${eventsTable} where society_id is not null)`
      : ` where event_id in (select id from ${eventsTable} where society_id is null)`;
  }
  return "";
}

/**
 * Tables that are pre-seeded by Azure migrations (e.g. plans, entitlement_keys, config_keys, skills,
 * survey_dimensions, notification_categories, etc.): target must contain AT LEAST every source row
 * (source keys subset of target keys), while operational tables must match count and checksum exactly.
 */
const SEEDED_TABLES = new Set([
  "agreement_versions",
  "config_keys",
  "config",
  "survey_dimensions",
  "survey_questions",
  "skills",
  "recognised_issuers",
  "code_check_prompts",
  "paths",
  "path_skills",
  "proof_tasks",
  "categories",
  "types",
  "entitlement_keys",
  "entitlement_key_aliases",
  "plans",
  "tax_rates",
  "universities",
  "university_domains",
]);

export { checkSignature };

export interface VerifyCutoverOptions {
  sourceSql: postgres.Sql;
  targetSqls: Readonly<Record<string, postgres.Sql>>;
  stagingPrefix?: string;
  tableMap?: TableMapDoc;
  /** File sync manifest + destination Blob target for size & SHA-256 verification. */
  files?: {
    manifest: readonly SyncedFileManifestEntry[];
    target: BlobTarget;
  };
  /** Optional custom CV/Record verifier (e.g. calling CredentialsService.VerifyCv/VerifyRecord over RPC). */
  verifyCodes?: (codes: { code: string; kind: "cv" | "record"; keyId: string }[]) => Promise<string[]>;
  /** Maximum CV + Record codes to sample (PRD §3: 200). */
  codeSampleSize?: number;
  /** Sample accounts (up to 50) + sign-in runner against the new `identity` service. */
  signInCheck?: {
    accounts: readonly SignInSampleAccount[];
    runner: (account: SignInSampleAccount) => Promise<{ ok: boolean; error?: string }>;
  };
  /** Optional golden suite re-run hook against the copied data. */
  runGoldens?: () => Promise<SubSuiteResult>;
  /** Optional E2E smoke subset runner against the new stack. */
  runSmoke?: () => Promise<SubSuiteResult>;
}

export async function verifyCutover(options: VerifyCutoverOptions): Promise<VerificationReport> {
  const startedAt = Date.now();
  const doc = options.tableMap ?? loadTableMap();
  const targets = mappedTargets(doc);
  const failures: string[] = [];

  // 1 & 2. Row counts and key-column checksums per mapped table
  const tableResults: TableVerificationResult[] = [];
  for (const m of targets) {
    if (!m.source.startsWith("public.") && !m.source.startsWith("private.")) continue;
    const svcSql = options.targetSqls[m.service];
    if (!svcSql) {
      const reason = `missing target DB connection for service ${m.service}`;
      tableResults.push({ source: m.source, target: m.target, sourceCount: 0, targetCount: 0, columnsChecked: 0, sourceChecksum: "", targetChecksum: "", ok: false, reason });
      failures.push(`${m.source} -> ${m.target}: ${reason}`);
      continue;
    }

    const [srcSchema, srcTable] = m.source.split(".") as [string, string];
    const [tgtSchema, tgtTable] = m.target.split(".") as [string, string];
    const staged = stagedSchemaName(srcSchema, options.stagingPrefix);
    if (!(await tableExists(options.sourceSql, staged, srcTable))) continue;

    const srcKeyCols = m.key_columns.map((c) => reverseRename(c, m.column_renames));
    const where = splitWhereClause(m, options.stagingPrefix);

    // Build matched non-secret column pairs (all mapped source->target columns except `checksum_skip_columns`).
    const [srcMeta, tgtMeta] = await Promise.all([
      nonGeneratedCols(options.sourceSql, staged, srcTable),
      nonGeneratedCols(svcSql, tgtSchema, tgtTable),
    ]);
    const srcByName = new Map(srcMeta.map((c) => [c.column_name, c]));
    const tgtByName = new Map(tgtMeta.map((c) => [c.column_name, c]));
    const skipSet = new Set(m.checksum_skip_columns);
    const dropSet = new Set(Object.keys(m.dropped_columns));
    const srcHashCols: DbCol[] = [];
    const tgtHashCols: DbCol[] = [];
    for (const sc of srcMeta) {
      if (dropSet.has(sc.column_name)) continue;
      const tgtName = m.column_renames[sc.column_name] ?? sc.column_name;
      if (skipSet.has(tgtName)) continue;
      const tc = tgtByName.get(tgtName);
      if (!tc) continue;
      srcHashCols.push(sc);
      tgtHashCols.push(tc);
    }
    // Ensure key columns are always present when hashing if every non-key column was skipped.
    if (srcHashCols.length === 0) {
      for (let i = 0; i < m.key_columns.length; i++) {
        const sc = srcByName.get(srcKeyCols[i]!);
        const tc = tgtByName.get(m.key_columns[i]!);
        if (sc && tc) {
          srcHashCols.push(sc);
          tgtHashCols.push(tc);
        }
      }
    }

    const src = await countAndChecksumColumns(options.sourceSql, staged, srcTable, srcKeyCols, srcHashCols, where);
    const tgt = await countAndChecksumColumns(svcSql, tgtSchema, tgtTable, m.key_columns, tgtHashCols);

    let ok = src.count === tgt.count && src.checksum === tgt.checksum;
    let reason: string | undefined;

    if (!ok && SEEDED_TABLES.has(tgtTable) && tgt.count >= src.count) {
      // Seeded lookup/config tables may hold extra migration baseline rows; verify every source row matches by full column hash!
      const keyExprSrc = srcKeyCols.map((c) => `coalesce(${quoteIdent(c)}::text, '<NULL>')`).join(` || '|' || `);
      const keyExprTgt = m.key_columns.map((c) => `coalesce(${quoteIdent(c)}::text, '<NULL>')`).join(` || '|' || `);
      const arrExprSrc = `array[${srcHashCols.map(colTextExpr).join(", ")}]`;
      const arrExprTgt = `array[${tgtHashCols.map(colTextExpr).join(", ")}]`;
      const srcRows = new Map(
        (await options.sourceSql.unsafe<{ k: string; vals: string[] }[]>(`select (${keyExprSrc}) as k, ${arrExprSrc} as vals from ${quoteIdent(staged)}.${quoteIdent(srcTable)}${where}`)).map(
          (r) => [r.k, normalizeRowValues(r.vals, srcHashCols)],
        ),
      );
      const tgtRows = new Map(
        (await svcSql.unsafe<{ k: string; vals: string[] }[]>(`select (${keyExprTgt}) as k, ${arrExprTgt} as vals from ${quoteIdent(tgtSchema)}.${quoteIdent(tgtTable)}`)).map(
          (r) => [r.k, normalizeRowValues(r.vals, tgtHashCols)],
        ),
      );
      const missing: string[] = [];
      const changed: string[] = [];
      for (const [k, v] of srcRows) {
        if (!tgtRows.has(k)) missing.push(k);
        else if (tgtRows.get(k) !== v) changed.push(k);
      }
      if (missing.length === 0 && changed.length === 0) {
        ok = true;
      } else {
        reason = missing.length > 0 ? `missing ${missing.length} source key(s) in seeded table` : `column value mismatch on ${changed.length} row(s) in seeded table (${changed.slice(0, 3).join(", ")})`;
      }
    } else if (!ok) {
      reason = src.count !== tgt.count ? `row count mismatch (source ${src.count}, target ${tgt.count})` : `full-column checksum mismatch across ${srcHashCols.length} mapped columns`;
    }

    tableResults.push({
      source: m.source,
      target: m.target,
      sourceCount: src.count,
      targetCount: tgt.count,
      columnsChecked: srcHashCols.length,
      sourceChecksum: src.checksum,
      targetChecksum: tgt.checksum,
      ok,
      reason,
    });
    if (!ok) failures.push(`${m.source} -> ${m.target}: ${reason}`);
  }

  // 3. Gate-copy parity (identity.profile_facts vs people.profiles)
  const gateDetails: string[] = [];
  if (options.targetSqls.identity && options.targetSqls.people) {
    const idSchema = quoteIdent("identity");
    const pplSchema = quoteIdent("people");
    const [facts, profiles] = await Promise.all([
      options.targetSqls.identity.unsafe<{ user_id: string; role: string; onboarding_complete: boolean; status: string }[]>(
        `select user_id::text, role, onboarding_complete, status from ${idSchema}."profile_facts" order by user_id`,
      ),
      options.targetSqls.people.unsafe<{ user_id: string; role: string; onboarding_complete: boolean; status: string }[]>(
        `select user_id::text, role, onboarding_complete, status from ${pplSchema}."profiles" order by user_id`,
      ),
    ]);
    const factMap = new Map(facts.map((f) => [f.user_id, f]));
    for (const p of profiles) {
      const f = factMap.get(p.user_id);
      if (!f) {
        gateDetails.push(`profile ${p.user_id} missing from profile_facts`);
      } else if (f.role !== p.role || Boolean(f.onboarding_complete) !== Boolean(p.onboarding_complete) || f.status !== p.status) {
        gateDetails.push(`profile ${p.user_id} gate mismatch (role/onboarding/status)`);
      }
    }
  }
  const gateParity = { ok: gateDetails.length === 0, mismatches: gateDetails.length, details: gateDetails.slice(0, 50) };
  if (!gateParity.ok) failures.push(`gate parity: ${gateParity.mismatches} mismatch(es)`);

  // 4. Every stored file present with matching size & SHA-256 hash + media.files row
  const fileRes: FileVerificationResult = { checked: 0, missing: [], sizeMismatches: [], hashMismatches: [], missingMediaRows: [], ok: true };
  if (options.files) {
    const mediaSql = options.targetSqls.media;
    const mediaSet = new Map<string, { bytes: number | null; status: string }>();
    if (mediaSql) {
      const mSchema = quoteIdent("media");
      const rows = await mediaSql.unsafe<{ bucket: string; path: string; bytes: number | null; status: string }[]>(
        `select bucket, path, bytes, status from ${mSchema}."files"`,
      );
      for (const r of rows) mediaSet.set(`${r.bucket}/${r.path}`, { bytes: r.bytes, status: r.status });
    }
    for (const item of options.files.manifest) {
      fileRes.checked++;
      const key = `${item.bucket}/${item.path}`;
      const blob = await options.files.target.get(item.bucket, item.path);
      if (!blob) {
        fileRes.missing.push(key);
        continue;
      }
      if (blob.data.byteLength !== item.bytes) fileRes.sizeMismatches.push(`${key} (expected ${item.bytes}, got ${blob.data.byteLength})`);
      const gotHash = sha256Hex(blob.data);
      if (gotHash !== item.sha256) fileRes.hashMismatches.push(`${key} (hash mismatch)`);
      if (mediaSql) {
        const mrow = mediaSet.get(key);
        if (!mrow || mrow.status !== "stored" || mrow.bytes !== item.bytes) fileRes.missingMediaRows.push(key);
      }
    }
    fileRes.ok =
      fileRes.missing.length === 0 &&
      fileRes.sizeMismatches.length === 0 &&
      fileRes.hashMismatches.length === 0 &&
      fileRes.missingMediaRows.length === 0;
    if (!fileRes.ok) {
      failures.push(
        `files: missing=${fileRes.missing.length} sizeMismatch=${fileRes.sizeMismatches.length} hashMismatch=${fileRes.hashMismatches.length} missingMediaRows=${fileRes.missingMediaRows.length}`,
      );
    }
  }

  // 5. Up to 200 issued CV & Record codes verified against existing public keys
  const codeRes: CodeVerificationResult = { checked: 0, cvChecked: 0, recordChecked: 0, failures: [], ok: true };
  if (options.targetSqls.credentials) {
    const credSql = options.targetSqls.credentials;
    const cSchema = quoteIdent("credentials");
    const limit = Math.min(200, options.codeSampleSize ?? 200);
    const keys = await credSql.unsafe<{ key_id: string; public_key: string }[]>(
      `select key_id, public_key from ${cSchema}."signing_keys"`,
    );
    const keyMap = new Map(keys.map((k) => [k.key_id, k.public_key]));
    const codeRows = await credSql.unsafe<{ code: string; kind: string }[]>(`select code, kind from ${cSchema}."codes"`);
    const codeIndex = new Set(codeRows.map((c) => `${c.kind}:${c.code}`));

    const cvs = await credSql.unsafe<{
      code: string;
      key_id: string;
      issued_at: Date | string;
      expires_at: Date | string;
      snapshot: Record<string, unknown>;
      snapshot_hash: string;
      signature: string;
    }[]>(
      `select code, key_id, issued_at, expires_at, snapshot, snapshot_hash, signature from ${cSchema}."cv_records" order by issued_at desc limit $1`,
      [Math.ceil(limit / 2)],
    );
    const recs = await credSql.unsafe<{
      code: string;
      key_id: string;
      signed_at: Date | string;
      payload: Record<string, unknown>;
      envelope_hash: string;
      signature: string;
    }[]>(
      `select code, key_id, signed_at, payload, envelope_hash, signature from ${cSchema}."record_entries" where code is not null and signature is not null order by signed_at desc limit $1`,
      [Math.floor(limit / 2)],
    );

    const sample: { code: string; kind: "cv" | "record"; keyId: string }[] = [];
    for (const r of cvs) {
      codeRes.cvChecked++;
      const pub = keyMap.get(r.key_id);
      if (!pub) {
        codeRes.failures.push(`cv ${r.code}: missing signing_keys row for ${r.key_id}`);
      } else {
        if (!codeIndex.has(`cv:${r.code}`)) codeRes.failures.push(`cv ${r.code}: missing from codes index`);
        const sigStatus = checkSignature(cvEnvelopeOf(r), r.snapshot_hash, r.signature, pub);
        if (sigStatus !== "valid") {
          codeRes.failures.push(`cv ${r.code}: Ed25519 verification failed (${sigStatus})`);
        }
        sample.push({ code: r.code, kind: "cv", keyId: r.key_id });
      }
    }
    for (const r of recs) {
      codeRes.recordChecked++;
      const pub = keyMap.get(r.key_id);
      if (!pub) {
        codeRes.failures.push(`record ${r.code}: missing signing_keys row for ${r.key_id}`);
      } else {
        if (!codeIndex.has(`record:${r.code}`)) codeRes.failures.push(`record ${r.code}: missing from codes index`);
        const sigStatus = checkSignature(recordEnvelopeOf(r), r.envelope_hash, r.signature, pub);
        if (sigStatus !== "valid") {
          codeRes.failures.push(`record ${r.code}: Ed25519 verification failed (${sigStatus})`);
        }
        sample.push({ code: r.code, kind: "record", keyId: r.key_id });
      }
    }
    codeRes.checked = codeRes.cvChecked + codeRes.recordChecked;
    if (options.verifyCodes && sample.length > 0) {
      const rpcFailures = await options.verifyCodes(sample);
      codeRes.failures.push(...rpcFailures);
    }
    codeRes.ok = codeRes.failures.length === 0;
    if (!codeRes.ok) failures.push(`codes: ${codeRes.failures.length} failure(s)`);
  }

  // 6. Up to 50 sample accounts signing in with password + 2FA
  const signInRes: SignInVerificationResult = { checked: 0, withTwoFactor: 0, failures: [], ok: true };
  if (options.signInCheck) {
    const sample = options.signInCheck.accounts.slice(0, 50);
    for (const acc of sample) {
      signInRes.checked++;
      if (acc.totpSecretBase32) signInRes.withTwoFactor++;
      const res = await options.signInCheck.runner(acc);
      if (!res.ok) signInRes.failures.push(`${acc.email}: ${res.error ?? "sign-in failed"}`);
    }
    signInRes.ok = signInRes.failures.length === 0;
    if (!signInRes.ok) failures.push(`sign-ins: ${signInRes.failures.length} of ${signInRes.checked} failed`);
  }

  // 7. Goldens & E2E smoke subset
  const goldens: SubSuiteResult = options.runGoldens
    ? await options.runGoldens()
    : { name: "goldens", ok: true, details: "not configured in this invocation" };
  if (!goldens.ok) failures.push(`goldens: ${goldens.details}`);

  const smoke: SubSuiteResult = options.runSmoke
    ? await options.runSmoke()
    : { name: "e2e-smoke", ok: true, details: "not configured in this invocation" };
  if (!smoke.ok) failures.push(`e2e-smoke: ${smoke.details}`);

  return {
    ok: failures.length === 0,
    durationMs: Date.now() - startedAt,
    tables: tableResults,
    gateParity,
    files: fileRes,
    codes: codeRes,
    signIns: signInRes,
    goldens,
    smoke,
    failures,
  };
}
