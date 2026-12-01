import { refused } from "../refusals";
import { config, portals, publish, type Db, type Row, type Tx } from "./db";

/**
 * Openings (PRD 5.32's one place for every way in): the categories (portal cards only while their portal is on),
 * every source's items with `matched` (the student's L2+ skills), never ordered by payment; seen marks and the nav
 * badge (badge.count_changed `openings` for people's shell); the weekly "this week" build. Ported from
 * 20261114000001_openings.sql. Market's own categories come from its tables; society events and induction rounds
 * from community's events (copies), their titles from community's batch read; venture roles, paths, swaps and the
 * week's posts and ventures from work's and content's batch reads (`Outside`).
 */

export interface Item {
  id: string | null;
  kind: string;
  title: string;
  host: string | null;
  detail: string | null;
  href: string;
  deadline: string | null;
  created_at: string | null;
  matched: boolean;
}

const BASE = ["venture_roles", "inductions", "events", "ideas", "paths", "swaps", "this_week"];

/** `openings_categories()`. */
export async function categories(db: Db): Promise<string[]> {
  const p = await portals(db);
  return [
    ...BASE,
    ...(p.recruiter ? ["jobs", "contact_requests", "applications"] : []),
    ...(p.recruiter || p.university ? ["competitions"] : []),
    ...(p.recruiter && p.university ? ["job_fairs"] : []),
  ];
}

export interface Limits {
  page: number;
  this_week_posts: number;
  this_week_min_informative: number;
}
export const limits = async (db: Db) => ({ page: 30, this_week_posts: 5, this_week_min_informative: 3, ...(await config<Partial<Limits>>(db, "openings.limits")) }) as Limits;

const iso = (v: unknown) => (v == null ? null : new Date(v as string).toISOString().replace("Z", "+00:00"));

/** Market's own categories (`opportunities(tab)`), as Openings items. */
export async function marketItems(db: Db, me: string, universityId: string | null, category: string): Promise<Item[]> {
  type R = { id: string; kind: string; title: string; host: string | null; detail: string | null; href: string; at: Date | null };
  let rows: R[] = [];
  if (category === "jobs")
    rows = await db<R[]>`
      select j.id::text, 'job' as kind, j.title, o.name as host,
             initcap(replace(j.type, '_', '-')) || ' · ' || coalesce(j.location, 'Remote') || ' · ' || j.currency || ' '
               || to_char(j.salary_min, 'FM999,999,999') || '–' || to_char(j.salary_max, 'FM999,999,999') || ' per ' || j.pay_period as detail,
             '/openings/jobs/' || j.id::text as href, j.deadline::timestamptz as at
        from market.job_posts j join market.organizations o on o.id = j.org_id and o.status = 'verified'
       where j.status = 'live' and j.deadline >= current_date and not exists (select 1 from market.company_blocks b where b.student_id = ${me} and b.org_id = j.org_id)
       order by j.published_at desc limit 300`;
  else if (category === "contact_requests")
    rows = await db<R[]>`
      select c.id::text, 'contact_request' as kind, c.role_title as title, o.name as host,
             case when c.status = 'pending' and c.expires_at > now() then 'Answer by ' || to_char(c.expires_at, 'DD Mon') when c.status = 'pending' then 'Expired' else initcap(c.status::text) end as detail,
             '/openings/contact-requests/' || c.id::text as href, c.created_at as at
        from market.contact_requests c join market.organizations o on o.id = c.org_id where c.student_id = ${me}
       order by (c.status = 'pending' and c.expires_at > now()) desc, c.created_at desc limit 300`;
  else if (category === "applications")
    rows = await db<R[]>`
      select a.id::text, 'application' as kind, j.title, o.name as host, initcap(a.stage::text) as detail, '/openings/applications/' || a.id::text as href, a.applied_at as at
        from market.job_applications a join market.job_posts j on j.id = a.job_id join market.organizations o on o.id = j.org_id
       where a.student_id = ${me} order by a.stage_changed_at desc limit 300`;
  else if (category === "competitions")
    rows = await db<R[]>`
      select c.id::text, case when c.host_type = 'university' then 'hackathon' else 'competition' end as kind, c.title,
             coalesce(o.name, '$university:' || c.university_id) as host, initcap(c.status::text) || ' · prize: ' || c.prize as detail,
             '/competitions/' || c.id::text as href, c.starts_at as at
        from market.competitions c left join market.organizations o on o.id = c.org_id
       where c.status in ('approved', 'live', 'frozen', 'judged') and (cardinality(c.eligible_universities) = 0 or ${universityId}::uuid = any(c.eligible_universities))
       order by c.starts_at desc limit 300`;
  else if (category === "job_fairs")
    rows = await db<R[]>`
      select f.id::text, 'job_fair' as kind, f.title, '$university:' || f.university_id as host,
             case when now() < f.starts_at then 'Starts ' || to_char(f.starts_at at time zone 'Asia/Karachi', 'DD Mon') when now() > f.ends_at then 'Ended' else 'Live now' end
               || ' · ' || (select count(*) from market.job_fair_booths b join market.organizations o on o.id = b.org_id and o.status = 'verified' where b.fair_id = f.id) || ' companies' as detail,
             '/fairs/' || f.id::text as href, f.starts_at as at
        from market.job_fairs f join market.members p on p.user_id = ${me} and p.university_id = f.university_id and p.role = 'student' and p.status in ('active', 'graduate')
       where f.status = 'published' and f.ends_at > now() - interval '14 days' order by f.starts_at limit 300`;
  return rows.map((r) => ({ id: r.id, kind: r.kind, title: r.title, host: r.host, detail: r.detail, href: r.href, deadline: iso(r.at), created_at: iso(r.at), matched: false }));
}

