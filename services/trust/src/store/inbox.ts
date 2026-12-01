import type { QueueItem } from "../ports";
import { stamp, type Db } from "./db";

/**
 * `ops_inbox(queue)`: trust's own queues (reports for moderators, feedback for any staff, appeals for their deciders)
 * and the owners' queues read once each (`others`), with counts, ages against each queue's promise, and claims.
 */
export const SLA: Record<string, { hours: number; claimable: boolean }> = {
  reports: { hours: 24, claimable: true },
  credentials: { hours: 72, claimable: true },
  github_flags: { hours: 72, claimable: true },
  code_checks: { hours: 48, claimable: true },
  ranking_flags: { hours: 72, claimable: true },
  feedback: { hours: 168, claimable: true },
  appeals: { hours: 72, claimable: true },
  societies: { hours: 72, claimable: true },
  organizations: { hours: 72, claimable: false },
  university_claims: { hours: 72, claimable: false },
  university_domains: { hours: 72, claimable: false },
  billing_tasks: { hours: 72, claimable: false },
};

export async function inbox(db: Db, p: { me: string; moderator: boolean; deciders: string[]; others: QueueItem[]; queue: string; now?: number }) {
  const own = await db<{ queue: string; id: string; title: string; detail: string | null; waiting_since: Date; claimed_by: string | null; href: string }[]>`
    select 'reports' as queue, c.id::text, c.target_type as title,
           left(coalesce(c.snapshot->>'body', c.snapshot->>'bio', c.snapshot->>'title', ''), 120) as detail,
           c.opened_at as waiting_since, c.claimed_by::text, '/ops/reports/' || c.id as href
      from trust.report_cases c where ${p.moderator} and c.status = 'open'
    union all
    select 'feedback', f.id::text, f.type, left(f.body, 120), f.created_at, f.claimed_by::text, '/ops/feedback/' || f.id
      from trust.feedback f where f.status in ('received', 'reviewing')
    union all
    select 'appeals', a.id::text, a.decision_type, left(a.body, 120), a.created_at, a.claimed_by::text, '/ops/appeals/' || a.id
      from trust.appeals a where a.status = 'pending' and a.decider_role = any(${p.deciders}::text[])`;
  const now = p.now ?? Date.now();
  const items = [
    ...own.map((i) => ({
      queue: i.queue,
      id: i.id,
      title: i.title,
      detail: i.detail,
      at: new Date(i.waiting_since),
      claimedBy: i.claimed_by,
      name: i.claimed_by ? `$name:${i.claimed_by}` : null,
      mine: i.claimed_by === null ? null : i.claimed_by === p.me,
      href: i.href,
    })),
    ...p.others
      .filter((i) => i.waitingSince)
      .map((i) => ({
        queue: i.queue,
        id: i.id,
        title: i.title,
        detail: i.detail,
        at: new Date(i.waitingSince),
        claimedBy: i.claimedBy,
        name: i.claimedByName ?? (i.claimedBy && i.claimedBy !== "me" && i.claimedBy !== "other" ? `$name:${i.claimedBy}` : null),
        mine: i.claimedBy === null ? null : i.claimedBy === "me" || i.claimedBy === p.me,
        href: i.href,
      })),
  ].sort((a, b) => a.at.getTime() - b.at.getTime());
  const overdue = (i: { queue: string; at: Date }) => i.at.getTime() < now - SLA[i.queue]!.hours * 3600 * 1000;
  const queues = [...new Set(items.map((i) => i.queue))]
    .map((q) => {
      const xs = items.filter((i) => i.queue === q);
      return {
        queue: q,
        total: xs.length,
        unclaimed: xs.filter((i) => i.claimedBy === null).length,
        mine: xs.filter((i) => i.mine === true).length,
        overdue: xs.filter(overdue).length,
        oldest: stamp(xs[0]!.at),
        sla_hours: SLA[q]!.hours,
        claimable: SLA[q]!.claimable,
      };
    })
    .sort((a, b) => (a.oldest ?? "").localeCompare(b.oldest ?? ""));
  const list = items
    .filter((i) => p.queue === "" || i.queue === p.queue)
    .slice(0, 200)
    .map((i) => ({
      queue: i.queue,
      id: i.id,
      title: i.title,
      detail: i.detail,
      waiting_since: stamp(i.at),
      href: i.href,
      claimable: SLA[i.queue]!.claimable,
      overdue: overdue(i),
      claimed_by_name: i.name,
      claimed_by_me: i.mine,
    }));
  return { queues, items: list };
}
