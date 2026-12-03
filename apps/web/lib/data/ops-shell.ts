import "server-only";

import { ageLabel, dayLabel } from "@/lib/format/time";
import { identity } from "@/lib/services/identity";
import { doc } from "@/lib/services/doc";
import { trust } from "@/lib/services/trust";
import { STAFF_ROLE_NAMES } from "@/lib/data/ops-trust";
import type { StaffRole } from "@/lib/ops/nav";

/**
 * Ops shell reads (PRD 5.26): the inbox, staff roles and the audit log. Each is one SQL
 * function that checks the caller's staff role on a two-factor session.
 */

export interface InboxQueue {
  queue: string;
  total: number;
  unclaimed: number;
  mine: number;
  overdue: number;
  oldestAge: string;
  slaHours: number;
  claimable: boolean;
}

export interface InboxItem {
  queue: string;
  id: string;
  title: string;
  detail: string | null;
  age: string;
  href: string;
  claimable: boolean;
  overdue: boolean;
  claimedBy: string | null;
  claimedByMe: boolean;
}

interface RawInbox {
  queues: { queue: string; total: number; unclaimed: number; mine: number; overdue: number; oldest: string; sla_hours: number; claimable: boolean }[];
  items: {
    queue: string;
    id: string;
    title: string;
    detail: string | null;
    waiting_since: string;
    href: string;
    claimable: boolean;
    overdue: boolean;
    claimed_by_name: string | null;
    claimed_by_me: boolean | null;
  }[];
}

export async function getInbox(queue: string | null): Promise<{ queues: InboxQueue[]; items: InboxItem[] }> {
  const raw = doc<RawInbox>((await (await trust()).opsInbox({ queue: queue ?? "" })).json);
  const now = new Date();
  return {
    queues: raw.queues.map((q) => ({
      queue: q.queue,
      total: q.total,
      unclaimed: q.unclaimed,
      mine: q.mine,
      overdue: q.overdue,
      oldestAge: ageLabel(q.oldest, now),
      slaHours: q.sla_hours,
      claimable: q.claimable,
    })),
    items: raw.items.map((i) => ({
      queue: i.queue,
      id: i.id,
      title: i.title,
      detail: i.detail,
      age: ageLabel(i.waiting_since, now),
      href: i.href,
      claimable: i.claimable,
      overdue: i.overdue,
      claimedBy: i.claimed_by_name,
      claimedByMe: i.claimed_by_me === true,
    })),
  };
}

export interface StaffMember {
  userId: string;
  name: string;
  email: string;
  roles: StaffRole[];
  since: string;
  isMe: boolean;
  twoFactor: boolean;
}

export async function getStaff(): Promise<StaffMember[]> {
  const r = await (await identity()).opsStaff({});
  const raw = r.members.map((m) => ({
    user_id: m.userId,
    name: m.name || null,
    email: m.email,
    roles: m.roles.map((x) => STAFF_ROLE_NAMES[x]).filter((x): x is StaffRole => !!x),
    since: m.since,
    is_me: m.isMe,
    two_factor: m.twoFactor,
  }));
  return raw.map((s) => ({
    userId: s.user_id,
    name: s.name ?? s.email,
    email: s.email,
    roles: s.roles,
    since: dayLabel(s.since),
    isMe: s.is_me,
    twoFactor: s.two_factor,
  }));
}

export interface AuditFilters {
  staff?: string;
  action?: string;
  targetType?: string;
  targetId?: string;
  from?: string;
  to?: string;
}

export interface AuditRow {
  id: string;
  staffId: string;
  staffName: string;
  action: string;
  targetType: string;
  targetId: string;
  reason: string;
  before: unknown;
  after: unknown;
  createdAt: string;
  when: string;
  /** Another service's row: trust holds ids only, the full row (reason, before and after) stays with that service. */
  service: string | null;
}

const stamp = new Intl.DateTimeFormat("en-GB", { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Karachi" });

export async function getAudit(filters: AuditFilters, before: string | null, limit = 50): Promise<AuditRow[]> {
  const res = await (await trust()).opsAuditSearch({
    staffId: filters.staff ?? "",
    action: filters.action ?? "",
    targetType: filters.targetType ?? "",
    targetId: filters.targetId ?? "",
    from: filters.from ?? "",
    to: filters.to ?? "",
    before: before ?? "",
    limit,
  });
  const raw = doc<
    { id: string; staff_id: string; staff_name: string | null; action: string; target_type: string; target_id: string; reason: string; before: unknown; after: unknown; created_at: string; service?: string }[]
  >(res.json);
  return raw.map((r) => ({
    id: r.id,
    staffId: r.staff_id,
    staffName: r.staff_name ?? "Former staff",
    action: r.action,
    targetType: r.target_type,
    targetId: r.target_id,
    reason: r.reason,
    before: r.before,
    after: r.after,
    service: r.service ?? null,
    createdAt: r.created_at,
    when: stamp.format(new Date(r.created_at)),
  }));
}

export async function getAuditFilterOptions(): Promise<{ actions: string[]; targetTypes: string[]; staff: { id: string; name: string }[] }> {
  const raw = doc<{ actions: string[]; target_types: string[]; staff: { id: string; name: string }[] }>((await (await trust()).opsAuditFilters({})).json);
  return { actions: raw.actions, targetTypes: raw.target_types, staff: raw.staff };
}
