import { publish, limitOf, entitled, type Tx } from "./db";
import { refused } from "../refusals";

/**
 * Going over a lower plan's limits (the stack's `apply_org_limits`, billing's on the stack; market's tables): when an
 * organisation's seats, live posts or API access drop (billing's entitlement.changed), the members over the seat limit
 * become inactive (the ones the admin chose to keep first, then admins, then the earliest to join; open invites go
 * first), the newest live posts over the limit pause, and below API access the tokens are revoked and webhooks stop.
 * Nothing is deleted. The admins and billing members get `billing_limits_applied` when anything changed.
 */
export const LIMIT_KEYS = ["seats", "org.seats", "jobs.active_posts", "api.access"];

export async function applyOrgLimits(tx: Tx, orgId: string): Promise<{ members: number; paused_posts: number; tokens: number }> {
  const [org] = await tx`select 1 from market.organizations where id = ${orgId}`;
  if (!org) return { members: 0, paused_posts: 0, tokens: 0 };
  await tx`select pg_advisory_xact_lock(hashtextextended(${`org-seats:${orgId}`}, 0))`;
  const seats = (await limitOf(tx, orgId, "seats")) ?? 1;
  const posts = (await limitOf(tx, orgId, "jobs.active_posts")) ?? 1;
  let members = 0;
  const [used] = await tx<{ n: number }[]>`
    select ((select count(*) from market.org_members m where m.org_id = ${orgId} and m.status = 'active' and m.role <> 'billing')
          + (select count(*) from market.org_invites i where i.org_id = ${orgId} and i.used_at is null and i.revoked_at is null and i.expires_at > now() and i.role <> 'billing'))::int as n`;
  if (used!.n > seats) {
    await tx`update market.org_invites set revoked_at = now() where org_id = ${orgId} and used_at is null and revoked_at is null and expires_at > now() and role <> 'billing'`;
    const r = await tx`
      with ranked as (
        select m.user_id, row_number() over (order by m.seat_keep desc, (m.role = 'admin') desc, m.created_at) as n
          from market.org_members m where m.org_id = ${orgId} and m.status = 'active' and m.role <> 'billing')
      update market.org_members m set status = 'inactive' from ranked r where m.org_id = ${orgId} and m.user_id = r.user_id and r.n > ${seats}`;
    members = r.count;
  }
  const paused = await tx`
    with ranked as (select j.id, row_number() over (order by j.published_at nulls last, j.created_at) as n from market.job_posts j where j.org_id = ${orgId} and j.status = 'live')
    update market.job_posts j set status = 'paused', paused_at = now() from ranked r where j.id = r.id and r.n > ${posts}`;
  let tokens = 0;
  if (!(await entitled(tx, orgId, "api.access"))) {
    tokens = (await tx`update market.api_tokens set revoked_at = now() where org_id = ${orgId} and revoked_at is null`).count;
    await tx`update market.api_webhooks set active = false where org_id = ${orgId} and active`;
  }
  const out = { members, paused_posts: paused.count, tokens };
  if (members + paused.count + tokens > 0) {
    const readers = await tx<{ user_id: string }[]>`select user_id::text from market.org_members where org_id = ${orgId} and status = 'active' and role in ('admin', 'billing')`;
    if (readers.length)
      await publish(tx, [
        { type: "market.notice_batch", subjects: [], payload: { user_ids: readers.map((r) => r.user_id), actor_id: null, notice_type: "billing_limits_applied", entity_type: "organization", entity_id: orgId, data: { ...out, subject: "org" } } },
      ]);
  }
  return out;
}

/** `choose_seats(keep)`: before a seat downgrade the admin chooses who keeps a seat (at least one admin). */
export async function chooseSeats(tx: Tx, orgId: string, keep: readonly string[]): Promise<void> {
  const team = await tx<{ user_id: string; role: string }[]>`select user_id::text, role::text from market.org_members where org_id = ${orgId} and role <> 'billing'`;
  const ids = new Set(team.map((m) => m.user_id));
  if (keep.some((k) => !ids.has(k))) throw refused("choose_people_on_your_team");
  if (keep.length > 0 && !team.some((m) => m.role === "admin" && keep.includes(m.user_id))) throw refused("keep_at_least_one_admin");
  await tx`update market.org_members set seat_keep = (user_id = any(${[...keep]}::uuid[])) where org_id = ${orgId}`;
}

/** `reopen_paused_job(id)`: a paused post comes back when there is a free live slot. */
export async function reopenPausedJob(tx: Tx, orgId: string, jobId: string): Promise<void> {
  await tx`select pg_advisory_xact_lock(hashtextextended(${`job-slots:${orgId}`}, 0))`;
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.job_posts where org_id = ${orgId} and status = 'live'`;
  if (n!.n >= ((await limitOf(tx, orgId, "jobs.active_posts")) ?? 1)) throw refused("your_plan_s_live_posts_are_all_in_use");
  const r = await tx`update market.job_posts set status = 'live', paused_at = null where id = ${jobId} and org_id = ${orgId} and status = 'paused'`;
  if (r.count === 0) throw refused("that_post_isn_t_paused");
}
