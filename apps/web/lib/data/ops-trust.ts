import "server-only";

import { cache } from "react";
import { type CredentialStatus } from "@/lib/credentials/constants";
import { ageLabel, dayLabel } from "@/lib/format/time";
import type { StaffRole } from "@/lib/ops/nav";
import { cardsFor } from "@/lib/data/person-cards";
import { identity } from "@/lib/services/identity";
import { media } from "@/lib/services/media";
import { work } from "@/lib/services/work";
import { viewerClaims } from "@/lib/services/server";
import { StaffRole as WireStaffRole } from "@skilient/contracts/identity/v1/identity_pb";

/**
 * /ops trust reads (PRD 5.19, 5.26): credentials and GitHub review flags from work's staff methods, which refuse
 * anyone but a trust reviewer on a two-factor session (W13); names from people's cards in one call.
 */

export type { StaffRole };

/** The wire enum as the names /ops has always used. */
export const STAFF_ROLE_NAMES: Partial<Record<WireStaffRole, StaffRole>> = {
  [WireStaffRole.MODERATOR]: "moderator",
  [WireStaffRole.TRUST_REVIEWER]: "trust_reviewer",
  [WireStaffRole.ACCOUNTS]: "accounts",
  [WireStaffRole.SUPER_ADMIN]: "super_admin",
};

/**
 * Staff roles held by the signed-in user regardless of two-factor level.
 * Used ONLY by OpsLayout (UX-022) so non-staff users receive a 404 BEFORE any two-factor redirect.
 * Every operational read and mutation still checks `staffRoles()` (aal2 required) and service-side RBAC.
 */
export const heldStaffRoles = cache(async (): Promise<Set<StaffRole>> => {
  const claims = await viewerClaims();
  if (!claims) return new Set();
  const r = await (await identity()).staffRolesOf({ userIds: [claims.sub] });
  const roles = new Set<StaffRole>();
  for (const role of r.users[0]?.roles ?? []) {
    const name = STAFF_ROLE_NAMES[role];
    if (name) roles.add(name);
  }
  if (roles.has("super_admin")) return new Set<StaffRole>(["moderator", "trust_reviewer", "accounts", "super_admin"]);
  return roles;
});

/** The staff roles that count right now (two-factor on); super_admin implies every role. */
export const staffRoles = cache(async (): Promise<Set<StaffRole>> => {
  const claims = await viewerClaims();
  if (!claims || claims.aal !== "aal2") return new Set();
  return heldStaffRoles();
});

export interface CredentialQueueRow {
  id: string;
  student: string;
  username: string | null;
  university: string | null;
  title: string;
  issuer: string;
  suggestedIssuer: string | null;
  fileType: "pdf" | "image";
  status: CredentialStatus;
  claimedBy: string | null;
  claimedByMe: boolean;
  age: string;
  reviewedLabel: string | null;
}

export interface CredentialCase {
  id: string;
  student: string;
  username: string | null;
  university: string | null;
  title: string;
  issuer: string;
  issuedLabel: string;
  expiresLabel: string | null;
  verifyUrl: string | null;
  fileType: "pdf" | "image";
  fileKb: number;
  /** A 60-second signed URL, made with the reviewer's own session (storage RLS applies). */
  fileUrl: string | null;
  status: CredentialStatus;
  suggestedIssuer: string | null;
  recognisedIssuer: string | null;
  claimedBy: string | null;
  claimedByMe: boolean;
  reviewer: string | null;
  reviewReason: string | null;
  age: string;
  issuers: { id: string; name: string }[];
}

export interface FlagQueueRow {
  id: number;
  student: string;
  username: string | null;
  kind: string;
  commits: number;
  claimedBy: string | null;
  claimedByMe: boolean;
  age: string;
}

export interface FlagCase {
  id: number;
  student: string;
  kind: string;
  key: string;
  status: string;
  claimedBy: string | null;
  claimedByMe: boolean;
  age: string;
  commits: { repo: string; sha: string; lines: number; dateLabel: string; status: string }[];
}

export interface StorageUse {
  bucket: string;
  objects: number;
  bytes: number;
}

const doc = <T,>(r: { json: string }): T => JSON.parse(r.json || "null") as T;

export async function getCredentialQueue(status: "pending" | "reviewed"): Promise<CredentialQueueRow[]> {
  const rows = doc<{ id: string; user_id: string; title: string; issuer: string; suggested_issuer: string | null; file_type: string; status: CredentialStatus; claimed_by: string | null; claimed_by_me: boolean; created_at: string; reviewed_at: string | null }[]>(
    await (await work()).opsCredentialQueue({ status }),
  ) ?? [];
  const cards = await cardsFor(rows.flatMap((r) => [r.user_id, r.claimed_by]));
  return rows.map((r) => ({
    id: r.id,
    student: cards.get(r.user_id)?.name ?? "A student",
    username: cards.get(r.user_id)?.username ?? null,
    university: cards.get(r.user_id)?.university ?? null,
    title: r.title,
    issuer: r.issuer,
    suggestedIssuer: r.suggested_issuer,
    fileType: r.file_type === "pdf" ? "pdf" : "image",
    status: r.status,
    claimedBy: r.claimed_by ? (cards.get(r.claimed_by)?.name ?? "A reviewer") : null,
    claimedByMe: r.claimed_by_me ?? false,
    age: ageLabel(r.created_at),
    reviewedLabel: r.reviewed_at ? dayLabel(r.reviewed_at) : null,
  }));
}

