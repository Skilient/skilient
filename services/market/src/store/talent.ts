import type { NewEvent } from "@skilient/platform";
import { refused, refusedWith } from "../refusals";
import { entitled, limit, orgLog, publish, recruitLimits, type Db, type Row, type Tx } from "./db";
import { emitOrgEvent } from "./api";
import { notice } from "./notices";
import { sqlAccess, throttleCheck } from "./orgs";

/**
 * Talent: the index (no name or photo column), anonymised Explore and the full search behind the entitlement, the
 * allow-listed filters, search audit, the candidate page, contact requests (the DM through messaging), shortlists,
 * notes, saved searches, students' preferences, blocks and who viewed them. Ported from
 * 20261014000000_recruiter_talent.sql at the latest definitions.
 */

// ---------------------------------------------------------------------------
// Filters (talent_filters): allow-listed keys and shapes, as the stack checked them
// ---------------------------------------------------------------------------
export interface Filters {
  skills?: { skill: string; min_level?: number | string }[];
  code_check?: boolean;
  universities?: string[];
  departments?: string[];
  batch_from?: number | string;
  batch_to?: number | string;
  min_tier?: string;
  active_days?: number | string;
  availability?: string[];
  city?: string;
  remote?: boolean;
}
const KEYS = ["skills", "code_check", "universities", "departments", "batch_from", "batch_to", "min_tier", "active_days", "availability", "city", "remote"];
export const TIERS = ["raw", "spark", "flare", "shine", "radiant", "luminary"] as const;
const text = (v: unknown) => (v === null || v === undefined ? "" : typeof v === "string" ? v : JSON.stringify(v));

export function checkFilters(f: unknown): Filters {
  const x = (f ?? {}) as Record<string, unknown>;
  if (typeof x !== "object" || Array.isArray(x)) throw refused("filters_must_be_an_object");
  for (const k of Object.keys(x)) if (!KEYS.includes(k)) throw refusedWith("you_can_t_filter_by", k);
  if ("skills" in x) {
    const s = x["skills"];
    if (!Array.isArray(s) || s.length > 10) throw refused("pick_up_to_10_skills");
    for (const e of s as unknown[]) {
      const o = e as Record<string, unknown> | null;
      if (!o || typeof o !== "object" || Array.isArray(o) || !/^[a-z0-9][a-z0-9-]{0,39}$/.test(typeof o["skill"] === "string" ? o["skill"] : "") || !/^[1-4]$/.test(o["min_level"] === undefined || o["min_level"] === null ? "1" : text(o["min_level"])))
        throw refused("each_skill_needs_a_name_and_a_level_from");
    }
  }
  if ("min_tier" in x && !(TIERS as readonly string[]).includes(typeof x["min_tier"] === "string" ? x["min_tier"] : "")) throw refused("unknown_tier");
  if ("active_days" in x && !["30", "90", "180"].includes(text(x["active_days"]))) throw refused("activity_is_30_90_or_180_days");
  if ("availability" in x && (!Array.isArray(x["availability"]) || (x["availability"] as unknown[]).some((a) => !["internship", "full_time", "part_time"].includes(text(a)))))
    throw refused("availability_is_internship_full_time_or_2");
  if ("universities" in x && (!Array.isArray(x["universities"]) || (x["universities"] as unknown[]).length > 50 || (x["universities"] as unknown[]).some((u) => !/^[0-9a-f-]{36}$/.test(text(u)))))
    throw refused("pick_universities_from_the_list");
  if ("departments" in x && (!Array.isArray(x["departments"]) || (x["departments"] as unknown[]).length > 30)) throw refused("pick_departments_from_the_list");
  if (("batch_from" in x && !/^[0-9]{4}$/.test(text(x["batch_from"]))) || ("batch_to" in x && !/^[0-9]{4}$/.test(text(x["batch_to"])))) throw refused("batch_is_a_graduation_year");
  const city = "city" in x ? Array.from(text(x["city"])).length : 2;
  if (("city" in x && (city < 2 || city > 60)) || ("code_check" in x && typeof x["code_check"] !== "boolean") || ("remote" in x && typeof x["remote"] !== "boolean"))
    throw refused("check_the_city_and_the_yes_no_filters");
  return x as Filters;
}

/**
 * `talent_matches(org, filters, limit, offset, since)`: the index rows the filters match (never a blocked student),
 * best match first, with the total and why each matched. Skill names from market's copy of work's catalogue.
 */
