import "server-only";

import { headers } from "next/headers";
import type { CvTemplate } from "@/lib/cv/document";
import { verifyStatus, type VerifyStatus } from "@/lib/cv/status";
import { CV_SECTIONS, type CvSection, type CvSnapshotV1, type CvTier } from "@/lib/cv/types";
import { parseJson } from "@/lib/data/service-errors";
import { dayLabel } from "@/lib/format/time";
import { logger, requestIdFrom } from "@/lib/log";
import { keyedHash } from "@/lib/security/hash";
import { clientIp, userAgent } from "@/lib/security/request-meta";
import { credentials } from "@/lib/services/credentials";
import { reasonOf } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";
import { checkEnvelope, envelopeOf, normaliseCode } from "@/lib/cv/signing/sign.ts";

/**
 * Verified CV reads (PRD 5.18): the owner's CV page, a share link, and the public verify lookup. Credentials
 * signs and keeps the records; the first CV is issued by it the first time the student opens /me/cv.
 */

export interface CvVersion {
  id: string;
  code: string;
  version: number;
  issuedAt: string;
  issuedLabel: string;
  revokedLabel: string | null;
  revokedReason: string | null;
  superseded: boolean;
  source: string;
}

export interface CvShareLink {
  id: string;
  label: string | null;
  expiresLabel: string | null;
  expired: boolean;
  revoked: boolean;
  viewCount: number;
  createdLabel: string;
}

export interface CvExport {
  id: string;
  code: string;
  template: CvTemplate;
  paper: "a4" | "letter";
  createdLabel: string;
  fileDeleted: boolean;
}

export type MyCv =
  | { state: "not_eligible" }
  | { state: "unavailable" }
  | {
      state: "ok";
      latest: CvVersion & { snapshot: CvSnapshotV1 | null; revoked: boolean };
      versions: CvVersion[];
      settings: { sections: CvSection[]; showPercentile: boolean; showEmail: boolean; visibility: "private" | "link" | "recruiters" };
      links: CvShareLink[];
      views: { last30: number; total: number };
      exports: CvExport[];
      tier: CvTier | null;
      canShare: boolean;
      isSpark: boolean;
      rights: { pdfExport: boolean; templates: boolean; refreshOnDemand: boolean };
      nextRefreshLabel: string;
      username: string;
    };

const SPARK_UP: CvTier[] = ["spark", "flare", "shine", "radiant", "luminary"];
const ALL_SECTIONS: CvSection[] = [...CV_SECTIONS];

/** 00:30 PKT on the 1st of next month, as "1 November". */
export function nextRefreshLabel(now = new Date()): string {
  const pkt = new Date(now.getTime() + 5 * 3600_000);
  const next = new Date(Date.UTC(pkt.getUTCFullYear(), pkt.getUTCMonth() + 1, 1));
  return new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "long", timeZone: "UTC" }).format(next);
}

export interface RecordRow {
  id: string;
  code: string;
  version: number;
  issued_at: string;
  expires_at: string | null;
  revoked_at: string | null;
  revoked_reason: string | null;
  superseded: boolean;
  source: string;
  snapshot: unknown;
}

export interface MyCvDoc {
  settings: { sections: CvSection[]; show_percentile: boolean | null; show_email: boolean; visibility: "private" | "link" | "recruiters" } | null;
  default_sections: CvSection[];
  records: RecordRow[];
  links: { id: string; label: string | null; expires_at: string | null; view_count: number; created_at: string }[];
  views: { total: number; last_30_days: number };
  exports: { id: string; record_id: string; template: string; paper: string; created_at: string; file_deleted: boolean }[];
  tier: CvTier | null;
  username: string | null;
  leaderboard_opt_out: boolean;
  rights: { pdf_export: boolean; templates: boolean; refresh_on_demand: boolean };
}

function version(r: RecordRow): CvVersion {
  return {
    id: r.id,
    code: r.code,
    version: r.version,
    issuedAt: r.issued_at,
    issuedLabel: dayLabel(r.issued_at),
    revokedLabel: r.revoked_at ? dayLabel(r.revoked_at) : null,
    revokedReason: r.revoked_reason,
    superseded: r.superseded,
    source: r.source,
  };
}

/** The raw CV page document (also what the PDF route reads the version's snapshot from). */
export async function readMyCvDoc(): Promise<MyCvDoc | null> {
  return parseJson<MyCvDoc>((await (await credentials()).myCv({})).json);
}

