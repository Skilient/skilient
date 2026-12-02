import type { Db, Row } from "./db";

/**
 * Billing's read of market (W12; billing its only caller): what billing needs to invoice and notify organisations
 * and universities and to check a caller's seat, from market's own tables. Names stay in market's reply, never in an
 * event. `require_org`'s and `require_uni`'s joins are kept (a recruiter's profile; an official's at that university).
 */
export async function billingSubjects(db: Db, q: { orgIds: string[]; universityIds: string[]; userId: string | null; query: string }): Promise<Row> {
  const [org] = q.userId
    ? await db<{ org_id: string; role: string; status: string; verified: boolean }[]>`
        select m.org_id::text, m.role::text, m.status::text, o.status = 'verified' as verified
          from market.org_members m join market.organizations o on o.id = m.org_id
          join market.members p on p.user_id = m.user_id and p.role = 'recruiter'
         where m.user_id = ${q.userId} and m.status = 'active'
         order by m.created_at limit 1`
    : [];
  const [uni] = q.userId
    ? await db<{ university_id: string; role: string }[]>`
        select ua.university_id::text, ua.role::text from market.university_admins ua
          join market.members p on p.user_id = ua.user_id and p.role in ('university_admin', 'faculty') and p.university_id = ua.university_id and p.status <> 'deleting'
         where ua.user_id = ${q.userId}`
    : [];
  const orgIds = [...new Set([...q.orgIds, ...(org ? [org.org_id] : [])])].slice(0, 500);
  const uniIds = [...new Set([...q.universityIds, ...(uni ? [uni.university_id] : [])])].slice(0, 500);
  const orgs = orgIds.length
    ? await db<Row[]>`
        select o.id::text, o.name, o.domain, o.city, o.status::text,
               coalesce((select jsonb_agg(m.user_id::text order by m.user_id) from market.org_members m where m.org_id = o.id and m.status = 'active' and m.role in ('admin', 'billing')), '[]') as readers,
               ((select count(*) from market.org_members m where m.org_id = o.id and m.status = 'active' and m.role <> 'billing')
                + (select count(*) from market.org_invites i where i.org_id = o.id and i.used_at is null and i.revoked_at is null and i.expires_at > now() and i.role <> 'billing'))::int as seats_used,
               (select count(*) from market.job_posts j where j.org_id = o.id and j.status = 'live')::int as live_posts,
               coalesce((select jsonb_agg(jsonb_build_object('id', j.id, 'title', j.title) order by j.published_at desc) from market.job_posts j where j.org_id = o.id and j.status = 'live'), '[]') as live_jobs
          from market.organizations o where o.id = any(${orgIds}::uuid[])`
    : [];
  const unis = uniIds.length
    ? await db<Row[]>`
        select u.id::text, exists (select 1 from market.university_owners w where w.university_id = u.id and w.owner_id is not null) as claimed,
               coalesce((select jsonb_agg(a.user_id::text order by a.user_id) from market.university_admins a where a.university_id = u.id and a.role = 'owner'), '[]') as readers,
               coalesce((select jsonb_agg(jsonb_build_object('batch_year', r.batch_year, 'status', r.status, 'review_reason', r.review_reason, 'created_at', r.created_at) order by r.created_at desc)
                           from market.final_year_batch_requests r where r.university_id = u.id), '[]') as final_year_requests
          from unnest(${uniIds}::uuid[]) as u(id)`
    : [];
  const query = q.query.trim().toLowerCase();
  const matches =
    query.length >= 2
      ? await db<Row[]>`
          select id::text, name, domain from market.organizations
           where lower(name) like '%' || ${query} || '%' or domain like ${query} || '%' or id::text = ${query}
           order by name limit 40`
      : [];
  const pick = ({ id: _id, ...rest }: Row) => rest;
  return {
    orgs: Object.fromEntries(orgs.map((o) => [String(o["id"]), pick(o)])),
    universities: Object.fromEntries(unis.map((u) => [String(u["id"]), pick(u)])),
    seat: { org: org ?? null, university: uni ?? null },
    matches,
  };
}

/** Applications at "offer" for at least `days` (billing's unreported-hire follow-ups), oldest first. One trip. */
export async function staleOffers(db: Db, days: number): Promise<Row[]> {
  return [
    ...(await db<Row[]>`
      select a.id::text as application_id, j.org_id::text, j.title as job, a.stage_changed_at as since
        from market.job_applications a join market.job_posts j on j.id = a.job_id
       where a.stage = 'offer' and a.stage_changed_at <= now() - make_interval(days => ${days})
       order by a.stage_changed_at limit 500`),
  ];
}