export async function matches(db: Db, orgId: string, filters: unknown, n: number, offset: number, since: Date | null = null): Promise<Row[]> {
  const f = checkFilters(filters);
  const req = (f.skills ?? []).map((e) => ({ skill: e.skill, min_level: Number(e.min_level ?? 1) }));
  const ids = req.map((r) => r.skill);
  const code = f.code_check === true;
  const unis = f.universities ? f.universities.map(String) : null;
  const depts = f.departments ? f.departments.map((d) => String(d).toLowerCase()) : null;
  const from = f.batch_from !== undefined ? Number(f.batch_from) : null;
  const to = f.batch_to !== undefined ? Number(f.batch_to) : null;
  const tier = f.min_tier ?? null;
  const days = f.active_days !== undefined ? Number(f.active_days) : null;
  const avail = f.availability ? f.availability.map(String) : null;
  const city = typeof f.city === "string" && f.city.trim() ? f.city.trim().toLowerCase() : null;
  const remote = f.remote === true;
  return db<Row[]>`
    with req as (select x.skill as skill_id, x.min_level from jsonb_to_recordset(${JSON.stringify(req)}::text::jsonb) as x(skill text, min_level int)),
    base as (
      select t.*, (select sum(coalesce((t.skills ->> r.skill_id)::integer, 0)) from req r)::integer as match_score
        from market.talent_index t
       where not exists (select 1 from market.company_blocks b where b.student_id = t.student_id and b.org_id = ${orgId})
         and t.skills ?& ${ids}::text[]
         and not exists (select 1 from req r where coalesce((t.skills ->> r.skill_id)::integer, 0) < r.min_level)
         and (not ${code} or (case when cardinality(${ids}::text[]) > 0 then t.checked_skills @> ${ids}::text[] else cardinality(t.checked_skills) > 0 end))
         and (${unis}::uuid[] is null or t.university_id = any(${unis}::uuid[]))
         and (${depts}::text[] is null or lower(t.department) = any(${depts}::text[]))
         and (${from}::int is null or t.graduation_year >= ${from}::int)
         and (${to}::int is null or t.graduation_year <= ${to}::int)
         and (${tier}::market.ranking_tier is null or t.tier >= ${tier}::market.ranking_tier)
         and (${days}::int is null or t.last_active_at >= now() - make_interval(days => ${days}::int))
         and (${avail}::text[] is null or t.availability && ${avail}::text[])
         and (${city}::text is null or lower(t.city) = ${city}::text)
         and (not ${remote} or t.remote_ok)
         and (${since}::timestamptz is null or t.first_indexed_at > ${since}::timestamptz))
    select b.student_id::text, count(*) over ()::int as total, b.match_score as score, b.university_id::text, b.department, b.graduation_year,
           b.tier::text as tier, b.skills, b.checked_skills, b.ai_skills, b.last_active_at,
           array_to_string(array_remove(array[
             (select string_agg('L' || (b.skills ->> r.skill_id) || ' ' || s.name, ', ' order by s.name) from req r join market.skills s on s.id = r.skill_id),
             case when exists (select 1 from req r where r.skill_id = any(b.checked_skills)) then 'code check passed' end,
             case when b.last_active_at >= now() - interval '7 days' then 'active this week' when b.last_active_at >= now() - interval '30 days' then 'active this month' end,
             case when b.tier is not null then initcap(b.tier::text) || ' tier' end], null), ' · ') as why
      from base b
     order by b.match_score desc nulls last, b.last_active_at desc nulls last, b.tier desc nulls last, b.student_id
     limit ${Math.min(Math.max(n, 0), 100)} offset ${Math.min(Math.max(offset, 0), 200)}`;
}

/** `activity_band(at)`. */
export const activityBand = (db: Db, col = db`m.last_active_at`) => db`(case when ${col} is null then 'Not recently active'
  when ${col} >= now() - interval '30 days' then 'Active in the last 30 days' when ${col} >= now() - interval '90 days' then 'Active in the last 90 days'
  when ${col} >= now() - interval '180 days' then 'Active in the last 180 days' else 'Not recently active' end)`;

async function results(db: Db, orgId: string, rows: Row[], full: boolean): Promise<Row[]> {
  if (rows.length === 0) return [];
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(
             ${full ? db`jsonb_build_object('id', m.student_id, 'name', '$name:' || m.student_id, 'username', '$username:' || m.student_id, 'avatar_path', '$avatar:' || m.student_id) ||` : db``}
             jsonb_build_object(
               'tier', m.tier,
               'skills', (select coalesce(jsonb_agg(jsonb_build_object('name', s.name, 'level', (m.skills ->> s.id)::integer, 'code_check', s.id = any(m.checked_skills),
                                                                       'ai_assisted', s.id = any(m.ai_skills)) order by (m.skills ->> s.id)::integer desc, s.name), '[]'::jsonb)
                            from (select s2.* from market.skills s2 where m.skills ? s2.id order by (m.skills ->> s2.id)::integer desc, s2.name limit 6) s),
               'university', '$university:' || m.university_id, 'department', m.department, 'batch', m.graduation_year,
               'activity', ${activityBand(db)}, 'why', m.why)
             ${full ? db`|| jsonb_build_object('contacted', exists (select 1 from market.contact_requests c where c.org_id = ${orgId} and c.student_id = m.student_id and c.created_at > now() - interval '90 days'))` : db``}
             order by m.rn), '[]'::jsonb) as v
      from jsonb_to_recordset(${JSON.stringify(rows.map((x, i) => ({ ...x, rn: i })))}::text::jsonb)
           as m(rn int, student_id uuid, university_id uuid, department text, graduation_year int, tier text, skills jsonb, checked_skills text[], ai_skills text[], last_active_at timestamptz, why text)`;
  return r!.v;
}

/** `talent_explore(filters, offset)`: anonymised results for any verified organisation, audited. */
export async function explore(tx: Tx, p: { me: string; orgId: string; filters: unknown; offset: number }): Promise<Row> {
  await limit(tx, `talent:${p.me}`, 60, 60);
  const rows = await matches(tx, p.orgId, p.filters, 20, p.offset);
  const total = rows.length ? Number(rows[0]!["total"]) : 0;
  await tx`insert into market.search_audit (org_id, user_id, mode, filters, result_count) values (${p.orgId}, ${p.me}, 'explore', ${JSON.stringify(p.filters ?? {})}::text::jsonb, ${total})`;
  return { total, results: await results(tx, p.orgId, rows, false), full_access: await entitled(tx, p.orgId, "talent.full_profile") };
}

/** `search_talent(filters, offset)`: names and links, behind talent.full_profile, audited. */
export async function search(tx: Tx, p: { me: string; orgId: string; filters: unknown; offset: number }): Promise<Row> {
  if (!(await entitled(tx, p.orgId, "talent.full_profile"))) throw refused("full_talent_search_isn_t_part_of_your");
  await limit(tx, `talent:${p.me}`, 60, 60);
  const rows = await matches(tx, p.orgId, p.filters, 20, p.offset);
  const total = rows.length ? Number(rows[0]!["total"]) : 0;
  await tx`insert into market.search_audit (org_id, user_id, mode, filters, result_count) values (${p.orgId}, ${p.me}, 'full', ${JSON.stringify(p.filters ?? {})}::text::jsonb, ${total})`;
  return { total, results: await results(tx, p.orgId, rows, true), full_access: true };
}

/** `talent_facets()`: universities and departments in the index, the live skill catalogue. */
export async function facets(db: Db): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'universities', coalesce((select jsonb_agg(jsonb_build_object('id', x.id, 'name', '$university:' || x.id)) from (select distinct university_id as id from market.talent_index) x), '[]'::jsonb),
      'departments', coalesce((select jsonb_agg(d order by d) from (select distinct department as d from market.talent_index where department is not null) x), '[]'::jsonb),
      'skills', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name) order by s.name) from market.skills s where not s.retired), '[]'::jsonb)) as v`;
  const v = r!.v;
  return v;
}