export async function getCredentialCase(id: string): Promise<CredentialCase | null> {
  if (!/^[0-9a-f-]{36}$/i.test(id)) return null;
  const c = doc<{
    id: string; user_id: string; title: string; issuer: string; issued_on: string; expires_on: string | null; verify_url: string | null; file_path: string; file_type: string;
    file_bytes: number; status: CredentialStatus; suggested_issuer: string | null; recognised_issuer_id: string | null; claimed_by: string | null; claimed_by_me: boolean;
    reviewer_id: string | null; review_reason: string | null; created_at: string; file_deleted: boolean; file_url?: string | null;
  } | null>(await (await work()).opsCredentialCase({ id }));
  if (!c) return null;
  // The file's 60-second link comes with the case: work reads it from media (private files go to owners and services only).
  const cards = await cardsFor([c.user_id, c.claimed_by, c.reviewer_id]);
  return {
    id: c.id,
    student: cards.get(c.user_id)?.name ?? "A student",
    username: cards.get(c.user_id)?.username ?? null,
    university: cards.get(c.user_id)?.university ?? null,
    title: c.title,
    issuer: c.issuer,
    issuedLabel: dayLabel(c.issued_on),
    expiresLabel: c.expires_on ? dayLabel(c.expires_on) : null,
    verifyUrl: c.verify_url,
    fileType: c.file_type === "pdf" ? "pdf" : "image",
    fileKb: Math.max(1, Math.round(c.file_bytes / 1024)),
    fileUrl: c.file_url ?? null,
    status: c.status,
    suggestedIssuer: c.suggested_issuer,
    recognisedIssuer: c.recognised_issuer_id,
    claimedBy: c.claimed_by ? (cards.get(c.claimed_by)?.name ?? "A reviewer") : null,
    claimedByMe: c.claimed_by_me ?? false,
    reviewer: c.reviewer_id ? (cards.get(c.reviewer_id)?.name ?? "A reviewer") : null,
    reviewReason: c.review_reason,
    age: ageLabel(c.created_at),
    // web-status Q: work serves no list of recognised issuers yet; the suggested issuer still shows.
    issuers: c.suggested_issuer ? [{ id: c.suggested_issuer, name: c.suggested_issuer }] : [],
  };
}

export async function getFlagQueue(): Promise<FlagQueueRow[]> {
  const rows = doc<{ id: string; user_id: string; kind: string; commits: number; claimed_by: string | null; claimed_by_me: boolean; created_at: string }[]>(await (await work()).opsReviewFlagQueue({})) ?? [];
  const cards = await cardsFor(rows.flatMap((r) => [r.user_id, r.claimed_by]));
  return rows.map((r) => ({
    id: Number(r.id),
    student: cards.get(r.user_id)?.name ?? "A student",
    username: cards.get(r.user_id)?.username ?? null,
    kind: r.kind,
    commits: r.commits,
    claimedBy: r.claimed_by ? (cards.get(r.claimed_by)?.name ?? "A reviewer") : null,
    claimedByMe: r.claimed_by_me ?? false,
    age: ageLabel(r.created_at),
  }));
}

export async function getFlagCase(id: number): Promise<FlagCase | null> {
  if (!Number.isSafeInteger(id) || id < 1) return null;
  const f = doc<{ id: string; user_id: string; kind: string; key: string; status: string; claimed_by: string | null; claimed_by_me: boolean; created_at: string; commits: { repo: string; sha: string; lines: number; occurred_at: string; status: string }[] } | null>(
    await (await work()).opsReviewFlagCase({ id: String(id) }),
  );
  if (!f) return null;
  const cards = await cardsFor([f.user_id, f.claimed_by]);
  return {
    id: Number(f.id),
    student: cards.get(f.user_id)?.name ?? "A student",
    kind: f.kind,
    key: f.key,
    status: f.status,
    claimedBy: f.claimed_by ? (cards.get(f.claimed_by)?.name ?? "A reviewer") : null,
    claimedByMe: f.claimed_by_me ?? false,
    age: ageLabel(f.created_at),
    commits: (f.commits ?? []).map((c) => ({ repo: c.repo, sha: c.sha, lines: c.lines, dateLabel: dayLabel(c.occurred_at), status: c.status })),
  };
}

/** Storage used per bucket against the quota (media's StorageUsage; staff with two-factor). */
export async function getStorageUsage(): Promise<{ buckets: StorageUse[]; total: number; quota: number } | null> {
  const r = await (await media()).storageUsage({}).catch(() => null);
  if (!r) return null;
  const buckets = r.buckets.map((b) => ({ bucket: b.bucket, objects: Number(b.objects), bytes: Number(b.bytes) }));
  return { buckets, total: buckets.reduce((s, b) => s + b.bytes, 0), quota: Number(r.quotaBytes || 1_073_741_824) };
}
