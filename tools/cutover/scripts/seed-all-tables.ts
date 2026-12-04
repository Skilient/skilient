/**
 * Metadata-driven full-table synthetic seeder for local W14 rehearsals (Review Item 3a).
 *
 * Ensures EVERY mapped or split `public`/`private` table in `tools/cutover/table-map.yaml` has at least
 * `MIN_ROWS_PER_TABLE` (2) valid rows — with nullable columns populated where constraints allow and
 * self-referencing FK rows linked (row 2 -> row 1) — so `runCutoverLoad` and `verifyCutover` exercise
 * every single table mapping and full-column checksum end to end.
 */
import { createHash, randomBytes } from "node:crypto";
import type postgres from "postgres";
import { loadTableMap, mappedTargets } from "../src/table-map";

export const MIN_ROWS_PER_TABLE = 2;

export interface SeedContext {
  userIds: readonly string[];
  uniIds: readonly string[];
  orgIds: readonly string[];
  socIds: readonly string[];
  ventureIds: readonly string[];
  postIds: readonly string[];
  socEventIds: readonly string[];
  uniEventIds: readonly string[];
  signingKeyId: string;
}

interface ColInfo {
  column_name: string;
  data_type: string;
  udt_name: string;
  is_nullable: string;
  is_generated: string;
  is_identity: string;
  identity_generation: string | null;
  column_default: string | null;
  numeric_precision: number | null;
  numeric_scale: number | null;
  character_maximum_length: number | null;
}

interface FkInfo {
  conname: string;
  src_cols: string[];
  ref_schema: string;
  ref_table: string;
  ref_cols: string[];
}

interface TableMeta {
  key: string; // schema.table
  schema: string;
  table: string;
  cols: ColInfo[];
  colMap: Map<string, ColInfo>;
  pkCols: string[];
  uniqueSets: string[][];
  fks: FkInfo[];
  checks: string[];
}

const IDENT = /^[a-z_][a-z0-9_]*$/;
const q = (s: string) => {
  if (!IDENT.test(s)) throw new Error(`bad ident: ${s}`);
  return `"${s}"`;
};