// ---------------------------------------------------------------------------
// Access and the candidate page
// ---------------------------------------------------------------------------

/** `candidate_access(org, student)`: search | contact | application, or null. */
export async function access(db: Db, orgId: string, studentId: string): Promise<string | null> {
  const full = await entitled(db, orgId, "talent.full_profile");
  const [r] = await db<{ a: string | null }[]>`select ${sqlAccess(db, orgId, full, db`${studentId}::uuid`)} as a`;
  return r!.a;
}

/** The CV facts credentials gives a recruiter (its CandidateCv read): the snapshot and the shared verify code. */
export interface CandidateCv {
  cv: Row | null;
  verifyCode: string | null;
}

/**
 * `recruit_candidate(student)`: the page an organisation sees, the view recorded once a day per viewer. `cv` comes
 * from credentials (one call, before the write), the person's text from people's cards (placeholders).
 */
export async function candidate(tx: Tx, p: { me: string; orgId: string; studentId: string; cv: CandidateCv }): Promise<Row> {
  const a = await access(tx, p.orgId, p.studentId);
  if (!a) throw refused("candidate_not_found");
  await tx`insert into market.profile_views (org_id, student_id, viewer_id) values (${p.orgId}, ${p.studentId}, ${p.me}) on conflict (viewer_id, student_id, day) do nothing`;
  const l = await recruitLimits(tx);
  const [r] = await tx<{ v: Row }[]>`
    select jsonb_build_object(
      'access', ${a}::text,
      'person', (select jsonb_build_object('id', m.user_id, 'name', '$name:' || m.user_id, 'username', '$username:' || m.user_id, 'avatar_path', '$avatar:' || m.user_id,
                                           'university', '$university:' || m.university_id, 'department', '$department:' || m.user_id, 'batch', m.graduation_year,
                                           'looking_for', to_jsonb(m.looking_for), 'availability', to_jsonb(coalesce(pr.availability, '{}')),
                                           'city', pr.city, 'remote_ok', coalesce(pr.remote_ok, false), 'status', m.status)
                   from market.members m left join market.recruiter_prefs pr on pr.user_id = m.user_id
                  where m.user_id = ${p.studentId} and m.university_id is not null),
      'tier', '$tier:' || ${p.studentId}::text,
      'last_contact', (select jsonb_build_object('status', c.status, 'role_title', c.role_title, 'at', c.created_at,
                                                 'by_name', case when c.recruiter_id is not null then '$name:' || c.recruiter_id end,
                                                 'retry_after', case when c.status = 'declined' then c.decided_at + make_interval(days => ${l.decline_cooloff_days}) end,
                                                 'thread_id', case when c.status = 'accepted' and c.closed_at is null then c.thread_id end)
                         from market.contact_requests c where c.org_id = ${p.orgId} and c.student_id = ${p.studentId} order by c.created_at desc limit 1),
      'shortlists', coalesce((select jsonb_agg(jsonb_build_object('id', l.id, 'name', l.name))
                                from market.shortlist_items i join market.recruiter_shortlists l on l.id = i.shortlist_id
                               where l.org_id = ${p.orgId} and i.student_id = ${p.studentId}), '[]'::jsonb)) as v`;
  return { ...r!.v, cv: p.cv.cv, verify_code: p.cv.verifyCode };
}

/** `recruit_candidate_for_code(code)`: `studentId` is credentials' owner of the code. */
export async function candidateForCode(db: Db, orgId: string, studentId: string | null): Promise<string> {
  if (!studentId || !(await access(db, orgId, studentId))) throw refused("candidate_not_found");
  return studentId;
}

// ---------------------------------------------------------------------------
// Contact requests
// ---------------------------------------------------------------------------