export async function getMyCv(): Promise<MyCv> {
  if (!(await viewerId())) return { state: "not_eligible" };
  let doc = await readMyCvDoc();
  if (!doc?.records.length) {
    // First visit: credentials signs the student's first CV (decisions.md 2026-10-01).
    try {
      await (await credentials()).issueCv({ action: "ensure" });
    } catch (error) {
      const h = await headers();
      const reason = reasonOf(error, "credentials");
      logger.warn("cv.ensure", { request_id: requestIdFrom(h), action: "cv.ensure", outcome: "refused", error_code: reason ?? "unknown" });
      return reason === "cv_not_eligible" || reason === "not_eligible" ? { state: "not_eligible" } : { state: "unavailable" };
    }
    doc = await readMyCvDoc();
    if (!doc?.records.length) return { state: "unavailable" };
  }

  const rows = doc.records;
  const newest = rows[0]!;
  const codeOf = new Map(rows.map((r) => [r.id, r.code]));
  const now = Date.now();
  const tier = doc.tier;
  return {
    state: "ok",
    latest: { ...version(newest), snapshot: (newest.snapshot as CvSnapshotV1 | null) ?? null, revoked: newest.revoked_at !== null },
    versions: rows.map(version),
    settings: {
      sections: doc.settings?.sections ?? doc.default_sections ?? ALL_SECTIONS,
      showPercentile: doc.settings?.show_percentile ?? !doc.leaderboard_opt_out,
      showEmail: doc.settings?.show_email ?? false,
      visibility: doc.settings?.visibility ?? "link",
    },
    links: doc.links.map((l) => ({
      id: l.id,
      label: l.label,
      expiresLabel: l.expires_at ? dayLabel(l.expires_at) : null,
      expired: l.expires_at !== null && new Date(l.expires_at).getTime() <= now,
      revoked: false,
      viewCount: l.view_count,
      createdLabel: dayLabel(l.created_at),
    })),
    views: { last30: doc.views.last_30_days, total: doc.views.total },
    exports: doc.exports.map((e) => ({
      id: e.id,
      code: codeOf.get(e.record_id) ?? "",
      template: e.template as CvTemplate,
      paper: e.paper as "a4" | "letter",
      createdLabel: dayLabel(e.created_at),
      fileDeleted: e.file_deleted,
    })),
    tier,
    canShare: true,
    isSpark: tier !== null && SPARK_UP.includes(tier),
    rights: { pdfExport: doc.rights.pdf_export, templates: doc.rights.templates, refreshOnDemand: doc.rights.refresh_on_demand },
    nextRefreshLabel: nextRefreshLabel(),
    username: doc.username ?? "",
  };
}

// ---------------------------------------------------------------------------------------
// Share links (anyone with the link)
// ---------------------------------------------------------------------------------------

export type SharedCv =
  | { state: "invalid" }
  | { state: "unavailable" }
  | { state: "ok"; username: string; code: string; issuedAt: string; snapshot: CvSnapshotV1 };

export async function getSharedCv(token: string): Promise<SharedCv> {
  if (!/^[A-Za-z0-9_-]{43}$/.test(token)) return { state: "invalid" };
  const h = await headers();
  // One view per viewer per link per day, keyed without storing the IP.
  const viewerKey = keyedHash(`cv-view:${clientIp(h) ?? "unknown"}|${userAgent(h)}`);
  const r = await (await credentials()).openSharedCv({ token, viewerKey });
  if (!r.state || r.state === "invalid") return { state: "invalid" };
  if (r.state !== "ok" || !r.snapshotJson || !r.code || !r.issuedAt) return { state: "unavailable" };
  return { state: "ok", username: r.username, code: r.code, issuedAt: r.issuedAt, snapshot: JSON.parse(r.snapshotJson) as CvSnapshotV1 };
}

// ---------------------------------------------------------------------------------------
// Verify (anyone)
// ---------------------------------------------------------------------------------------

export type VerifyResult =
  | { status: "rate_limited" }
  | { status: "not_found"; code: string | null }
  | { status: "revoked"; code: string; issuedLabel: string; revokedLabel: string }
  | {
      status: Exclude<VerifyStatus, "not_found" | "revoked">;
      code: string;
      issuedAt: string;
      issuedLabel: string;
      expiresLabel: string;
      supersededLabel: string | null;
      keyId: string;
      pdfChecked: boolean;
      pdfMatches: boolean | null;
      signatureValid: boolean;
      snapshot: CvSnapshotV1;
    };