/** Society events and open induction rounds at the reader's university (community's events, copied). Titles are filled after. */
export async function communityIds(db: Db, universityId: string | null, kind: "event" | "induction", since: Date | null = null): Promise<{ id: string; society_id: string | null; at: Date | null; deadline: Date | null }[]> {
  if (!universityId) return [];
  return db<{ id: string; society_id: string | null; at: Date | null; deadline: Date | null }[]>`
    select id::text, society_id::text, coalesce(published_at, updated_at) as at, coalesce(deadline, starts_at) as deadline from market.community_openings
     where kind = ${kind} and university_id = ${universityId}
       and case ${kind} when 'event' then status = 'published' and starts_at > now() else status = 'open' and deadline > now() end
       and (${since}::timestamptz is null or coalesce(published_at, updated_at) >= ${since}::timestamptz)
     order by coalesce(published_at, updated_at) desc limit 300`.then((r) => [...r]);
}

/** Pages a category's items: matched first, then the chosen order. */
export function page(items: Item[], sort: string, matchedOnly: boolean, q: string | null, after: number, size: number): Row {
  const needle = q?.toLowerCase() ?? null;
  const kept = items.filter((i) => (!matchedOnly || i.matched) && (!needle || i.title.toLowerCase().includes(needle) || (i.host ?? "").toLowerCase().includes(needle)));
  const t = (s: string | null) => (s ? Date.parse(s) : null);
  kept.sort((a, b) => {
    if (a.matched !== b.matched) return a.matched ? -1 : 1;
    if (sort === "deadline") {
      const x = t(a.deadline);
      const y = t(b.deadline);
      if (x !== y) return x === null ? 1 : y === null ? -1 : x - y;
    }
    const x = t(a.created_at);
    const y = t(b.created_at);
    if (x !== y) return x === null ? 1 : y === null ? -1 : y - x;
    return a.title < b.title ? -1 : a.title > b.title ? 1 : 0;
  });
  const start = Math.max(after, 0);
  return { total: kept.length, items: kept.slice(start, start + size), next: kept.length > start + size ? start + size : null };
}

/** `openings(category, sort, matched_only, q, after)`'s checks. */
export async function checkList(db: Db, category: string, sort: string, q: string | null): Promise<void> {
  if (!(await categories(db)).includes(category)) throw refused("unknown_category");
  if (!["newest", "deadline"].includes(sort)) throw refused("sort_by_newest_or_deadline");
  if (q && Array.from(q).length > 80) throw refused("search_is_up_to_80_characters");
}