/** `send_contact_request(student, role, message)`: one credit, the throttle, cool-offs and daily caps. */
export async function sendContact(tx: Tx, p: { me: string; orgId: string; studentId: string; role: string; message: string; spend: () => Promise<void> }): Promise<string> {
  const l = await recruitLimits(tx);
  const role = p.role.trim();
  const msg = p.message.trim();
  const len = (s: string) => Array.from(s).length;
  if (len(role) < 2 || len(role) > 80) throw refused("name_the_role_or_opportunity");
  if (len(msg) < l.min_message) throw refusedWith("write_at_least_characters_about_the_role", l.min_message);
  if (len(msg) > l.max_message) throw refusedWith("keep_the_message_under_characters", l.max_message);
  if (!(await access(tx, p.orgId, p.studentId))) throw refused("candidate_not_found");
  await limit(tx, `contact:${p.me}`, 100, 86_400);
  await tx`select pg_advisory_xact_lock(hashtextextended(${`contact:${p.orgId}:${p.studentId}`}, 0))`;
  const [last] = await tx<{ status: string; closed_at: Date | null }[]>`
    select status::text, closed_at from market.contact_requests where org_id = ${p.orgId} and student_id = ${p.studentId} order by created_at desc limit 1`;
  if (last?.status === "pending") throw refused("your_team_already_has_a_request_waiting");
  if (last?.status === "accepted" && !last.closed_at) throw refused("this_student_already_accepted_continue");
  const [cool] = await tx`
    select 1 from market.contact_requests where org_id = ${p.orgId} and student_id = ${p.studentId} and status = 'declined'
       and decided_at > now() - make_interval(days => ${l.decline_cooloff_days})`;
  if (cool) throw refusedWith("this_student_declined_you_can_contact", l.decline_cooloff_days);
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.contact_requests where recruiter_id = ${p.me} and created_at > now() - interval '24 hours'`;
  if (n!.n >= l.daily_contacts) throw refusedWith("you_ve_reached_today_s_limit_of_contact", l.daily_contacts);
  // One contact credit, spent in billing (consume_quota: the plan's allowance, then top-ups; refused while a hiring
  // fee is overdue); the handler gives it back if this write fails after.
  await p.spend();
  await throttleCheck(tx, p.orgId);
  const [c] = await tx<{ id: string }[]>`
    insert into market.contact_requests (org_id, recruiter_id, student_id, role_title, message, expires_at)
    values (${p.orgId}, ${p.me}, ${p.studentId}, ${role}, ${msg}, now() + make_interval(days => ${l.contact_expiry_days}))
    returning id::text`;
  await orgLog(tx, p.orgId, p.me, p.studentId, "contact_sent");
  await publish(tx, [
    notice({ user: p.studentId, actor: null, type: "contact_request", entityType: "contact_request", entityId: c!.id }),
    contactChanged(c!.id, p.orgId, p.studentId, "pending", p.me),
  ]);
  return c!.id;
}

/** contact.changed: the request's state, for trust's analytics (contacts) and metrics. Ids and the status only. */
export const contactChanged = (id: string, orgId: string, studentId: string, status: string, recruiterId: string | null = null): NewEvent => ({
  type: "contact.changed",
  subjects: [studentId],
  payload: { contact_request_id: id, org_id: orgId, student_id: studentId, recruiter_id: recruiterId, status },
});

export interface Pending {
  id: string;
  org_id: string;
  recruiter_id: string | null;
  role_title: string;
  message: string;
  created_at: Date;
  reachable: boolean;
}

/** The request a student answers, locked, with whether its recruiter can still be reached. */
export async function pendingFor(tx: Tx, me: string, id: string): Promise<Pending> {
  const [c] = await tx<(Pending & { status: string; expired: boolean })[]>`
    select c.id::text, c.org_id::text, c.recruiter_id::text, c.role_title, c.message, c.created_at, c.status::text, c.expires_at <= now() as expired,
           (c.recruiter_id is not null and o.status = 'verified'
            and exists (select 1 from market.org_members m where m.user_id = c.recruiter_id and m.org_id = c.org_id and m.status = 'active')) as reachable
      from market.contact_requests c join market.organizations o on o.id = c.org_id
     where c.id = ${id} and c.student_id = ${me} for update of c`;
  if (!c) throw refused("request_not_found");
  if (c.status !== "pending") throw refused("this_request_was_already_answered_or_has");
  if (c.expired) {
    await tx`update market.contact_requests set status = 'expired' where id = ${c.id}`;
    throw refused("this_request_has_expired");
  }
  return c;
}

/** `respond_contact_request(id, false, reason)`: a decline never names the student. */
export async function declineContact(tx: Tx, c: Pending, me: string, reason: string | null): Promise<void> {
  const why = Array.from((reason ?? "").trim()).slice(0, 500).join("") || null;
  await tx`update market.contact_requests set status = 'declined', decided_at = now(), decline_reason = ${why} where id = ${c.id}`;
  const events = [contactChanged(c.id, c.org_id, me, "declined")];
  if (c.recruiter_id) events.push(notice({ user: c.recruiter_id, actor: null, type: "contact_declined", entityType: "contact_request", entityId: c.id }));
  await publish(tx, events);
}

/** `respond_contact_request(id, true)`: `threadId` is messaging's DM, opened before this write. */
export async function acceptContact(tx: Tx, c: Pending, me: string, threadId: string): Promise<void> {
  await tx`update market.contact_requests set status = 'accepted', decided_at = now(), thread_id = ${threadId} where id = ${c.id}`;
  await emitOrgEvent(tx, c.org_id, "contact.accepted", { contact_request_id: c.id, candidate_id: me, role_title: c.role_title });
  await publish(tx, [
    contactChanged(c.id, c.org_id, me, "accepted"),
    notice({ user: c.recruiter_id!, actor: me, type: "contact_accepted", entityType: "contact_request", entityId: c.id, data: { thread_id: threadId } }),
  ]);
}

/** `close_contact_chat(id)`: the student ends the conversation; messaging closes the thread (the handler calls it). */
export async function closeContact(tx: Tx, me: string, id: string): Promise<string | null> {
  const [c] = await tx<{ thread_id: string | null }[]>`
    update market.contact_requests set closed_at = coalesce(closed_at, now())
     where id = ${id} and student_id = ${me} and status = 'accepted' returning thread_id::text`;
  if (!c) throw refused("conversation_not_found");
  return c.thread_id;
}

/** `expire_contact_requests()` (in the daily jobs). */
export async function expireContacts(tx: Tx): Promise<number> {
  const rows = await tx<{ id: string; org_id: string; student_id: string }[]>`
    update market.contact_requests set status = 'expired', decided_at = now() where status = 'pending' and expires_at <= now()
    returning id::text, org_id::text, student_id::text`;
  await publish(tx, rows.map((r) => contactChanged(r.id, r.org_id, r.student_id, "expired")));
  return rows.length;
}

export async function myContacts(db: Db, me: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', c.id, 'status', case when c.status = 'pending' and c.expires_at <= now() then 'expired' else c.status::text end,
             'role_title', c.role_title, 'message', c.message, 'created_at', c.created_at, 'expires_at', c.expires_at,
             'decided_at', c.decided_at, 'closed', c.closed_at is not null,
             'thread_id', case when c.status = 'accepted' and c.closed_at is null then c.thread_id end,
             'org', jsonb_build_object('id', o.id, 'name', o.name, 'slug', o.slug, 'industry', o.industry, 'size', o.size, 'city', o.city,
                                       'verified', o.status = 'verified',
                                       'blocked', exists (select 1 from market.company_blocks b where b.student_id = ${me} and b.org_id = o.id)))
             order by c.created_at desc), '[]'::jsonb) as v
      from (select * from market.contact_requests where student_id = ${me} order by created_at desc limit 100) c
      join market.organizations o on o.id = c.org_id`;
  return r!.v;
}