function detUuid(seed: string): string {
  const h = createHash("sha256").update(seed).digest("hex");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-4${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

function detHex(seed: string, len: number): string {
  let out = "";
  let i = 0;
  while (out.length < len) {
    out += createHash("sha256").update(`${seed}:${i++}`).digest("hex");
  }
  return out.slice(0, len);
}

/** Parse PostgreSQL array literal or string[] into string[]. */
function asArray(v: unknown): string[] {
  if (Array.isArray(v)) return v.map(String);
  if (typeof v === "string" && v.startsWith("{") && v.endsWith("}")) {
    const inner = v.slice(1, -1);
    return inner ? inner.split(",").map((s) => s.replace(/^"|"$/g, "")) : [];
  }
  return [];
}

/** Extract enum/allowed literal values for a column from CHECK constraints. */
function allowedLiteralsForCol(col: string, checks: readonly string[]): string[] | null {
  const esc = col.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  // Match: (col = ANY (ARRAY['a'::text, 'b'::text])) or (col = 'a'::text)
  const anyRe = new RegExp(`\\b${esc}\\s*=\\s*ANY\\s*\\(ARRAY\\[([^\\]]+)\\]\\)`, "i");
  const subRe = new RegExp(`\\b${esc}\\s*<@\\s*ARRAY\\[([^\\]]+)\\]`, "i");
  for (const ch of checks) {
    // Skip conditional checks like ((status = 'open') = ...)
    if (new RegExp(`\\(${esc}\\s*=\\s*'[^']+'[^)]*\\)\\s*=`, "i").test(ch)) continue;
    const m = anyRe.exec(ch) ?? subRe.exec(ch);
    if (m) {
      const vals = [...m[1]!.matchAll(/'([^']*)'/g)].map((x) => x[1]!);
      if (vals.length > 0) return vals;
    }
  }
  // Exact single value check: CHECK ((col = 'foo'::...))
  const eqRe = new RegExp(`^CHECK \\(\\(${esc}\\s*=\\s*'([^']+)'`, "i");
  for (const ch of checks) {
    const m = eqRe.exec(ch);
    if (m) return [m[1]!];
  }
  return null;
}

/** Extract regex pattern from CHECK constraint for a column. */
function regexForCol(col: string, checks: readonly string[]): string | null {
  const esc = col.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const re = new RegExp(`\\b${esc}\\s*~\\s*'([^']+)'`, "i");
  for (const ch of checks) {
    const m = re.exec(ch);
    if (m) return m[1]!;
  }
  return null;
}

/** Extract min/max char_length bounds for a column from CHECK constraints. */
function lengthBoundsForCol(col: string, checks: readonly string[]): { min: number; max: number } {
  const esc = col.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  let min = 1;
  let max = 120;
  for (const ch of checks) {
    const ge = new RegExp(`char_length\\((?:btrim\\()?${esc}\\)?\\)\\s*>=\\s*(\\d+)`, "i").exec(ch);
    if (ge) min = Math.max(min, Number(ge[1]));
    const gt = new RegExp(`char_length\\((?:btrim\\()?${esc}\\)?\\)\\s*>\\s*(\\d+)`, "i").exec(ch);
    if (gt) min = Math.max(min, Number(gt[1]) + 1);
    const le = new RegExp(`char_length\\((?:btrim\\()?${esc}\\)?\\)\\s*<=\\s*(\\d+)`, "i").exec(ch);
    if (le) max = Math.min(max, Number(le[1]));
    const bet = new RegExp(`char_length\\((?:btrim\\()?${esc}\\)?\\)\\s*between\\s*(\\d+)\\s*and\\s*(\\d+)`, "i").exec(ch);
    if (bet) {
      min = Math.max(min, Number(bet[1]));
      max = Math.min(max, Number(bet[2]));
    }
  }
  if (min > max) max = min;
  return { min, max };
}

/** Extract numeric min/max bounds for a column from CHECK constraints. */
function numericBoundsForCol(col: string, checks: readonly string[]): { min: number; max: number } {
  const esc = col.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  let min = 1;
  let max = 100;
  let sawMin = false;
  let sawMax = false;
  for (const ch of checks) {
    const ge = new RegExp(`\\b${esc}\\s*>=\\s*\\(?(-?\\d+(?:\\.\\d+)?)\\)?`, "i").exec(ch);
    if (ge) {
      const v = Number(ge[1]);
      min = sawMin ? Math.max(min, v) : v;
      sawMin = true;
    }
    const gt = new RegExp(`\\b${esc}\\s*>\\s*\\(?(-?\\d+(?:\\.\\d+)?)\\)?`, "i").exec(ch);
    if (gt) {
      const v = Number(gt[1]) + 0.01;
      min = sawMin ? Math.max(min, v) : v;
      sawMin = true;
    }
    const le = new RegExp(`\\b${esc}\\s*<=\\s*\\(?(-?\\d+(?:\\.\\d+)?)\\)?`, "i").exec(ch);
    if (le) {
      const v = Number(le[1]);
      max = sawMax ? Math.min(max, v) : v;
      sawMax = true;
    }
    const lt = new RegExp(`\\b${esc}\\s*<\\s*\\(?(-?\\d+(?:\\.\\d+)?)\\)?`, "i").exec(ch);
    if (lt) {
      const v = Number(lt[1]) - 0.01;
      max = sawMax ? Math.min(max, v) : v;
      sawMax = true;
    }
  }
  if (sawMax && !sawMin && max < min) min = max - 10;
  if (sawMin && !sawMax && min > max) max = min + 10;
  return { min, max };
}

/** Generate a string matching common Postgres regex CHECK constraints. */
function stringForRegex(pattern: string, seed: string, rowIdx: number, col: string): string {
  const letters = ["a", "b", "c", "d", "e", "f", "g", "h"];
  const suffix = letters[rowIdx % letters.length]!;
  if (pattern.includes("@")) return `rehearsal.${col.replace(/[^a-z0-9]/g, "")}.${rowIdx + 1}@nust.edu.pk`;
  if (pattern.includes("{64}")) return detHex(seed, 64);
  if (pattern.includes("{40}")) return detHex(seed, 40);
  if (pattern.includes("{16}")) return detHex(seed, 16);
  if (pattern.includes("\\.(pdf|webp)") || pattern.includes("\\.(webp|pdf)")) {
    return `${detUuid(`${seed}:a`)}/${detUuid(`${seed}:b`)}.webp`;
  }
  if (pattern.includes("\\.webp$")) return `${detUuid(`${seed}:a`)}/${detUuid(`${seed}:b`)}.webp`;
  if (pattern.includes("\\.pdf$")) return `${detUuid(`${seed}:a`)}/${detUuid(`${seed}:b`)}.pdf`;
  if (pattern.includes("^SKL-")) return `SKL-${detHex(seed, 4).toUpperCase()}`;
  if (pattern === "^[A-Z0-9]{6}$") return detHex(seed, 6).toUpperCase();
  if (pattern.includes("{80,100}")) return detHex(seed, 88);
  if (pattern.includes("{16,30}")) return detHex(seed, 22);
  if (pattern.includes("^[A-Z0-9 -]{6,34}$")) return `PK00SKIL000000000${rowIdx + 1}`;
  if (pattern.startsWith("^https://github\\.com/")) return `https://github.com/skilient/rehearsal-${rowIdx + 1}`;
  if (pattern.startsWith("^https://") || pattern.startsWith("^https?://")) return `https://skilient.com/rehearsal/${col}/${rowIdx + 1}`;
  if (pattern.includes("/[A-Za-z0-9._-]+$")) return `skilient/rehearsal-${rowIdx + 1}`;
  if (pattern.startsWith("^/")) return `/rehearsal/${col}/${rowIdx + 1}`;
  if (pattern === "^[a-z_]{1,60}$" || pattern === "^[a-z_]{1,30}$" || pattern === "^[a-z_]{2,40}$" || pattern === "^[a-z_]{2,30}$") {
    return `reh_${col.replace(/[^a-z]/g, "").slice(0, 12)}_${suffix}`;
  }
  if (pattern.includes("\\.")) return `rehearsal.${col.replace(/[^a-z0-9]/g, "")}${rowIdx + 1}`;
  if (pattern.includes(":")) return `reh:${col.replace(/[^a-z0-9_]/g, "")}:${rowIdx + 1}`;
  if (pattern.includes("-")) return `reh-${col.replace(/[^a-z0-9]/g, "")}-${rowIdx + 1}`;
  if (pattern.includes("A-Z") && !pattern.includes("a-z")) return `REH${String(rowIdx + 1).padStart(4, "0")}`;
  return `reh_${col.replace(/[^a-z]/g, "").slice(0, 12)}_${suffix}`;
}

function padText(base: string, min: number, max: number): string {
  let out = base;
  while (out.length < min) out += " rehearsal detail text";
  if (out.length > max) out = out.slice(0, max);
  return out.trim().length >= min ? out : out.padEnd(min, "x");
}

function generateValueForColumn(
  meta: TableMeta,
  col: ColInfo,
  rowIdx: number,
  enums: Map<string, string[]>,
  ctx: SeedContext,
): unknown {
  const name = col.column_name;
  const seed = `${meta.key}:${name}:${rowIdx}`;

  // 1. Enum type
  const enumVals = enums.get(col.udt_name);
  if (enumVals && enumVals.length > 0) {
    const allowed = allowedLiteralsForCol(name, meta.checks);
    const pool = allowed ? enumVals.filter((v) => allowed.includes(v)) : enumVals;
    return (pool.length > 0 ? pool : enumVals)[rowIdx % (pool.length > 0 ? pool : enumVals).length];
  }

  // 2. CHECK allowed values
  const allowed = allowedLiteralsForCol(name, meta.checks);
  if (allowed && allowed.length > 0) {
    if (col.data_type === "ARRAY") {
      return [allowed[rowIdx % allowed.length]!];
    }
    return allowed[rowIdx % allowed.length];
  }

  // 3. Array types
  if (col.data_type === "ARRAY") {
    const elem = col.udt_name.replace(/^_/, "");
    if (elem === "uuid") return [ctx.userIds[rowIdx % ctx.userIds.length]!, ctx.userIds[(rowIdx + 1) % ctx.userIds.length]!];
    if (elem === "int4" || elem === "int2" || elem === "int8") return [rowIdx + 1, rowIdx + 2];
    const reg = regexForCol(name, meta.checks);
    return [reg ? stringForRegex(reg, seed, rowIdx, name) : `tag_${rowIdx + 1}`];
  }

  // 4. Scalar types
  switch (col.udt_name) {
    case "uuid":
      if (name === "user_id" || name.endsWith("_user_id") || name === "author_id" || name === "owner_id" || name === "actor_id" || name === "staff_id" || name === "created_by" || name === "granted_by" || name === "sender_id" || name === "reporter_id" || name === "candidate_id" || name === "student_id" || name === "reviewer_id" || name === "teacher_id" || name === "claimed_by" || name === "reviewed_by" || name === "resolved_by" || name === "decided_by" || name === "lifted_by" || name === "entered_by" || name === "approved_by" || name === "verified_by" || name === "issued_by" || name === "revoked_by" || name === "deleted_by" || name === "blocked_id" || name === "blocker_id" || name === "muted_id" || name === "muter_id" || name === "follower_id" || name === "following_id" || name === "requester_id" || name === "recipient_id" || name === "confirmer_id" || name === "target_user_id" || name === "appellant_id" || name === "filed_by" || name === "original_staff_id" || name === "supervisor_id" || name === "judge_id" || name === "invited_by" || name === "inviter_id" || name === "invitee_id" || name === "added_by" || name === "uploaded_by") {
        return ctx.userIds[rowIdx % ctx.userIds.length];
      }
      if (name === "university_id") return ctx.uniIds[rowIdx % ctx.uniIds.length];
      if (name === "org_id" || name === "organization_id") return ctx.orgIds[rowIdx % ctx.orgIds.length];
      if (name === "society_id") return ctx.socIds[rowIdx % ctx.socIds.length];
      if (name === "venture_id") return ctx.ventureIds[rowIdx % ctx.ventureIds.length];
      if (name === "post_id") return ctx.postIds[rowIdx % ctx.postIds.length];
      return detUuid(seed);

    case "bool":
      return rowIdx % 2 === 0;

    case "int2":
    case "int4":
    case "int8": {
      if (name.includes("year") || name === "batch_year" || name === "graduation_year") return 2026 + (rowIdx % 2);
      if (name === "position" || name === "step" || name === "version" || name === "rank" || name === "place") return rowIdx + 1;
      if (name.endsWith("_month")) return (rowIdx % 12) + 1;
      const bounds = numericBoundsForCol(name, meta.checks);
      let lo = Math.ceil(bounds.min);
      let hi = Math.floor(bounds.max);
      if (col.udt_name === "int2") {
        lo = Math.max(lo, -32768);
        hi = Math.min(hi, 32767);
      }
      if (lo > hi) hi = lo;
      const span = Math.max(1, hi - lo + 1);
      const val = lo + (rowIdx % span);
      return col.udt_name === "int8" ? 10000 + rowIdx + 1 : val;
    }

    case "numeric":
    case "float4":
    case "float8": {
      const bounds = numericBoundsForCol(name, meta.checks);
      let maxAllowed = bounds.max;
      if (col.numeric_precision && col.numeric_scale != null) {
        const intDigits = col.numeric_precision - col.numeric_scale;
        const cap = Math.pow(10, Math.min(intDigits, 6)) - 1;
        maxAllowed = Math.min(maxAllowed, cap);
      }
      if (name.includes("rate") || name.includes("percentile") || name.includes("ratio")) {
        return Number(Math.min(maxAllowed, Math.max(bounds.min, 0.15 + rowIdx * 0.05)).toFixed(2));
      }
      const mid = Math.min(maxAllowed, Math.max(bounds.min, bounds.min + rowIdx + 1));
      return Number(mid.toFixed(Math.min(2, col.numeric_scale ?? 2)));
    }

    case "date": {
      const day = 10 + rowIdx;
      if (name.startsWith("end") || name.includes("until") || name.includes("expires") || name.includes("due")) {
        return `2026-11-${String(day + 5).padStart(2, "0")}`;
      }
      return `2026-11-${String(day).padStart(2, "0")}`;
    }

    case "timestamptz":
    case "timestamp": {
      const base = new Date("2026-11-15T10:00:00Z").getTime() + rowIdx * 3600_000;
      if (name.startsWith("end") || name.includes("expires") || name.includes("deadline") || name.includes("until") || name.includes("grace") || name.includes("next_")) {
        return new Date(base + 7 * 86400_000).toISOString();
      }
      if (name.includes("completed") || name.includes("finished") || name.includes("closed") || name.includes("published") || name.includes("resolved") || name.includes("decided") || name.includes("sent") || name.includes("processed") || name.includes("reviewed") || name.includes("verified") || name.includes("used") || name.includes("consumed") || name.includes("revoked") || name.includes("lifted")) {
        return new Date(base + 3600_000).toISOString();
      }
      return new Date(base).toISOString();
    }

    case "jsonb":
    case "json": {
      const esc = name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
      const isArr = meta.checks.some((c) => new RegExp(`jsonb_typeof\\(${esc}\\)\\s*=\\s*'array'`, "i").test(c));
      if (isArr || name === "lines" || name === "tax_lines" || name === "answers" || name === "options" || name === "items" || name === "tags") {
        return [{ idx: rowIdx + 1, label: `rehearsal-${rowIdx + 1}` }];
      }
      return { rehearsal: true, table: meta.table, row: rowIdx + 1 };
    }

    case "bytea":
      return `\\x${detHex(seed, 64)}`;

    case "inet":
      return `192.0.2.${10 + rowIdx}`;

    case "text":
    case "varchar":
    case "bpchar": {
      const reg = regexForCol(name, meta.checks);
      const { min, max } = lengthBoundsForCol(name, meta.checks);
      const capMax = col.character_maximum_length ? Math.min(max, col.character_maximum_length) : max;
      if (reg) return stringForRegex(reg, seed, rowIdx, name);
      if (name.includes("hash") || name.includes("sha256") || name === "viewer_key") return detHex(seed, 64);
      if (name === "sha" || name.endsWith("_sha")) return detHex(seed, 40);
      if (name === "action") return `rehearsal.action_${rowIdx + 1}`;
      if (name.includes("email")) return `rehearsal.${meta.table}.${rowIdx + 1}@nust.edu.pk`;
      if (name.includes("url") || name === "website" || name === "link") return `https://skilient.com/rehearsal/${meta.table}/${rowIdx + 1}`;
      if (name.includes("domain")) return `reh-${meta.table.replace(/_/g, "-")}-${rowIdx + 1}.edu.pk`;
      if (name.includes("slug")) return `reh-${meta.table.replace(/_/g, "-")}-${rowIdx + 1}`;
      if (name === "currency") return "PKR";
      if (name === "province") return rowIdx % 2 === 0 ? "ICT" : "Punjab";
      if (name === "route") return `/${meta.table}/${rowIdx + 1}`;
      if (name === "path" && meta.table.includes("pdf")) return `${detUuid(`${seed}:a`)}/${detUuid(`${seed}:b`)}.pdf`;
      if (name === "path" || name.endsWith("_path")) return `${detUuid(`${seed}:a`)}/${detUuid(`${seed}:b`)}.webp`;
      if (name === "code") return `REH${detHex(seed, 7).toUpperCase()}`;
      if (name === "idempotency_key") return `idem_${detHex(seed, 24)}`;
      if (name === "phone") return `+92300123456${rowIdx}`;
      if (name === "mime" || name === "mime_type") return "image/webp";
      return padText(`Rehearsal ${meta.table} ${name} #${rowIdx + 1}`, min, capMax);
    }

    default:
      return `rehearsal_${rowIdx + 1}`;
  }
}

/**
 * Per-table overrides for tables with cross-column conditional CHECK constraints,
 * partial unique indexes, or target-side triggers (e.g. billing.check_grant).
 */
function tableOverride(
  meta: TableMeta,
  rowIdx: number,
  ctx: SeedContext,
  existingRows: Record<string, unknown>[],
): Record<string, unknown> {
  const [u0, u1, u2, u3, u4] = ctx.userIds as [string, string, string, string, string];
  const pairA = [u0, u1, u2][rowIdx % 3]!;
  const pairB = [u1, u2, u3][rowIdx % 3]!;
  const [sortedA, sortedB] = pairA < pairB ? [pairA, pairB] : [pairB, pairA];

  switch (meta.key) {
    case "public.friend_requests":
      return { requester_id: rowIdx === 0 ? u0 : u1, recipient_id: rowIdx === 0 ? u3 : u4, status: "pending", responded_at: null };
    case "public.friendships":
      return { user_id_a: sortedA, user_id_b: sortedB };
    case "public.blocks":
      return { blocker_id: rowIdx === 0 ? u3 : u4, blocked_id: rowIdx === 0 ? u4 : u3 };
    case "public.user_mutes":
      return { muter_id: rowIdx === 0 ? u3 : u4, muted_id: rowIdx === 0 ? u4 : u3 };
    case "public.profile_views":
      return { profile_id: rowIdx === 0 ? u0 : u1, viewer_id: rowIdx === 0 ? u2 : u3, viewed_on: `2026-11-${15 + rowIdx}` };

    case "public.post_comments": {
      const parent = rowIdx === 0 ? null : (existingRows[0]?.id ?? null);
      return { post_id: ctx.postIds[0], parent_id: parent, author_id: ctx.userIds[rowIdx % ctx.userIds.length], body: `Rehearsal comment #${rowIdx + 1}` };
    }
    case "public.chat_threads":
      return {
        id: detUuid(`chat_thread:${rowIdx}`),
        type: "dm",
        venture_id: null,
        dm_key: rowIdx === 0 ? `${u0}:${u3}` : `${u1}:${u4}`,
      };
    case "public.chat_messages": {
      const replyTo = rowIdx === 0 ? null : (existingRows[0]?.id ?? null);
      return {
        reply_to_id: replyTo,
        body: `Rehearsal chat message #${rowIdx + 1}`,
        media_path: `${u0}/${detUuid(`chat_media:${rowIdx}`)}.webp`,
        media_width: 800,
        media_height: 600,
        shared: false,
        shared_post_id: null,
        deleted_at: null,
      };
    }

    case "public.application_threads":
      return {
        venture_id: ctx.ventureIds[rowIdx % ctx.ventureIds.length],
        candidate_id: rowIdx === 0 ? u3 : u4,
        owner_id: u0,
        status: "pending",
        answers: [{ q: "Why?", a: "Rehearsal answer" }],
        message: `Rehearsal application message #${rowIdx + 1}`,
      };
    case "public.contributions": {
      const prev = rowIdx === 0 ? null : (existingRows[0]?.id ?? null);
      return {
        venture_id: ctx.ventureIds[0],
        user_id: u0,
        kind: "code",
        source: "manual",
        before_venture: false,
        commit_sha: null,
        description: `Rehearsal contribution #${rowIdx + 1}`,
        corrects_id: prev,
      };
    }
    case "public.swaps": {
      const prev = rowIdx === 0 ? null : (existingRows[0]?.id ?? null);
      return {
        teacher_id: rowIdx === 0 ? u0 : u1,
        learner_id: rowIdx === 0 ? u1 : u0,
        offered_skill_id: null,
        status: "accepted",
        mutual_of: prev,
        closed_at: null,
        close_reason: null,
      };
    }
    case "public.swap_sessions":
      return {
        status: "proposed",
        minutes: 30,
        confirmed_at: null,
        confirmed_minutes: null,
        no_show_reason: null,
      };
    case "public.swap_notes":
      return {
        status: "pending",
        decided_at: null,
      };
    case "public.task_attempts":
      return {
        status: "started",
        done_at: null,
        verified_by: null,
        submitted_at: null,
        repo_full_name: `skilient/rehearsal-task-${rowIdx + 1}`,
      };
    case "public.endorsements":
      return {
        endorser_id: rowIdx === 0 ? u0 : u1,
        endorsee_id: rowIdx === 0 ? u1 : u0,
        hidden: false,
        hidden_at: null,
      };
    case "public.github_pull_requests":
      return {
        counted: true,
        exclusion: null,
        approver_github_id: 700001 + rowIdx,
      };
    case "public.code_checks":
      return {
        user_id: ctx.userIds[rowIdx % ctx.userIds.length],
        sha: detHex(`cc:${rowIdx}`, 40),
        start_line: 10,
        end_line: 40,
        started_at: "2026-11-15T10:00:00Z",
        snippet_served_at: "2026-11-15T10:01:00Z",
        deadline_at: "2026-11-16T10:00:00Z",
        answers: { q1: "answer" },
        rubric: { clarity: 5 },
      };
    case "public.credentials":
      return {
        status: "approved",
        reviewed_at: "2026-11-16T10:00:00Z",
        file_path: `${u0}/${detUuid(`cred_file:${rowIdx}`)}.pdf`,
        file_type: "pdf",
        file_bytes: 2048,
        issued_on: "2026-01-15",
        expires_on: "2028-01-15",
      };
    case "public.cv_settings":
      return {
        sections: undefined, // let Postgres use its valid default (private.cv_sections_valid)
        record_entries: [],
      };
    case "public.record_corrections":
      return {
        status: "open",
        decided_at: null,
      };
    case "public.record_pdf_exports":
      return {
        kind: "transcript",
        entry_id: null,
        codes: [`REH${detHex(`rpdf:${rowIdx}`, 7).toUpperCase()}`],
        bytes: 4096,
      };

    case "public.anti_gaming_flags":
      return {
        kind: "rapid_gain",
        user_id: ctx.userIds[rowIdx % ctx.userIds.length],
        members: [ctx.userIds[rowIdx % ctx.userIds.length]!],
        status: "cleared",
        reviewed_by: u2,
        reviewed_at: "2026-11-16T10:00:00Z",
        reason: `Rehearsal anti-gaming review #${rowIdx + 1}`,
      };
    case "public.ranking_adjustments":
      return {
        user_id: ctx.userIds[rowIdx % ctx.userIds.length],
        kind: rowIdx === 0 ? "penalty" : "rapid_gain",
        severity: rowIdx === 0 ? "low" : null,
        points: rowIdx === 0 ? null : -25,
        reason: `Rehearsal adjustment #${rowIdx + 1}`,
        case_id: null,
        flag_id: null,
        staff_id: u2,
      };
    case "public.ranking_runs":
      return {
        run_on: `2026-10-${10 + rowIdx}`,
        as_of: `2026-10-${10 + rowIdx}T03:00:00Z`,
        formula_version: 2,
        formula: { rehearsal: true },
        stage: "done",
        finished_at: `2026-10-${10 + rowIdx}T03:05:00Z`,
      };
    case "public.exam_periods":
      return {
        university_id: ctx.uniIds[rowIdx % ctx.uniIds.length],
        starts_on: `2026-12-${10 + rowIdx}`,
        ends_on: `2026-12-${20 + rowIdx}`,
        reason: `Fall semester finals rehearsal #${rowIdx + 1}`,
        created_by: u2,
      };

    case "public.society_payment_methods": {
      const prev = rowIdx === 0 ? null : (existingRows[0]?.id ?? null);
      return {
        society_id: ctx.socIds[0],
        action: rowIdx === 0 ? "add" : "replace",
        replaces_id: prev,
        kind: "bank",
        bank_name: "Meezan Bank",
        account_title: `Rehearsal Society Acct ${rowIdx + 1}`,
        account_number: `PK00MEZN000000000${rowIdx + 1}`,
        proposed_by: u0,
        confirmed_by: u1,
      };
    }
    case "public.society_requests":
      return {
        office_bearer: true,
        status: "pending",
        proof_path: `${u0}/${detUuid(`socreq:${rowIdx}`)}.pdf`,
      };
    case "public.event_questions":
      return {
        event_id: ctx.socEventIds[rowIdx % ctx.socEventIds.length],
        kind: "short",
        options: [],
      };
    case "public.event_sessions":
      return {
        event_id: ctx.socEventIds[rowIdx % ctx.socEventIds.length],
        starts_at: `2026-11-${20 + rowIdx}T10:00:00Z`,
        ends_at: `2026-11-${20 + rowIdx}T12:00:00Z`,
      };
    case "public.event_checkins":
      return {
        event_id: ctx.socEventIds[rowIdx % ctx.socEventIds.length],
        user_id: ctx.userIds[rowIdx % ctx.userIds.length],
        email_attendee_id: null,
        removed_at: null,
        removed_reason: null,
      };
    case "public.event_results":
      return {
        event_id: ctx.socEventIds[rowIdx % ctx.socEventIds.length],
        user_id: ctx.userIds[rowIdx % ctx.userIds.length],
        team_id: null,
      };
    case "public.event_cohosts":
    case "public.event_staff":
    case "public.event_ticket_types":
    case "public.event_teams":
    case "public.event_email_attendees":
    case "public.event_feedback":
    case "public.event_messages":
    case "public.event_issuances":
    case "public.volunteer_logs":
      return {
        event_id: ctx.socEventIds[rowIdx % ctx.socEventIds.length],
      };
    case "public.event_payments":
      return {
        event_id: ctx.socEventIds[rowIdx % ctx.socEventIds.length],
        registration_id: detUuid(`soc_reg:${rowIdx}`),
        status: "under_review",
        reference_code: `SKL-A00${rowIdx + 1}`,
        receipt_path: `${ctx.socEventIds[0]}/${u0}/${detUuid(`rcpt:${rowIdx}`)}.webp`,
        receipt_hash: detHex(`rcpt_hash:${rowIdx}`, 64),
        receipt_phash: detHex(`rcpt_phash:${rowIdx}`, 16),
        refund_status: "requested",
        verified_by: null,
        verified_at: null,
        case_id: null,
      };

    case "public.sanctions":
      return {
        user_id: rowIdx === 0 ? u3 : null,
        org_id: rowIdx === 0 ? null : ctx.orgIds[0],
        kind: rowIdx === 0 ? "warn" : "throttle",
        per_day: rowIdx === 0 ? null : 10,
        reason: `Rehearsal sanction #${rowIdx + 1}`,
        staff_id: u2,
        until: rowIdx === 0 ? null : "2027-06-01T00:00:00Z",
        lifted_at: null,
        lifted_by: null,
        lift_reason: null,
      };
    case "public.appeals":
      return {
        decision_type: "sanction",
        decision_id: detUuid(`appeal_dec:${rowIdx}`),
        appellant_id: u3,
        original_staff_id: u2,
        decider_role: "super_admin",
        body: `Rehearsal appeal body explaining why decision #${rowIdx + 1} should be reviewed.`,
        status: "pending",
        claimed_by: u4,
        decided_by: null,
        decided_at: null,
        decision_reason: null,
        summary: { rehearsal: true },
        outcome: {},
      };
    case "public.report_cases":
      return {
        target_type: "post",
        target_id: detUuid(`rc_target:${rowIdx}`),
        owner_id: u0,
        status: "open",
        resolved_at: null,
        resolved_by: null,
        snapshot: { rehearsal: true },
      };

    case "public.competitions":
      return {
        host_type: rowIdx === 0 ? "org" : "university",
        org_id: rowIdx === 0 ? ctx.orgIds[0] : null,
        university_id: rowIdx === 0 ? null : ctx.uniIds[0],
        slug: `rehearsal-comp-${rowIdx + 1}`,
        title: `Rehearsal Competition #${rowIdx + 1}`,
        brief: "A ".repeat(65) + `rehearsal competition brief #${rowIdx + 1}`,
        prize: `PKR ${(rowIdx + 1) * 50000} prize pool`,
        starts_at: "2026-11-20T09:00:00Z",
        ends_at: "2026-11-27T18:00:00Z",
        judging_ends_at: "2026-12-02T18:00:00Z",
        rubric: [{ criterion: "Quality", weight: 100 }],
        skills: ["typescript"],
        created_by: u1,
      };
    case "public.job_applications":
      return {
        stage: "applied",
        reject_reason: null,
      };
    case "public.job_fair_slots":
      return {
        starts_at: `2026-11-25T${10 + rowIdx}:00:00Z`,
        ends_at: `2026-11-25T${10 + rowIdx}:30:00Z`,
      };
    case "public.university_claims":
      return {
        status: "pending",
        reviewed_at: null,
        letter_bytes: 2048,
      };
    case "public.university_questions":
      return {
        options: ["Strongly agree", "Agree", "Neutral"],
      };
    case "public.university_admin_invites":
      return {
        role: "admin",
        department_id: null,
      };
    case "public.university_admins":
      return {
        role: "admin",
        department_id: null,
      };
    case "public.api_webhooks":
      return {
        org_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        url: `https://hooks.acme.pk/rehearsal-${rowIdx + 1}`,
        secret: `whsec_rehearsal_auto_secret_${rowIdx + 1}_padded_ok`,
        events: ["application.created"],
        created_by: u1,
      };
    case "public.announcement_targets":
      return {
        department_id: null,
        batch_year: 2027 + rowIdx,
      };

    case "public.add_on_orders":
      return {
        subject_type: "org",
        subject_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        kind: "contact_credits",
        job_id: null,
        quantity: rowIdx + 1,
        amount: 5000,
        currency: "PKR",
        status: "fulfilled",
      };
    case "public.checkout_sessions":
      return {
        subject_type: "org",
        subject_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        created_by: u1,
        purpose: "subscription",
        plan_id: "recruiter_starter_monthly",
        change: "new",
        add_on_order_id: null,
        invoice_id: null,
        quote: { subtotal: 15000, tax: 2400, total: 17400 },
        amount: 17400,
        currency: "PKR",
        gateway: "simulated",
        live: false,
        idempotency_key: `idem_rehearsal_checkout_${rowIdx + 1}_000000`,
        status: "paid",
        expires_at: "2026-12-01T00:00:00Z",
        completed_at: "2026-11-20T10:00:00Z",
      };
    case "public.subscriptions":
      return {
        subject_type: "org",
        subject_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        plan_id: "recruiter_starter_monthly",
        status: "cancelled",
        gateway: "simulated",
        live: false,
        payment_method: "card",
        currency: "PKR",
        period_amount: 15000,
        current_period_start: "2026-10-01T00:00:00Z",
        current_period_end: "2026-11-01T00:00:00Z",
        ended_at: "2026-11-01T00:00:00Z",
        ended_reason: "rehearsal",
      };
    case "public.payments":
      return {
        subject_type: "org",
        subject_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        kind: "subscription",
        amount: 17400,
        currency: "PKR",
        gateway: "simulated",
        gateway_payment_id: `sim_rehearsal_pay_${detHex(`pay:${rowIdx}`, 12)}`,
        method: "card",
        status: "succeeded",
        refunded_amount: 0,
        live: false,
      };
    case "public.invoices": {
      const prev = rowIdx === 0 ? null : (existingRows[0]?.id ?? null);
      return {
        number: `TEST-2026-${String(9000 + rowIdx).padStart(6, "0")}`,
        series: "TEST",
        kind: rowIdx === 0 ? "invoice" : "credit_note",
        credits_invoice_id: prev,
        subject_type: "org",
        subject_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        purpose: rowIdx === 0 ? "subscription" : "refund",
        lines: [{ description: "Rehearsal plan", amount: 15000 }],
        tax_lines: [{ label: "PST", rate: 0.16, amount: 2400 }],
        subtotal: 15000,
        tax_total: 2400,
        total: 17400,
        currency: "PKR",
        status: "paid",
        bill_to: { name: "Acme Rehearsal Labs" },
        seller: { name: "Skilient" },
        live: false,
        content_hash: detHex(`inv:${rowIdx}`, 64),
        issued_at: "2026-11-20T10:00:00Z",
      };
    }
    case "public.entitlement_grants":
      return {
        subject_type: "user",
        subject_id: ctx.userIds[rowIdx % ctx.userIds.length],
        key: "cv.pdf_export",
        value: true,
        source: "admin",
        reason: `Rehearsal grant #${rowIdx + 1}`,
        starts_at: "2026-11-01T00:00:00Z",
        ends_at: "2027-11-01T00:00:00Z",
        revoked_at: null,
        revoked_reason: null,
      };
    case "public.entitlement_usage":
      return {
        subject_type: "org",
        subject_id: ctx.orgIds[rowIdx % ctx.orgIds.length],
        key: "contact.credits",
        period_start: "2026-11-01",
        used: rowIdx + 1,
      };
    case "public.trials_used":
      return {
        subject_type: "user",
        subject_id: ctx.userIds[rowIdx % ctx.userIds.length],
        plan_tier: "pro",
      };
    case "public.tax_rates":
      return {
        province: rowIdx === 0 ? "Sindh" : "Punjab",
        label: `Rehearsal PST ${rowIdx + 1}`,
        rate: 0.15,
        effective_from: `2025-0${rowIdx + 1}-01`,
        reason: `Rehearsal tax rate #${rowIdx + 1}`,
        entered_by: u2,
      };

    default:
      return {};
  }
}

async function loadMetadata(sql: postgres.Sql, tableKeys: readonly string[]): Promise<{ metas: Map<string, TableMeta>; enums: Map<string, string[]> }> {
  const enumRows = await sql<{ udt_name: string; enumlabel: string }[]>`
    select t.typname as udt_name, e.enumlabel
      from pg_enum e
      join pg_type t on t.oid = e.enumtypid
     order by t.typname, e.enumsortorder`;
  const enums = new Map<string, string[]>();
  for (const r of enumRows) {
    const arr = enums.get(r.udt_name) ?? [];
    arr.push(r.enumlabel);
    enums.set(r.udt_name, arr);
  }

  const colRows = await sql<(ColInfo & { table_schema: string; table_name: string })[]>`
    select table_schema, table_name, column_name, data_type, udt_name, is_nullable,
           is_generated, is_identity, identity_generation, column_default,
           numeric_precision, numeric_scale, character_maximum_length
      from information_schema.columns
     where table_schema in ('public', 'private')
     order by table_schema, table_name, ordinal_position`;

  const conRows = await sql<{
    tbl: string;
    contype: string;
    conname: string;
    def: string;
    src_cols: string[];
    ref_schema: string | null;
    ref_table: string | null;
    ref_cols: string[] | null;
  }[]>`
    select n.nspname || '.' || c.relname as tbl,
           con.contype::text as contype,
           con.conname,
           pg_get_constraintdef(con.oid) as def,
           coalesce((select array_agg(a.attname order by k.ord)
                       from unnest(con.conkey) with ordinality as k(attnum, ord)
                       join pg_attribute a on a.attrelid = con.conrelid and a.attnum = k.attnum), '{}') as src_cols,
           rn.nspname as ref_schema,
           rc.relname as ref_table,
           (select array_agg(ra.attname order by k.ord)
              from unnest(con.confkey) with ordinality as k(attnum, ord)
              join pg_attribute ra on ra.attrelid = con.confrelid and ra.attnum = k.attnum) as ref_cols
      from pg_constraint con
      join pg_class c on c.oid = con.conrelid
      join pg_namespace n on n.oid = c.relnamespace
      left join pg_class rc on rc.oid = con.confrelid
      left join pg_namespace rn on rn.oid = rc.relnamespace
     where n.nspname in ('public', 'private')
       and con.contype in ('p', 'u', 'f', 'c')`;

  const wanted = new Set(tableKeys);
  const metas = new Map<string, TableMeta>();
  for (const key of tableKeys) {
    const [schema, table] = key.split(".") as [string, string];
    metas.set(key, { key, schema, table, cols: [], colMap: new Map(), pkCols: [], uniqueSets: [], fks: [], checks: [] });
  }
  for (const c of colRows) {
    const key = `${c.table_schema}.${c.table_name}`;
    const m = metas.get(key);
    if (!m) continue;
    m.cols.push(c);
    m.colMap.set(c.column_name, c);
  }
  for (const r of conRows) {
    if (!wanted.has(r.tbl)) continue;
    const m = metas.get(r.tbl)!;
    const srcCols = asArray(r.src_cols);
    if (r.contype === "p") m.pkCols = srcCols;
    else if (r.contype === "u") m.uniqueSets.push(srcCols);
    else if (r.contype === "c") m.checks.push(r.def);
    else if (r.contype === "f" && r.ref_schema && r.ref_table) {
      m.fks.push({
        conname: r.conname,
        src_cols: srcCols,
        ref_schema: r.ref_schema,
        ref_table: r.ref_table,
        ref_cols: asArray(r.ref_cols),
      });
    }
  }
  return { metas, enums };
}

function topoSortTables(metas: Map<string, TableMeta>): TableMeta[] {
  const indeg = new Map<string, number>();
  const children = new Map<string, Set<string>>();
  for (const key of metas.keys()) {
    indeg.set(key, 0);
    children.set(key, new Set());
  }
  for (const m of metas.values()) {
    const deps = new Set<string>();
    for (const fk of m.fks) {
      const refKey = `${fk.ref_schema}.${fk.ref_table}`;
      if (refKey !== m.key && metas.has(refKey)) deps.add(refKey);
    }
    indeg.set(m.key, deps.size);
    for (const d of deps) children.get(d)!.add(m.key);
  }
  const queue: string[] = [...metas.keys()].filter((k) => indeg.get(k) === 0).sort();
  const out: TableMeta[] = [];
  const seen = new Set<string>();
  while (queue.length > 0) {
    const cur = queue.shift()!;
    if (seen.has(cur)) continue;
    seen.add(cur);
    out.push(metas.get(cur)!);
    for (const ch of [...(children.get(cur) ?? [])].sort()) {
      const next = (indeg.get(ch) ?? 1) - 1;
      indeg.set(ch, next);
      if (next <= 0 && !seen.has(ch)) queue.push(ch);
    }
  }
  // Append any cycle participants in deterministic order
  for (const key of [...metas.keys()].sort()) {
    if (!seen.has(key)) out.push(metas.get(key)!);
  }
  return out;
}

/**
 * Seed >= 2 valid rows in EVERY mapped/split `public` and `private` table.
 */
export async function seedAllMappedTables(
  sql: postgres.Sql,
  ctx: SeedContext,
): Promise<{ tablesChecked: number; tablesSeeded: number; rowsInserted: number; errors: string[] }> {
  const doc = loadTableMap();
  const targets = mappedTargets(doc);
  const tableKeys = [
    ...new Set(
      targets
        .filter((m) => m.source.startsWith("public.") || m.source.startsWith("private."))
        .map((m) => m.source),
    ),
  ];

  const { metas, enums } = await loadMetadata(sql, tableKeys);
  const ordered = topoSortTables(metas);

  // Cache of fetched parent tuples per (refKey, refCols.join(','))
  const parentCache = new Map<string, Record<string, unknown>[]>();
  async function getParentTuples(refSchema: string, refTable: string, refCols: string[]): Promise<Record<string, unknown>[]> {
    const cacheKey = `${refSchema}.${refTable}:${refCols.join(",")}`;
    const hit = parentCache.get(cacheKey);
    if (hit && hit.length >= 2) return hit;
    const selectList = refCols.map((c) => q(c)).join(", ");
    const rows = await sql.unsafe<Record<string, unknown>[]>(
      `select ${selectList} from ${q(refSchema)}.${q(refTable)} limit 30`,
    );
    parentCache.set(cacheKey, rows);
    return rows;
  }

  let tablesSeeded = 0;
  let rowsInserted = 0;
  const errors: string[] = [];

  // Seed split public.event_registrations first (>= 2 society + >= 2 university registrations)
  // so downstream society event tables (event_payments, event_checkins) see valid society registration IDs!
  const socRegCount = Number(
    (await sql<{ n: string }[]>`select count(*)::bigint as n from public.event_registrations where event_id = any(${ctx.socEventIds as string[]}::uuid[])`)[0]?.n ?? 0,
  );
  if (socRegCount < 2) {
    await sql.begin(async (tx) => {
      await tx.unsafe(`set local session_replication_role = 'replica'`);
      for (let i = socRegCount; i < 2; i++) {
        await tx`
          insert into public.event_registrations (id, event_id, user_id, status, answers)
          values (${detUuid(`soc_reg:${i}`)}, ${ctx.socEventIds[i % ctx.socEventIds.length]!}, ${ctx.userIds[(i + 1) % ctx.userIds.length]!}, 'confirmed', '[{"q":"role","a":"attendee"}]'::jsonb)
          on conflict do nothing`;
        rowsInserted++;
      }
    });
  }
  const uniRegCount = Number(
    (await sql<{ n: string }[]>`select count(*)::bigint as n from public.event_registrations where event_id = any(${ctx.uniEventIds as string[]}::uuid[])`)[0]?.n ?? 0,
  );
  if (uniRegCount < 2) {
    await sql.begin(async (tx) => {
      await tx.unsafe(`set local session_replication_role = 'replica'`);
      for (let i = uniRegCount; i < 2; i++) {
        await tx`
          insert into public.event_registrations (id, event_id, user_id, status, answers)
          values (${detUuid(`uni_reg:${i}`)}, ${ctx.uniEventIds[i % ctx.uniEventIds.length]!}, ${ctx.userIds[(i + 2) % ctx.userIds.length]!}, 'confirmed', '[{"q":"role","a":"attendee"}]'::jsonb)
          on conflict do nothing`;
        rowsInserted++;
      }
    });
  }

  for (const meta of ordered) {
    if (meta.cols.length === 0) continue; // table absent in schema
    // Skip split tables handled explicitly (events, event_registrations, event_secrets)
    if (meta.key === "public.events" || meta.key === "public.event_registrations" || meta.key === "private.event_secrets") continue;

    const existing = await sql.unsafe<Record<string, unknown>[]>(
      `select * from ${q(meta.schema)}.${q(meta.table)} limit 10`,
    );
    if (existing.length >= MIN_ROWS_PER_TABLE) continue;

    const needed = MIN_ROWS_PER_TABLE - existing.length;
    const insertedForTable: Record<string, unknown>[] = [...existing];
    let okCount = 0;

    for (let k = 0; k < needed; k++) {
      const rowIdx = existing.length + k;
      const row: Record<string, unknown> = { ...tableOverride(meta, rowIdx, ctx, insertedForTable) };

      // Resolve FK columns (composite and single)
      for (const fk of meta.fks) {
        // Skip if all FK columns already provided by override
        if (fk.src_cols.every((c) => c in row)) continue;
        const refKey = `${fk.ref_schema}.${fk.ref_table}`;
        if (refKey === meta.key) {
          // Self-FK: row 0 -> null (if nullable), row >= 1 -> link to first existing row!
          if (insertedForTable.length > 0 && rowIdx > 0) {
            for (let i = 0; i < fk.src_cols.length; i++) {
              const sc = fk.src_cols[i]!;
              const rc = fk.ref_cols[i]!;
              if (!(sc in row)) row[sc] = insertedForTable[0]![rc] ?? null;
            }
          } else {
            for (const sc of fk.src_cols) {
              if (!(sc in row) && meta.colMap.get(sc)?.is_nullable === "YES") row[sc] = null;
            }
          }
          continue;
        }
        const tuples = await getParentTuples(fk.ref_schema, fk.ref_table, fk.ref_cols);
        if (tuples.length > 0) {
          // Pick a distinct tuple per rowIdx when possible to avoid composite PK/UNIQUE collisions
          const chosen = tuples[rowIdx % tuples.length]!;
          for (let i = 0; i < fk.src_cols.length; i++) {
            const sc = fk.src_cols[i]!;
            const rc = fk.ref_cols[i]!;
            if (!(sc in row)) row[sc] = chosen[rc];
          }
        }
      }

      // Fill all remaining non-generated columns (INCLUDING nullable columns!)
      for (const col of meta.cols) {
        if (col.is_generated !== "NEVER") continue;
        if (col.column_name in row) continue;
        // Skip columns belonging to an unsatisfied nullable FK (if parent table was external/empty)
        const fkForCol = meta.fks.find((f) => f.src_cols.includes(col.column_name));
        if (fkForCol && col.is_nullable === "YES") {
          row[col.column_name] = null;
          continue;
        }
        row[col.column_name] = generateValueForColumn(meta, col, rowIdx, enums, ctx);
      }

      // Fix simple two-column inequality checks (e.g. col_a <> col_b or col_a < col_b)
      for (const ch of meta.checks) {
        const neq = /\(([a-z_]+)\s*<>\s*([a-z_]+)\)/.exec(ch);
        if (neq) {
          const [, a, b] = neq;
          if (a && b && a in row && b in row && row[a] != null && row[a] === row[b]) {
            const alt = ctx.userIds.find((u) => u !== row[a]);
            if (alt && meta.colMap.get(b)?.udt_name === "uuid") row[b] = alt;
          }
        }
        const lt = /\(([a-z_]+)\s*<\s*([a-z_]+)\)/.exec(ch);
        if (lt) {
          const [, a, b] = lt;
          if (a && b && a in row && b in row && typeof row[a] === "string" && typeof row[b] === "string") {
            if (row[a] === row[b]) {
              const alt = ctx.userIds.find((u) => u !== row[a]);
              if (alt) row[b] = alt;
            }
            if ((row[a] as string) > (row[b] as string)) {
              const tmp = row[a];
              row[a] = row[b];
              row[b] = tmp;
            }
          }
        }
      }

      // Build INSERT statement (skip undefined values so Postgres defaults apply, e.g. cv_settings.sections)
      const colsToInsert = meta.cols.filter((c) => c.is_generated === "NEVER" && c.column_name in row && row[c.column_name] !== undefined);
      const hasAlwaysId = colsToInsert.some((c) => c.identity_generation === "ALWAYS");
      const colList = colsToInsert.map((c) => q(c.column_name)).join(", ");
      const valPlaceholders = colsToInsert
        .map((c, idx) => {
          const p = `$${idx + 1}`;
          if (c.udt_name === "jsonb") return `${p}::text::jsonb`;
          if (c.udt_name === "json") return `${p}::text::json`;
          if (c.udt_name === "bytea") return `${p}::bytea`;
          if (c.udt_name === "inet") return `${p}::inet`;
          return p;
        })
        .join(", ");
      const params = colsToInsert.map((c) => {
        const v = row[c.column_name];
        if (v == null) return null;
        if (c.udt_name === "jsonb" || c.udt_name === "json") return JSON.stringify(v);
        return v;
      }) as postgres.ParameterOrJSON<never>[];

      try {
        const [ins] = await sql.begin(async (tx) => {
          await tx.unsafe(`set local session_replication_role = 'replica'`);
          return tx.unsafe<Record<string, unknown>[]>(
            `insert into ${q(meta.schema)}.${q(meta.table)} (${colList}) ${hasAlwaysId ? "overriding system value" : ""}
             values (${valPlaceholders})
             returning *`,
            params,
          );
        });
        if (ins) {
          insertedForTable.push(ins);
          okCount++;
          rowsInserted++;
        }
      } catch (err) {
        const msg = err instanceof Error ? err.message : String(err);
        errors.push(`${meta.key} [row ${rowIdx}]: ${msg}`);
        break;
      }
    }

    if (okCount > 0) {
      tablesSeeded++;
      // Invalidate parent cache entries for this table so downstream FKs see the newly seeded rows
      for (const ck of [...parentCache.keys()]) {
        if (ck.startsWith(`${meta.key}:`)) parentCache.delete(ck);
      }
    }
  }

  return { tablesChecked: ordered.length, tablesSeeded, rowsInserted, errors };
}

export { randomBytes };