export async function verifyCode(rawCode: string, pdfHash: string | null): Promise<VerifyResult> {
  const code = normaliseCode(rawCode);
  const h = await headers();
  // PRD 5.18: 30 lookups a minute per IP (shared across replicas in credentials, W13 Q6).
  const c = await credentials();
  const allowed = (await c.checkRateLimit({ scope: "cv_verify", subjectHash: keyedHash(`cv_verify:${clientIp(h) ?? "unknown"}`) })).allowed;
  if (!allowed) return { status: "rate_limited" };
  if (!code) return { status: "not_found", code: null };
  const hash = pdfHash && /^[0-9a-f]{64}$/.test(pdfHash) ? pdfHash : "";
  const data = await c.verifyCv({ code, pdfHash: hash });
  if (!data.found) return { status: "not_found", code };
  if (data.revokedAt) {
    return { status: "revoked", code: data.code, issuedLabel: dayLabel(data.issuedAt), revokedLabel: dayLabel(data.revokedAt) };
  }
  const snapshot = (data.snapshotJson ? JSON.parse(data.snapshotJson) : null) as CvSnapshotV1;
  const signatureValid =
    !!data.snapshotJson && !!data.keyId && !!data.publicKey && !!data.snapshotHash && !!data.signature && !!data.expiresAt &&
    (await checkEnvelope(
      envelopeOf({ code: data.code, key_id: data.keyId, issued_at: data.issuedAt, expires_at: data.expiresAt, snapshot: snapshot as unknown as Record<string, unknown> }),
      data.snapshotHash,
      data.signature,
      data.publicKey,
    )) === "valid";
  if (!signatureValid) {
    logger.error("cv.verify", { request_id: requestIdFrom(h), action: "cv.verify", outcome: "error", error_code: "signature_mismatch" });
  }
  const status = verifyStatus({
    found: true,
    revoked: false,
    signatureValid,
    pdfMismatch: data.pdfChecked && data.pdfMatches === false,
    superseded: Boolean(data.supersededAt),
    expired: !!data.expiresAt && new Date(data.expiresAt).getTime() < Date.now(),
  }) as Exclude<VerifyStatus, "not_found" | "revoked">;
  return {
    status,
    code: data.code,
    issuedAt: data.issuedAt,
    issuedLabel: dayLabel(data.issuedAt),
    expiresLabel: data.expiresAt ? dayLabel(data.expiresAt) : "",
    supersededLabel: data.supersededAt ? dayLabel(data.supersededAt) : null,
    keyId: data.keyId,
    pdfChecked: data.pdfChecked,
    pdfMatches: data.pdfMatches ?? null,
    signatureValid,
    snapshot,
  };
}

// ---------------------------------------------------------------------------------------
// Staff
// ---------------------------------------------------------------------------------------

export interface OpsCvRow {
  id: string;
  username: string | null;
  fullName: string | null;
  code: string;
  version: number;
  issuedLabel: string;
  revokedLabel: string | null;
  revokedReason: string | null;
  superseded: boolean;
}

export async function getOpsCvRecords(query: string): Promise<OpsCvRow[]> {
  if (query.trim().length < 3) return [];
  const rows = parseJson<
    { id: string; username: string | null; full_name: string | null; code: string; version: number; issued_at: string; revoked_at: string | null; revoked_reason: string | null; superseded: boolean }[]
  >((await (await credentials()).opsCvRecords({ query })).json);
  return (rows ?? []).map((r) => ({
    id: r.id,
    username: r.username,
    fullName: r.full_name,
    code: r.code,
    version: r.version,
    issuedLabel: dayLabel(r.issued_at),
    revokedLabel: r.revoked_at ? dayLabel(r.revoked_at) : null,
    revokedReason: r.revoked_reason,
    superseded: r.superseded,
  }));
}

/** Views of the signed-in student's CV in the last 30 days (counts only; names are a Pro feature). */
// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getCvViewsLast30Days(_userId?: string): Promise<number> {
  const doc = await readMyCvDoc().catch(() => null);
  return doc?.views.last_30_days ?? 0;
}