export async function orgContacts(db: Db, orgId: string): Promise<Row[]> {
  const full = await entitled(db, orgId, "talent.full_profile");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', c.id, 'status', case when c.status = 'pending' and c.expires_at <= now() then 'expired' else c.status::text end,
             'role_title', c.role_title, 'created_at', c.created_at, 'decided_at', c.decided_at,
             'by_name', case when c.recruiter_id is not null then '$name:' || c.recruiter_id end,
             'student_id', case when a.ok then c.student_id end,
             'student_name', case when a.ok then '$name:' || c.student_id end,
             'thread_id', case when c.status = 'accepted' and c.closed_at is null then c.thread_id end) order by c.created_at desc), '[]'::jsonb) as v
      from (select * from market.contact_requests where org_id = ${orgId} order by created_at desc limit 100) c
      cross join lateral (select ${sqlAccess(db, orgId, full, db`c.student_id`)} is not null as ok) a`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// Students: preferences, blocks, viewers
// ---------------------------------------------------------------------------

/** `my_recruiter_prefs()`: market's preferences and people's flags (copy). */
export async function myPrefs(db: Db, me: string): Promise<Row | null> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('availability', to_jsonb(coalesce(pr.availability, '{}')), 'city', pr.city, 'remote_ok', coalesce(pr.remote_ok, false),
                              'recruiter_visible', m.recruiter_visible, 'looking_for', to_jsonb(m.looking_for)) as v
      from market.members m left join market.recruiter_prefs pr on pr.user_id = m.user_id where m.user_id = ${me}`;
  return r?.v ?? null;
}

export async function savePrefs(tx: Tx, me: string, availability: string[], city: string, remote: boolean): Promise<void> {
  if (availability.some((a) => !["internship", "full_time", "part_time"].includes(a))) throw refused("availability_is_internship_full_time_or");
  const c = city.trim() || null;
  if (c && (Array.from(c).length < 2 || Array.from(c).length > 60)) throw refused("city_is_2_to_60_characters");
  const av = [...new Set(availability)].sort();
  await tx`
    insert into market.recruiter_prefs (user_id, availability, city, remote_ok) values (${me}, ${av}::text[], ${c}, ${remote})
    on conflict (user_id) do update set availability = excluded.availability, city = excluded.city, remote_ok = excluded.remote_ok, updated_at = now()`;
  await tx`update market.talent_index set availability = ${av}::text[], city = ${c}, remote_ok = ${remote}, refreshed_at = now() where student_id = ${me}`;
}

