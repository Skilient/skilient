import { createHash } from "node:crypto";
import type postgres from "postgres";
import { importServiceTables, importTableRows, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Deterministically map a legacy Supabase bigint `cv_views.id` into a stable UUID for idempotent cutover import. */
function cvViewUuid(rawId: unknown): string {
  const s = String(rawId ?? "");
  if (UUID_RE.test(s)) return s;
  const h = createHash("sha256").update(`skilient:cv_views:${s}`).digest("hex");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-4${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

/**
 * Credentials' side of the W14 cutover import (docs/azure/credentials-status.md).
 * Imports all signing_keys (public halves), cv_settings, cv_records, cv_share_links, cv_views, cv_pdf_exports,
 * record_entries, record_claims, record_corrections, record_share_links, record_pdf_exports, and populates
 * `credentials.codes` from all imported cv_records and record_entries so existing verification codes resolve
 * unchanged against the existing public keys.
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "signing_keys", conflict: ["key_id"], mode: "upsert" },
  { table: "cv_settings", conflict: ["user_id"], mode: "upsert" },
  { table: "cv_records", conflict: ["id"], selfRef: { id: "id", parent: "superseded_by" } },
  { table: "cv_share_links", conflict: ["id"] },
  { table: "cv_views", conflict: ["id"] },
  { table: "cv_pdf_exports", conflict: ["id"] },
  { table: "record_entries", conflict: ["id"], deferredSelfRef: { id: "id", columns: ["supersedes", "superseded_by"] } },
  { table: "record_claims", conflict: ["id"] },
  { table: "record_corrections", conflict: ["id"] },
  { table: "record_share_links", conflict: ["id"] },
  { table: "record_pdf_exports", conflict: ["id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "society_officers", conflict: ["society_id", "user_id"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
  { table: "entitlements", conflict: ["subject_id", "key"], mode: "upsert" },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  const transformed: Record<string, readonly ImportRow[] | undefined> = { ...data };
  if (data.cv_views) {
    transformed.cv_views = data.cv_views.map((r) => ({ ...r, id: cvViewUuid(r.id) }));
  }
  const counts = await importServiceTables(sql, "credentials", OWNED_SPECS, transformed);
  // Populate credentials.codes from all imported CV records and Record entries so /verify/<code> resolves unchanged.
  const codes: ImportRow[] = [];
  for (const r of data.cv_records ?? []) {
    if (r.code) codes.push({ code: r.code, kind: "cv", created_at: r.issued_at ?? r.created_at ?? new Date().toISOString() });
  }
  for (const r of data.record_entries ?? []) {
    if (r.code) codes.push({ code: r.code, kind: "record", created_at: r.signed_at ?? r.created_at ?? new Date().toISOString() });
  }
  if (codes.length > 0) {
    counts.codes = await importTableRows(sql, "credentials", "codes", codes, { conflict: ["code"], mode: "ignore" });
  } else {
    counts.codes = 0;
  }
  return counts;
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "credentials", COPY_SPECS, data);
}
