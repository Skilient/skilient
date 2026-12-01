import { refused } from "../refusals";
import { entitled, limit, type Db, type Row, type Tx } from "./db";
import { suppressGroups } from "./fairs";
import type { Seat } from "./uni";

/**
 * University student records (logged, rate-limited, behind uni.student_records), who viewed a student's record, the
 * nightly uni_stats with small-group suppression, the dashboard and the portal home. Ported from
 * 20261021000000_uni_records.sql. Other services' facts arrive as one batch read each (StatsFacts, built by the
 * job from people's cards, work's skills, ranking's tiers and notify's last activity).
 */

export const hideSmall = (n: number) => (n >= 5 ? n : null);

/** The students of a seat's university a record may name (coordinators: their department). */
export async function recordStudent(db: Db, seat: Seat, studentId: string): Promise<{ user_id: string; graduation_year: number | null; status: string }> {
  if (!(await entitled(db, seat.university_id, "uni.student_records"))) throw refused("individual_student_records_are_part_of");
  const [s] = await db<{ user_id: string; graduation_year: number | null; status: string; department_id: string | null }[]>`
    select user_id::text, graduation_year, status, department_id::text from market.members
     where user_id = ${studentId} and university_id = ${seat.university_id} and role = 'student' and status in ('active', 'graduate')`;
  if (!s || (seat.role === "coordinator" && s.department_id !== seat.department_id)) throw refused("student_not_found");
  return s;
}

/**
 * `university_student_record(student)`: the view is logged (viewer's name as people knows it then) and rate-limited.
 * `facts` are the other services' parts: work's CV facts (skills, projects, endorsements, credentials), ranking's
 * tier and percentile, credentials' current code.
 */
export async function studentRecord(
  tx: Tx,
  p: { seat: Seat; studentId: string; viewerName: string; facts: { work: Row; tier: { tier: string | null; ranked: boolean; percentile: number | null } | null; cv: Row | null } },
): Promise<Row> {
  const s = await recordStudent(tx, p.seat, p.studentId);
  await limit(tx, `uni_record:${p.seat.user_id}`, 100, 3600);
  await tx`
    insert into market.student_record_access_log (university_id, viewer_id, viewer_name, viewer_role, student_id)
    values (${p.seat.university_id}, ${p.seat.user_id}, ${p.viewerName}, ${p.seat.role}, ${s.user_id})`;
  const [r] = await tx<{ v: Row }[]>`
    select jsonb_build_object(
      'events', coalesce((select jsonb_agg(jsonb_build_object('title', e.title, 'starts_at', e.starts_at, 'checked_in', r.checked_in_at is not null) order by e.starts_at desc)
                            from market.uni_event_registrations r join market.uni_events e on e.id = r.event_id
                           where r.user_id = ${s.user_id} and r.cancelled_at is null and e.university_id = ${p.seat.university_id}), '[]'::jsonb),
      'fair_outcomes', coalesce((select jsonb_agg(jsonb_build_object('fair', f.title, 'company', o.name,
                                   'talked', exists (select 1 from market.job_fair_queue q where q.booth_id = b.id and q.student_id = ${s.user_id} and q.status in ('talking', 'done')),
                                   'interview', exists (select 1 from market.job_fair_slots sl where sl.booth_id = b.id and sl.student_id = ${s.user_id} and sl.held_at is not null),
                                   'hired', exists (select 1 from market.hires h where h.student_id = ${s.user_id} and h.org_id = b.org_id and h.hired_at between f.starts_at and f.ends_at + interval '90 days')))
                                   from market.job_fair_booths b join market.job_fairs f on f.id = b.fair_id join market.organizations o on o.id = b.org_id
                                  where f.university_id = ${p.seat.university_id}
                                    and (exists (select 1 from market.job_fair_queue q where q.booth_id = b.id and q.student_id = ${s.user_id} and q.status <> 'left')
                                         or exists (select 1 from market.job_fair_slots sl where sl.booth_id = b.id and sl.student_id = ${s.user_id}))), '[]'::jsonb),
      'awards', coalesce((select jsonb_agg(jsonb_build_object('name', b.name, 'awarded_at', w.awarded_at))
                            from market.badge_awards w join market.university_badges b on b.id = w.badge_id
                           where w.student_id = ${s.user_id} and w.revoked_at is null and b.university_id = ${p.seat.university_id}), '[]'::jsonb)) as v`;
  const w = p.facts.work;
  const t = p.facts.tier;
  return {
    profile: {
      id: s.user_id,
      name: `$name:${s.user_id}`,
      username: `$username:${s.user_id}`,
      avatar_path: `$avatar:${s.user_id}`,
      department: `$department:${s.user_id}`,
      programme: null,
      batch: s.graduation_year,
      status: s.status,
      graduated_at: null,
      joined_at: null,
    },
    skills: w["skills"] ?? [],
    ventures: w["projects"] ?? [],
    endorsements: w["endorsements"] ?? [],
    credentials: w["credentials"] ?? [],
    ranking: t ? { tier: t.tier, ranked: t.ranked, top_percent: t.percentile !== null ? Math.ceil(Number(((1 - t.percentile) * 100).toFixed(9))) : null } : null,
    ranking_history: [],
    cv: p.facts.cv,
    ...r!.v,
  };
}