export async function blockCompany(tx: Tx, me: string, orgId: string): Promise<void> {
  const [o] = await tx`select 1 from market.organizations where id = ${orgId} and status in ('verified', 'suspended')`;
  if (!o) throw refused("company_not_found");
  await tx`insert into market.company_blocks (student_id, org_id) values (${me}, ${orgId}) on conflict do nothing`;
}
export async function unblockCompany(tx: Tx, me: string, orgId: string): Promise<void> {
  await tx`delete from market.company_blocks where student_id = ${me} and org_id = ${orgId}`;
}
export async function blockedCompanies(db: Db, me: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', o.id, 'name', o.name, 'slug', o.slug) order by o.name), '[]'::jsonb) as v
      from market.company_blocks b join market.organizations o on o.id = b.org_id where b.student_id = ${me}`;
  return r!.v;
}

/** `my_profile_viewers()`: counts for everyone; companies' names with privacy.viewer_names. */
export async function profileViewers(db: Db, me: string): Promise<Row> {
  const names = await entitled(db, me, "privacy.viewer_names");
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'companies_30d', (select count(distinct v.org_id) from market.profile_views v where v.student_id = ${me} and v.at > now() - interval '30 days'),
      'views_30d', (select count(*) from market.profile_views v where v.student_id = ${me} and v.at > now() - interval '30 days'),
      'names_visible', ${names}::boolean,
      'companies', case when ${names} then coalesce((
        select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name, 'slug', x.slug, 'last_at', x.last_at) order by x.last_at desc)
          from (select o.id, o.name, o.slug, max(v.at) as last_at from market.profile_views v join market.organizations o on o.id = v.org_id
                 where v.student_id = ${me} and v.at > now() - interval '30 days' group by o.id) x), '[]'::jsonb) end) as v`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// Notes and shortlists (recruit.shortlists)
// ---------------------------------------------------------------------------
async function needShortlists(db: Db, orgId: string): Promise<void> {
  if (!(await entitled(db, orgId, "recruit.shortlists"))) throw refused("shortlists_and_private_notes_come_with");
}

export async function addNote(tx: Tx, p: { me: string; orgId: string; studentId: string; body: string }): Promise<string> {
  await needShortlists(tx, p.orgId);
  if (!(await access(tx, p.orgId, p.studentId))) throw refused("candidate_not_found");
  const body = p.body.trim();
  if (Array.from(body).length < 1 || Array.from(body).length > 2000) throw refused("notes_are_up_to_2_000_characters");
  const [n] = await tx<{ id: string }[]>`insert into market.recruiter_notes (org_id, student_id, author_id, body) values (${p.orgId}, ${p.studentId}, ${p.me}, ${body}) returning id::text`;
  await orgLog(tx, p.orgId, p.me, p.studentId, "noted");
  return n!.id;
}
export async function deleteNote(tx: Tx, me: string, orgId: string, id: string): Promise<void> {
  const r = await tx`
    delete from market.recruiter_notes n where n.id = ${id} and n.org_id = ${orgId}
       and (n.author_id = ${me} or exists (select 1 from market.org_members m where m.org_id = ${orgId} and m.user_id = ${me} and m.role = 'admin'))`;
  if (r.count === 0) throw refused("note_not_found");
}
export async function notesFor(db: Db, me: string, orgId: string, studentId: string): Promise<Row[]> {
  if (!(await access(db, orgId, studentId))) throw refused("candidate_not_found");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', n.id, 'body', n.body, 'created_at', n.created_at,
             'author', case when n.author_id is not null then '$name:' || n.author_id end, 'mine', n.author_id = ${me}) order by n.created_at desc), '[]'::jsonb) as v
      from market.recruiter_notes n where n.org_id = ${orgId} and n.student_id = ${studentId}`;
  return r!.v;
}

const listName = (s: string) => {
  const n = s.trim();
  if (Array.from(n).length < 1 || Array.from(n).length > 60) throw refused("name_the_list_up_to_60_characters");
  return n;
};
export async function createShortlist(tx: Tx, me: string, orgId: string, name: string): Promise<string> {
  await needShortlists(tx, orgId);
  const n = listName(name);
  const [c] = await tx<{ n: number }[]>`select count(*)::int as n from market.recruiter_shortlists where org_id = ${orgId}`;
  if (c!.n >= 50) throw refused("up_to_50_lists_per_organisation");
  const [l] = await tx<{ id: string }[]>`insert into market.recruiter_shortlists (org_id, name, created_by) values (${orgId}, ${n}, ${me}) returning id::text`;
  return l!.id;
}
export async function deleteShortlist(tx: Tx, orgId: string, id: string): Promise<void> {
  const r = await tx`delete from market.recruiter_shortlists where id = ${id} and org_id = ${orgId}`;
  if (r.count === 0) throw refused("list_not_found");
}
export async function renameShortlist(tx: Tx, orgId: string, id: string, name: string): Promise<void> {
  await needShortlists(tx, orgId);
  const n = listName(name);
  const r = await tx`update market.recruiter_shortlists set name = ${n} where id = ${id} and org_id = ${orgId}`;
  if (r.count === 0) throw refused("list_not_found");
}
export async function reorderShortlist(tx: Tx, orgId: string, list: string, items: string[]): Promise<void> {
  await needShortlists(tx, orgId);
  const [l] = await tx`select 1 from market.recruiter_shortlists where id = ${list} and org_id = ${orgId}`;
  if (!l) throw refused("list_not_found");
  if (items.length > 500) throw refused("too_many_entries");
  await tx`
    update market.shortlist_items i set position = o.ord - 1
      from unnest(${items}::uuid[]) with ordinality as o(id, ord)
     where i.id = o.id and i.shortlist_id = ${list}`;
}
export async function addToShortlist(tx: Tx, p: { me: string; orgId: string; list: string; studentId: string }): Promise<string | null> {
  await needShortlists(tx, p.orgId);
  const [l] = await tx`select 1 from market.recruiter_shortlists where id = ${p.list} and org_id = ${p.orgId}`;
  if (!l) throw refused("list_not_found");
  if (!(await access(tx, p.orgId, p.studentId))) throw refused("candidate_not_found");
  const [c] = await tx<{ n: number }[]>`select count(*)::int as n from market.shortlist_items where shortlist_id = ${p.list}`;
  if (c!.n >= 500) throw refused("up_to_500_people_per_list");
  const [i] = await tx<{ id: string }[]>`
    insert into market.shortlist_items (shortlist_id, student_id, position, added_by, hidden)
    values (${p.list}, ${p.studentId}, coalesce((select max(position) + 1 from market.shortlist_items where shortlist_id = ${p.list}), 0), ${p.me},
            not coalesce((select recruiter_visible from market.members where user_id = ${p.studentId}), true))
    on conflict (shortlist_id, student_id) do nothing returning id::text`;
  if (i) await orgLog(tx, p.orgId, p.me, p.studentId, "shortlisted");
  return i?.id ?? null;
}
export async function removeFromShortlist(tx: Tx, orgId: string, item: string): Promise<void> {
  const r = await tx`
    delete from market.shortlist_items i using market.recruiter_shortlists l where i.id = ${item} and l.id = i.shortlist_id and l.org_id = ${orgId}`;
  if (r.count === 0) throw refused("entry_not_found");
}
export async function shortlist(db: Db, orgId: string, list: string): Promise<Row> {
  const [l] = await db<{ name: string }[]>`select name from market.recruiter_shortlists where id = ${list} and org_id = ${orgId}`;
  if (!l) throw refused("list_not_found");
  const full = await entitled(db, orgId, "talent.full_profile");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', x.id, 'visible', x.ok,
             'student_id', case when x.ok then x.student_id end,
             'name', case when x.ok then '$name:' || x.student_id end,
             'university', case when x.ok then '$university:' || m.university_id end,
             'department', case when x.ok then '$department:' || x.student_id end,
             'tier', case when x.ok then '$tier:' || x.student_id end,
             'notes', case when x.ok then (select count(*) from market.recruiter_notes n where n.org_id = ${orgId} and n.student_id = x.student_id) end,
             'added_by', case when x.added_by is not null then '$name:' || x.added_by end,
             'added_at', x.created_at) order by x.position, x.created_at), '[]'::jsonb) as v
      from (select i.*, (not i.hidden and ${sqlAccess(db, orgId, full, db`i.student_id`)} is not null) as ok
              from market.shortlist_items i where i.shortlist_id = ${list}) x
      left join market.members m on m.user_id = x.student_id`;
  return { id: list, name: l.name, items: r!.v };
}
export async function shortlists(db: Db, orgId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', l.id, 'name', l.name, 'count', (select count(*) from market.shortlist_items i where i.shortlist_id = l.id),
             'created_at', l.created_at) order by l.created_at), '[]'::jsonb) as v
      from market.recruiter_shortlists l where l.org_id = ${orgId}`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// Saved searches (saved_searches)
// ---------------------------------------------------------------------------
export async function saveSearch(tx: Tx, p: { me: string; orgId: string; name: string; filters: unknown; frequency: string }): Promise<string> {
  if (!(await entitled(tx, p.orgId, "saved_searches"))) throw refused("saved_searches_aren_t_part_of_your_plan");
  checkFilters(p.filters);
  const name = p.name.trim();
  if (Array.from(name).length < 1 || Array.from(name).length > 60 || !["daily", "weekly"].includes(p.frequency)) throw refused("name_the_search_and_pick_daily_or_weekly");
  const [c] = await tx<{ n: number }[]>`select count(*)::int as n from market.saved_searches where user_id = ${p.me}`;
  if (c!.n >= 10) throw refused("up_to_10_saved_searches");
  const [s] = await tx<{ id: string }[]>`
    insert into market.saved_searches (org_id, user_id, name, filters, frequency) values (${p.orgId}, ${p.me}, ${name}, ${JSON.stringify(p.filters)}::text::jsonb, ${p.frequency})
    returning id::text`;
  return s!.id;
}
export async function deleteSearch(tx: Tx, me: string, orgId: string, id: string): Promise<void> {
  const r = await tx`delete from market.saved_searches where id = ${id} and org_id = ${orgId} and user_id = ${me}`;
  if (r.count === 0) throw refused("saved_search_not_found");
}
export async function savedSearches(db: Db, me: string, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name, 'filters', s.filters, 'frequency', s.frequency, 'last_run_at', s.last_run_at) order by s.created_at), '[]'::jsonb) as v
      from market.saved_searches s where s.org_id = ${orgId} and s.user_id = ${me}`;
  return { entitled: await entitled(db, orgId, "saved_searches"), items: r!.v };
}

