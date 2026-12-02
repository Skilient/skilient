import "server-only";

import { cache } from "react";
import { ageLabel, shortTime } from "@/lib/format/time";
import { doc } from "@/lib/services/doc";
import { trust } from "@/lib/services/trust";
import { staffRoles } from "@/lib/data/ops-trust";

/**
 * /ops moderation reads (PRD 5.12, 5.26), from trust (W13). Every read refuses anyone but a moderator on a
 * two-factor session; staff never read chats except the messages a reporter attached.
 */

export type ReportTarget = "post" | "comment" | "message" | "profile" | "venture" | "society" | "event" | "event_registration" | "record_entry" | "swap";
export type CaseStatus = "open" | "resolved";

/** A moderator with two-factor on (is_staff checks the aal2 claim). */
export const isModerator = cache(async (): Promise<boolean> => {
  return (await staffRoles()).has("moderator");
});

export interface QueueRow {
  id: string;
  targetType: ReportTarget;
  reports: number;
  softSignal: boolean;
  reasons: string[];
  excerpt: string;
  ownerName: string | null;
  status: CaseStatus;
  claimedBy: string | null;
  claimedByMe: boolean;
  age: string;
}

interface RawQueueRow {
  id: string;
  target_type: ReportTarget;
  reports: number;
  soft_signal: boolean;
  reasons: string[] | null;
  excerpt: string;
  owner_name: string | null;
  status: CaseStatus;
  claimed_by_name: string | null;
  claimed_by_me: boolean | null;
  opened_at: string;
}

export async function getQueue(status: "open" | "resolved"): Promise<QueueRow[]> {
  const r = await (await trust()).opsQueue({ status });
  return (doc<RawQueueRow[] | null>(r.json) ?? []).map((r) => ({
    id: r.id,
    targetType: r.target_type,
    reports: r.reports,
    softSignal: r.soft_signal,
    reasons: r.reasons ?? [],
    excerpt: r.excerpt,
    ownerName: r.owner_name,
    status: r.status,
    claimedBy: r.claimed_by_name,
    claimedByMe: r.claimed_by_me ?? false,
    age: ageLabel(r.opened_at),
  }));
}

export interface CaseDetail {
  id: string;
  targetType: ReportTarget;
  snapshot: Record<string, unknown>;
  reportsCount: number;
  softSignal: boolean;
  status: CaseStatus;
  openedAge: string;
  resolvedAt: string | null;
  resolvedBy: string | null;
  resolutionReason: string | null;
  claimedBy: string | null;
  claimedByMe: boolean;
  owner: { name: string; username: string | null; cases: number; actioned: number; warnings: number } | null;
  reports: { reason: string; detail: string | null; time: string; reporter: string; reporterReports: number; reporterUpheld: number }[];
  messages: { id: string; body: string; hadImage: boolean; time: string; reported: boolean; sender: string | null }[];
}

export async function getCase(id: string): Promise<CaseDetail | null> {
  if (!/^[0-9a-f-]{36}$/.test(id)) return null;
  const data = doc<Record<string, never> | null>((await (await trust()).opsCase({ caseId: id })).json);
  if (!data) return null;
  const c = data;
  const owner = c.owner as Record<string, unknown> | null;
  return {
    id: c.id,
    targetType: c.target_type,
    snapshot: (c.snapshot ?? {}) as Record<string, unknown>,
    reportsCount: c.reports_count,
    softSignal: c.soft_signal,
    status: c.status,
    openedAge: ageLabel(c.opened_at),
    resolvedAt: c.resolved_at ? shortTime(c.resolved_at) : null,
    resolvedBy: c.resolved_by ?? null,
    resolutionReason: c.resolution_reason ?? null,
    claimedBy: c.claimed_by ?? null,
    claimedByMe: c.claimed_by_me ?? false,
    owner: owner
      ? {
          name: String(owner.name),
          username: (owner.username as string | null) ?? null,
          cases: Number(owner.cases),
          actioned: Number(owner.actioned),
          warnings: Number(owner.warnings),
        }
      : null,
    reports: ((c.reports ?? []) as Record<string, unknown>[]).map((r) => ({
      reason: String(r.reason),
      detail: (r.detail as string | null) ?? null,
      time: shortTime(String(r.created_at)),
      reporter: String(r.reporter),
      reporterReports: Number(r.reporter_reports),
      reporterUpheld: Number(r.reporter_upheld),
    })),
    messages: ((c.messages ?? []) as Record<string, unknown>[]).map((m) => ({
      id: String(m.message_id),
      body: String(m.body ?? ""),
      hadImage: Boolean(m.had_image),
      time: shortTime(String(m.sent_at)),
      reported: Boolean(m.is_reported),
      sender: (m.sender as string | null) ?? null,
    })),
  };
}

export interface ModerationNotice {
  targetType: ReportTarget;
  excerpt: string;
  /** open, resolved, or the action's outcome (removed). */
  status: string;
  reason: string | null;
  /** dismiss/remove/clear_profile/unlist/warn */
  action: string | null;
}

/** For the person whose content was moderated: what and why (never who). */
export async function getMyModerationNotice(id: string): Promise<ModerationNotice | null> {
  if (!/^[0-9a-f-]{36}$/.test(id)) return null;
  const r = await (await trust()).myModerationNotice({ caseId: id });
  if (!r.found) return null;
  return { targetType: r.targetType as ReportTarget, excerpt: r.excerpt, status: r.status, reason: r.reason || null, action: r.action || null };
}