/** `my_record_viewers()` (privacy.record_viewers): the last 12 months, at most 200. */
export async function myRecordViewers(db: Db, me: string): Promise<Row> {
  if (!(await entitled(db, me, "privacy.record_viewers"))) return { locked: true };
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('name', l.viewer_name, 'role', l.viewer_role, 'at', l.at) order by l.at desc), '[]'::jsonb) as v
      from (select * from market.student_record_access_log where student_id = ${me} and at > now() - interval '12 months' order by at desc limit 200) l`;
  return { locked: false, items: r!.v };
}

/** `uni_students(q, department, batch, offset)`: `matching` are the ids people's FilterByName kept for `q` (null: no query). */
export async function students(db: Db, seat: Seat, p: { department: string | null; batch: number | null; offset: number; matching: string[] | null }): Promise<Row[]> {
  if (!(await entitled(db, seat.university_id, "uni.student_records"))) throw refused("individual_student_records_are_part_of");
  const rows = await db<{ id: string; graduation_year: number | null; status: string }[]>`
    select user_id::text as id, graduation_year, status from market.members
     where university_id = ${seat.university_id} and role = 'student' and status in ('active', 'graduate')
       and (${seat.role} <> 'coordinator' or department_id = ${seat.department_id}::uuid)
       and (${p.department}::uuid is null or department_id = ${p.department}::uuid)
       and (${p.batch}::int is null or graduation_year = ${p.batch}::int)
       and (${p.matching === null} or user_id = any(${p.matching ?? []}::uuid[]))`;
  return rows.map((x) => ({ id: x.id, name: `$name:${x.id}`, username: `$username:${x.id}`, department: `$department:${x.id}`, batch: x.graduation_year, status: x.status, tier: `$tier:${x.id}` }));
}

/** The active students of a university (people's copy), for the stats job and the student list. */
export async function activeStudents(db: Db, universityId: string): Promise<{ id: string; graduation_year: number | null }[]> {
  return db<{ id: string; graduation_year: number | null }[]>`
    select user_id::text as id, graduation_year from market.members where university_id = ${universityId} and role = 'student' and status = 'active'`.then((r) => [...r]);
}
export async function statsUniversities(db: Db): Promise<string[]> {
  const r = await db<{ id: string }[]>`select distinct university_id::text as id from market.members where role = 'student' and university_id is not null order by 1`;
  return r.map((x) => x.id);
}

/** What the stats need from other services for a university's active students (one batch read each). */
export interface StatsFacts {
  departments: Map<string, string | null>;
  lastActive: Map<string, Date>;
  skills: Map<string, { skill: string; level: number }[]>;
  tiers: Map<string, { tier: string; ranked: boolean; percentile: number | null }>;
}

const groups = (m: Map<string, number>) => suppressGroups([...m].map(([label, count]) => ({ label, count })));
const tally = <T>(xs: T[], key: (x: T) => string) => xs.reduce((m, x) => m.set(key(x), (m.get(key(x)) ?? 0) + 1), new Map<string, number>());

/** `uni_stats_compute(university)`: the areas the portal's dashboard reads. Venture activity and faculty wait (see the status doc). */
export async function computeStats(tx: Tx, universityId: string, studentsList: { id: string; graduation_year: number | null }[], f: StatsFacts): Promise<void> {
  const ids = studentsList.map((s) => s.id);
  const total = ids.length;
  const monthAgo = Date.now() - 30 * 86_400_000;
  const active = ids.filter((i) => (f.lastActive.get(i)?.getTime() ?? 0) > monthAgo).length;
  const skillNames = new Map((await tx<{ id: string; name: string }[]>`select id, name from market.skills`).map((s) => [s.id, s.name]));
  const levels = ids.flatMap((i) => f.skills.get(i) ?? []);
  const maxLevel = ids.map((i) => Math.max(0, ...(f.skills.get(i) ?? []).map((x) => x.level))).filter((l) => l >= 1);
  const l2 = new Map<string, number>();
  for (const i of ids) for (const s of f.skills.get(i) ?? []) if (s.level >= 2) { const n = skillNames.get(s.skill) ?? s.skill; l2.set(n, (l2.get(n) ?? 0) + 1); }
  const [demand] = await tx<{ v: { skill: string; n: number }[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('skill', d.skill, 'n', d.n) order by d.n desc), '[]'::jsonb) as v
      from (select e ->> 'skill' as skill, count(*)::int as n from market.search_audit sa, jsonb_array_elements(coalesce(sa.filters -> 'skills', '[]'::jsonb)) e
             where sa.at > now() - interval '90 days' group by 1 order by 2 desc limit 15) d join market.skills k on k.id = d.skill`;
  const ranked = ids.map((i) => ({ i, t: f.tiers.get(i) })).filter((x) => x.t);
  const byDeptTop = new Map<string, number[]>();
  for (const x of ranked)
    if (x.t!.ranked && x.t!.percentile !== null) {
      const d = f.departments.get(x.i) || "Not set";
      byDeptTop.set(d, [...(byDeptTop.get(d) ?? []), x.t!.percentile]);
    }
  const median = (xs: number[]) => {
    const s = [...xs].sort((a, b) => a - b);
    const m = (s.length - 1) / 2;
    return s[Math.floor(m)]! + (s[Math.ceil(m)]! - s[Math.floor(m)]!) * (m - Math.floor(m));
  };
  const [outcomes] = await tx<{ v: Row }[]>`
    select jsonb_build_object(
      'contacts', (select count(*) from market.contact_requests c where c.student_id = any(${ids}::uuid[])),
      'contacts_accepted', (select count(*) from market.contact_requests c where c.student_id = any(${ids}::uuid[]) and c.status = 'accepted'),
      'applications', (select count(*) from market.job_applications j where j.student_id = any(${ids}::uuid[])),
      'hires', (select count(*) from market.hires h join market.members p on p.user_id = h.student_id where p.university_id = ${universityId}),
      'hires_90d', (select count(*) from market.hires h join market.members p on p.user_id = h.student_id where p.university_id = ${universityId} and h.hired_at > now() - interval '90 days')) as v`;
  const o = outcomes!.v as Record<string, number>;
  const areas: Record<string, Row> = {
    home: { students: hideSmall(total), active_30d: hideSmall(active) },
    adoption: {
      students: hideSmall(total),
      active_30d: hideSmall(active),
      active_share: total >= 5 && active >= 5 ? Math.round((100 * active) / total) : null,
      by_department: groups(tally(ids, (i) => f.departments.get(i) || "Not set")),
      by_batch: groups(tally(studentsList, (s) => (s.graduation_year === null ? "Not set" : String(s.graduation_year)))),
    },
    activity: { ventures: null, contributions_30d: null, cross_university: null, weekly: [] },
    skills: {
      by_level: groups(tally(maxLevel, (l) => `L${l}`)),
      top: [...l2].filter(([, n]) => n >= 5).sort((a, b) => b[1] - a[1] || (a[0] < b[0] ? -1 : 1)).slice(0, 10).map(([label, count]) => ({ label, count })),
      growth_30d: null,
    },
    skills_gap: {
      items: demand!.v.map((d) => ({ label: skillNames.get(d.skill) ?? d.skill, demand: d.n, supply: hideSmall(levels.filter((s) => s.skill === d.skill && s.level >= 2).length) })),
    },
    tiers: {
      by_tier: groups(tally(ranked.filter((x) => x.t!.tier), (x) => x.t!.tier)),
      by_department: suppressGroups([...byDeptTop].map(([label, ps]) => ({ label, count: ps.length }))).map((g) => ({ ...g, median_top_percent: Math.ceil((1 - median(byDeptTop.get(g.label)!)) * 100) })),
    },
    outcomes: Object.fromEntries(Object.entries(o).map(([k, n]) => [k, hideSmall(Number(n))])),
    faculty: { teachers: [] },
  };
  for (const [area, data] of Object.entries(areas))
    await tx`
      insert into market.uni_stats (university_id, area, data) values (${universityId}, ${area}, ${JSON.stringify(data)}::text::jsonb)
      on conflict (university_id, area) do update set data = excluded.data, computed_at = now()`;
}