/** `run_saved_searches()` (hourly): new matches since the last run, told to the search's owner. */
export async function runSavedSearches(tx: Tx): Promise<number> {
  const due = await tx<{ id: string; org_id: string; user_id: string; filters: unknown; last_run_at: Date }[]>`
    select id::text, org_id::text, user_id::text, filters, last_run_at from market.saved_searches
     where last_run_at <= now() - case frequency when 'daily' then interval '1 day' else interval '7 days' end
     order by last_run_at limit 200`;
  const events: NewEvent[] = [];
  for (const s of due) {
    const [ok] = await tx`select 1 from market.org_members m where m.user_id = ${s.user_id} and m.org_id = ${s.org_id} and m.status = 'active'`;
    if (ok && (await entitled(tx, s.org_id, "saved_searches"))) {
      const rows = await matches(tx, s.org_id, s.filters, 1, 0, s.last_run_at).catch(() => []);
      const count = rows.length ? Number(rows[0]!["total"]) : 0;
      if (count > 0) events.push(notice({ user: s.user_id, actor: null, type: "saved_search_matches", entityType: "saved_search", entityId: s.id, data: { count } }));
    }
    await tx`update market.saved_searches set last_run_at = now() where id = ${s.id}`;
  }
  await publish(tx, events);
  return events.length;
}