/** The overview's cards: count, the newest update, the best item, and whether it is new since the student looked. */
export async function overview(db: Db, me: string, byCategory: Map<string, Item[]>, universityId: string | null): Promise<Row> {
  const seen = new Map((await db<{ category: string; seen_at: Date }[]>`select category, seen_at from market.openings_seen where user_id = ${me}`).map((s) => [s.category, s.seen_at]));
  const cards = [...byCategory].map(([category, items]) => {
    const updated = items.reduce<string | null>((m, i) => (i.created_at && (!m || Date.parse(i.created_at) > Date.parse(m)) ? i.created_at : m), null);
    const best = [...items].sort((a, b) => (a.matched !== b.matched ? (a.matched ? -1 : 1) : (Date.parse(b.created_at ?? "0") || 0) - (Date.parse(a.created_at ?? "0") || 0)))[0];
    const s = seen.get(category);
    return {
      category,
      count: items.length,
      updated_at: updated,
      latest: best ? { title: best.title, host: best.host, deadline: best.deadline, href: best.href, detail: best.detail } : null,
      new: updated !== null && (!s || Date.parse(updated) > s.getTime()),
    };
  });
  const [w] = universityId ? await db<{ built_at: Date }[]>`select built_at from market.openings_weekly where university_id = ${universityId}` : [];
  return { university: universityId ? `$university:${universityId}` : null, cards, week_built_at: w?.built_at ?? null };
}

/** badge.count_changed for people's shell: categories with something new (at most 99). */
export const badge = (userId: string, count: number) => ({ type: "badge.count_changed", subjects: [userId], payload: { user_id: userId, key: "openings", count: Math.min(count, 99) } });

export async function markSeen(tx: Tx, me: string, category: string, newCount: number | null): Promise<void> {
  if (category !== "overview" && !(await categories(tx)).includes(category)) throw refused("unknown_category");
  await tx`insert into market.openings_seen (user_id, category, seen_at) values (${me}, ${category}, now()) on conflict (user_id, category) do update set seen_at = excluded.seen_at`;
  if (newCount !== null) await publish(tx, [badge(me, newCount)]);
}

/** `openings_this_week()`: the week's lists (ids here; titles filled by their owners). */
export async function thisWeek(db: Db, universityId: string | null): Promise<{ built_at: Date | null; week_start: string | null; posts: { id: string; informative: number }[]; events: string[]; inductions: string[]; ventures: string[] }> {
  const [w] = universityId
    ? await db<{ built_at: Date; week_start: string; posts: { id: string; informative: number }[]; events: string[]; inductions: string[]; ventures: string[] }[]>`
        select built_at, week_start::text, posts, events::text[], inductions::text[], ventures::text[] from market.openings_weekly where university_id = ${universityId}`
    : [];
  return w ?? { built_at: null, week_start: null, posts: [], events: [], inductions: [], ventures: [] };
}

/** `build_openings_weekly(today)` for one university: `posts` and `ventures` come from content and work. */
export async function writeWeek(tx: Tx, universityId: string, weekStart: string, posts: { id: string; informative: number }[], ventures: string[]): Promise<void> {
  const events = (await tx<{ id: string }[]>`
    select id::text from market.community_openings where kind = 'event' and university_id = ${universityId} and status = 'published' and starts_at > now() and starts_at < now() + interval '7 days'
     order by starts_at limit 10`).map((r) => r.id);
  const inductions = (await tx<{ id: string }[]>`
    select id::text from market.community_openings where kind = 'induction' and university_id = ${universityId} and status = 'open' and deadline > now()
       and coalesce(published_at, updated_at) >= ${weekStart}::date order by deadline limit 10`).map((r) => r.id);
  await tx`
    insert into market.openings_weekly as w (university_id, week_start, built_at, posts, events, inductions, ventures)
    values (${universityId}, ${weekStart}, now(), ${JSON.stringify(posts)}::text::jsonb, ${events}::uuid[], ${inductions}::uuid[], ${ventures}::uuid[])
    on conflict (university_id) do update set week_start = excluded.week_start, built_at = excluded.built_at, posts = excluded.posts,
      events = excluded.events, inductions = excluded.inductions, ventures = excluded.ventures`;
}

export async function weekUniversities(db: Db): Promise<string[]> {
  return (await db<{ id: string }[]>`select distinct university_id::text as id from market.members where role = 'student' and university_id is not null order by 1`).map((r) => r.id);
}