/** `uni_benchmark_compute()` over every university's (active, L2+) shares, written as each university's benchmark. */
export async function writeBenchmark(tx: Tx, perUniversity: { universityId: string; students: number; active: number; l2: number }[]): Promise<void> {
  const u = perUniversity.filter((x) => x.students >= 5);
  const avg = (xs: number[]) => (xs.length ? Math.round(xs.reduce((a, b) => a + b, 0) / xs.length) : null);
  const bench = { universities: u.length, active_share: avg(u.map((x) => (100 * x.active) / x.students)), l2_share: avg(u.map((x) => (100 * x.l2) / x.students)) };
  for (const x of perUniversity)
    await tx`
      insert into market.uni_stats (university_id, area, data) values (${x.universityId}, 'benchmark', ${JSON.stringify(bench)}::text::jsonb)
      on conflict (university_id, area) do update set data = excluded.data, computed_at = now()`;
  await tx`delete from market.student_record_access_log where at < now() - interval '2 years'`;
}

const AREA_KEY: Record<string, string> = { skills_gap: "uni.skills_gap", outcomes: "uni.outcomes", faculty: "uni.faculty_panel", benchmark: "uni.benchmark" };

/** `uni_dashboard(area)`: the stored area, trimmed to totals without the full dashboard. */
export async function dashboard(db: Db, seat: Seat, area: string): Promise<Row> {
  if (!["adoption", "activity", "skills", "skills_gap", "tiers", "outcomes", "faculty", "benchmark"].includes(area)) throw refused("unknown_area");
  if (!(await entitled(db, seat.university_id, AREA_KEY[area] ?? "uni.dashboard"))) return { locked: true, plan: null };
  if ((seat.role === "career" && !["outcomes", "adoption"].includes(area)) || seat.role === "comms") throw refused("your_role_doesn_t_include_this_dashboard");
  const full = await entitled(db, seat.university_id, "uni.dashboard_full");
  const [s] = await db<{ data: Row; computed_at: Date }[]>`select data, computed_at from market.uni_stats where university_id = ${seat.university_id} and area = ${area}`;
  const v: Row = s ? { ...s.data, computed_at: s.computed_at } : {};
  if (!full) {
    for (const k of ["weekly", "by_batch", "by_department", "growth_30d"]) delete v[k];
    if (area === "skills") delete v["top"];
  }
  return { ...v, locked: false, full, exports: await entitled(db, seat.university_id, "uni.exports"), plan: null };
}