// ---------------------------------------------------------------------------
// The index (talent-index-refresh, every 15 minutes; one batch call per owner per page)
// ---------------------------------------------------------------------------
export interface IndexFacts {
  /** People's cards: department text, username, onboarding (cv_eligible's half). */
  cards: Map<string, { department: string; username: string }>;
  /** Identity's bans (cv_eligible's other half). */
  banned: Set<string>;
  /** Work's skills (L1+) with passed code checks and AI-assisted flags. */
  skills: Map<string, { skill: string; level: number; checked: boolean; ai: boolean }[]>;
  tiers: Map<string, string>;
  lastActive: Map<string, Date>;
}

/** Students the index may hold (talent_rows' profile half, from people's copy), a page at a time. */
export async function candidates(db: Db, after: string, n: number): Promise<string[]> {
  const rows = await db<{ id: string }[]>`
    select user_id::text as id from market.members
     where role = 'student' and recruiter_visible and onboarding_complete and status in ('active', 'graduate') and university_id is not null
       and user_id > ${after}::uuid order by user_id limit ${n}`;
  return rows.map((r) => r.id);
}

/** Upserts a page's rows (`talent_rows`) and returns the ids kept. */
export async function writeIndex(tx: Tx, ids: readonly string[], f: IndexFacts): Promise<string[]> {
  const rows = ids
    .filter((id) => f.cards.get(id)?.username && !f.banned.has(id))
    .map((id) => {
      const s = f.skills.get(id) ?? [];
      return {
        student_id: id,
        department: f.cards.get(id)!.department || null,
        tier: f.tiers.get(id) ?? null,
        skills: Object.fromEntries(s.filter((x) => x.level >= 1).map((x) => [x.skill, x.level])),
        checked: s.filter((x) => x.checked).map((x) => x.skill),
        ai: s.filter((x) => x.ai).map((x) => x.skill),
        last_active_at: f.lastActive.get(id)?.toISOString() ?? null,
      };
    });
  if (rows.length === 0) return [];
  await tx`
    insert into market.talent_index as t (student_id, university_id, department, graduation_year, tier, skills, checked_skills, ai_skills, last_active_at, looking_for, availability, city, remote_ok)
    select r.student_id, m.university_id, r.department, m.graduation_year, r.tier::market.ranking_tier, r.skills, r.checked, r.ai, r.last_active_at,
           m.looking_for, coalesce(pr.availability, '{}'), pr.city, coalesce(pr.remote_ok, false)
      from jsonb_to_recordset(${JSON.stringify(rows)}::text::jsonb)
           as r(student_id uuid, department text, tier text, skills jsonb, checked text[], ai text[], last_active_at timestamptz)
      join market.members m on m.user_id = r.student_id
      left join market.recruiter_prefs pr on pr.user_id = r.student_id
    on conflict (student_id) do update
       set university_id = excluded.university_id, department = excluded.department, graduation_year = excluded.graduation_year, tier = excluded.tier,
           skills = excluded.skills, checked_skills = excluded.checked_skills, ai_skills = excluded.ai_skills, last_active_at = excluded.last_active_at,
           looking_for = excluded.looking_for, availability = excluded.availability, city = excluded.city, remote_ok = excluded.remote_ok, refreshed_at = now()`;
  return rows.map((r) => r.student_id);
}

/** After a full run: students no longer eligible leave the index. */
export async function pruneIndex(tx: Tx, kept: readonly string[]): Promise<number> {
  const r = await tx`delete from market.talent_index where not (student_id = any(${[...kept]}::uuid[]))`;
  return r.count;
}

/** One student leaves at once (profile.updated turned visibility off, or they went). */
export async function dropFromIndex(tx: Tx, studentId: string): Promise<void> {
  await tx`delete from market.talent_index where student_id = ${studentId}`;
}

export async function saveSkills(tx: Tx, skills: { id: string; name: string; category: string }[]): Promise<void> {
  if (skills.length === 0) return;
  await tx`
    insert into market.skills (id, name, category, retired)
    select x.id, x.name, nullif(x.category, ''), false from jsonb_to_recordset(${JSON.stringify(skills)}::text::jsonb) as x(id text, name text, category text)
    on conflict (id) do update set name = excluded.name, category = excluded.category, retired = false, updated_at = now()`;
  await tx`update market.skills set retired = true, updated_at = now() where not (id = any(${skills.map((s) => s.id)}::text[])) and not retired`;
}