/** `uni_home()`: the numbers and the to-dos (teacher requests wait with the faculty portal). `hasDepartments` from people. */
export async function home(db: Db, seat: Seat, hasDepartments: boolean): Promise<Row> {
  const admin = seat.role === "owner" || seat.role === "admin";
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'numbers', coalesce((select s.data from market.uni_stats s where s.university_id = ${seat.university_id} and s.area = 'home'), '{}'::jsonb),
      'todos', jsonb_build_object(
        'teacher_requests', case when ${seat.role} in ('owner', 'admin', 'coordinator') then 0 end,
        'open_cases', case when ${admin} then (select count(*) from market.university_hides h where h.university_id = ${seat.university_id} and h.status = 'hidden') end,
        'pending_invites', case when ${admin} then (select count(*) from market.university_admin_invites i where i.university_id = ${seat.university_id} and i.used_at is null and i.revoked_at is null and i.expires_at > now()) end,
        'upcoming_events', (select count(*) from market.uni_events e where e.university_id = ${seat.university_id} and e.cancelled_at is null and e.starts_at > now()),
        'live_fairs', (select count(*) from market.job_fairs f where f.university_id = ${seat.university_id} and f.status = 'published' and now() between f.starts_at and f.ends_at),
        'no_departments', ${!hasDepartments}::boolean)) as v`;
  return r!.v;
}

/** uni-daily: claim letters 90 days after their decision go (media deletes them). */
export async function expireLetters(tx: Tx): Promise<{ path: string; owner: string }[]> {
  return tx<{ path: string; owner: string }[]>`
    update market.university_claims set letter_deleted_at = now()
     where status <> 'pending' and letter_deleted_at is null and reviewed_at < now() - interval '90 days'
    returning letter_path as path, requester_id::text as owner`.then((r) => [...r]);
}
