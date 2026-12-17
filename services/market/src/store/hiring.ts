import type { NewEvent } from "@skilient/platform";
import { refused, refusedWith } from "../refusals";
import { emitOrgEvent } from "./api";
import { limit, limitOf, orgLog, publish, type Db, type Row, type Tx } from "./db";
import { notice } from "./notices";
import { orgStatusChanged } from "./orgs";
import { TIERS } from "./talent";
import { access } from "./talent";

/**
 * Jobs: posts (draft, live, closed, paused), applications and their stages, hires and the 90-day outcome question,
 * invites to apply and the public company page. Ported from 20261015000000_recruiter_jobs.sql at the latest
 * definitions. Billing (W12) reads hire.recorded for hiring fees; trust counts applications and hires.
 */

const len = (s: string) => Array.from(s).length;
const STAGES = ["applied", "screening", "interview", "offer", "hired"] as const;

/** `valid_skill_requirements(p)`. */
export function validRequirements(v: unknown): boolean {
  return (
    Array.isArray(v) &&
    v.length <= 10 &&
    v.every((e) => {
      const o = e as Record<string, unknown> | null;
      const lv = o && (typeof o["min_level"] === "string" || typeof o["min_level"] === "number") ? String(o["min_level"]) : "";
      return o && typeof o === "object" && !Array.isArray(o) && /^[a-z0-9][a-z0-9-]{0,39}$/.test(typeof o["skill"] === "string" ? o["skill"] : "") && /^[1-4]$/.test(lv);
    })
  );
}

export interface JobInput {
  title?: string;
  type?: string;
  location?: string;
  remote?: boolean | string;
  salary_min?: number | string;
  salary_max?: number | string;
  currency?: string;
  pay_period?: string;
  min_tier?: string;
  min_skill_levels?: unknown;
  openings?: number | string;
  deadline?: string;
  description?: string;
}

const int = (v: unknown): number | null => {
  if (v === undefined || v === null || v === "") return null;
  const n = Number(v);
  if (!Number.isInteger(n)) throw refused("check_the_pay_range_and_the_deadline");
  return n;
};

/** `save_job(id, p)`: a new draft, or an edit of a job that isn't closed. `today` is the database's current_date. */
export async function saveJob(tx: Tx, p: { me: string; orgId: string; id: string | null; input: JobInput }): Promise<string> {
  const i = p.input;
  const title = (i.title ?? "").trim();
  const type = i.type ?? null;
  const loc = (i.location ?? "").trim() || null;
  const remote = i.remote === true || i.remote === "true";
  const min = int(i.salary_min);
  const max = int(i.salary_max);
  let deadline: string | null = null;
  if (i.deadline) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(i.deadline) || Number.isNaN(Date.parse(i.deadline))) throw refused("check_the_pay_range_and_the_deadline");
    deadline = i.deadline;
  }
  const cur = i.currency ?? "PKR";
  const period = i.pay_period ?? "month";
  const tier = i.min_tier ? i.min_tier : null;
  if (tier && !(TIERS as readonly string[]).includes(tier)) throw refused("invalid_input");
  const skills = i.min_skill_levels ?? [];
  const openings = int(i.openings) ?? 1;
  const desc = (i.description ?? "").trim();
  if (min === null || max === null || min <= 0 || max < min) throw refused("add_the_stipend_or_salary_range_jobs");
  if (len(title) < 3 || len(title) > 100) throw refused("give_the_role_a_title_of_3_to_100");
  if (!type || !["internship", "full_time", "part_time"].includes(type)) throw refused("pick_internship_full_time_or_part_time");
  if (!["PKR", "USD"].includes(cur) || !["month", "year"].includes(period)) throw refused("pick_pkr_or_usd_per_month_or_per_year");
  if (!remote && !loc) throw refused("add_a_location_or_mark_the_role_as");
  if (openings < 1 || openings > 100) throw refused("openings_are_1_to_100");
  if (len(desc) < 50 || len(desc) > 5000) throw refused("describe_the_role_in_50_to_5_000");
  if (!validRequirements(skills)) throw refused("each_required_skill_needs_a_name_and_a");
  const [d] = await tx<{ past: boolean | null }[]>`select ${deadline}::date < current_date as past`;
  if (!deadline || d!.past) throw refused("the_deadline_must_be_today_or_later");
  const sk = JSON.stringify(skills);
  if (!p.id) {
    await limit(tx, `job_create:${p.me}`, 30, 86_400);
    const [j] = await tx<{ id: string }[]>`
      insert into market.job_posts (org_id, created_by, title, type, location, remote, salary_min, salary_max, currency, pay_period, min_tier, min_skill_levels, openings, deadline, description)
      values (${p.orgId}, ${p.me}, ${title}, ${type}, ${loc}, ${remote}, ${min}, ${max}, ${cur}, ${period}, ${tier}::market.ranking_tier, ${sk}::text::jsonb, ${openings}, ${deadline}, ${desc})
      returning id::text`;
    return j!.id;
  }
  const [j] = await tx<{ status: string }[]>`select status::text from market.job_posts where id = ${p.id} and org_id = ${p.orgId} for update`;
  if (!j) throw refused("job_not_found");
  if (j.status === "closed") throw refused("a_closed_job_can_t_be_edited");
  await tx`
    update market.job_posts
       set title = ${title}, type = ${type}, location = ${loc}, remote = ${remote}, salary_min = ${min}, salary_max = ${max}, currency = ${cur}, pay_period = ${period},
           min_tier = ${tier}::market.ranking_tier, min_skill_levels = ${sk}::text::jsonb, openings = ${openings}, deadline = ${deadline}, description = ${desc}, updated_at = now()
     where id = ${p.id}`;
  return p.id;
}

export async function publishJob(tx: Tx, orgId: string, id: string): Promise<void> {
  const cap = await limitOf(tx, orgId, "jobs.active_posts");
  await tx`select pg_advisory_xact_lock(hashtextextended(${`job-slots:${orgId}`}, 0))`;
  const [j] = await tx<{ status: string; past: boolean }[]>`select status::text, deadline < current_date as past from market.job_posts where id = ${id} and org_id = ${orgId} for update`;
  if (!j) throw refused("job_not_found");
  if (j.status !== "draft") throw refused("only_a_draft_can_be_published");
  if (j.past) throw refused("the_deadline_has_passed_change_it_first");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.job_posts where org_id = ${orgId} and status = 'live'`;
  if (cap === null || n!.n >= cap) throw refused("you_have_no_free_job_post_slot_close_a");
  await tx`update market.job_posts set status = 'live', published_at = now(), updated_at = now() where id = ${id}`;
}

export async function closeJob(tx: Tx, orgId: string, id: string): Promise<void> {
  const r = await tx`update market.job_posts set status = 'closed', closed_at = now(), updated_at = now() where id = ${id} and org_id = ${orgId} and status in ('draft', 'live')`;
  if (r.count === 0) throw refused("job_not_found");
}

export async function jobsForOrg(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', j.id, 'title', j.title, 'type', j.type, 'status', j.status, 'deadline', j.deadline, 'location', j.location, 'remote', j.remote, 'created_at', j.created_at,
             'applicants', (select count(*) from market.job_applications a where a.job_id = j.id and a.stage <> 'withdrawn'),
             'hired', (select count(*) from market.job_applications a where a.job_id = j.id and a.stage = 'hired'),
             'openings', j.openings) order by j.created_at desc), '[]'::jsonb) as v
      from market.job_posts j where j.org_id = ${orgId}`;
  return { slots_limit: await limitOf(db, orgId, "jobs.active_posts"), jobs: r!.v };
}

export async function jobGet(db: Db, orgId: string, id: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`select to_jsonb(j) - 'created_by' as v from market.job_posts j where j.id = ${id} and j.org_id = ${orgId}`;
  if (!r) throw refused("job_not_found");
  return r.v;
}

/** A student's standing for a job's requirements (ranking's tier and work's levels, read by the handler). */
export interface Standing {
  tier: string | null;
  levels: Map<string, number>;
}

/** `unmet_requirements(student, tier, skills)`: what the student lacks, worded as the stack worded it. */
export async function unmet(db: Db, s: Standing, tier: string | null, skills: { skill: string; min_level: number | string }[]): Promise<string[]> {
  const out: string[] = [];
  if (tier && TIERS.indexOf((s.tier ?? "raw") as (typeof TIERS)[number]) < TIERS.indexOf(tier as (typeof TIERS)[number])) out.push(`${tier[0]!.toUpperCase()}${tier.slice(1)} tier`);
  const names = new Map(
    (await db<{ id: string; name: string }[]>`select id, name from market.skills where id = any(${skills.map((x) => x.skill)}::text[])`).map((r) => [r.id, r.name]),
  );
  for (const e of skills) if ((s.levels.get(e.skill) ?? 0) < Number(e.min_level)) out.push(`L${e.min_level} ${names.get(e.skill) ?? e.skill}`);
  return out;
}

interface Job {
  id: string;
  org_id: string;
  created_by: string | null;
  title: string;
  type: string;
  status: string;
  past: boolean;
  min_tier: string | null;
  min_skill_levels: { skill: string; min_level: number | string }[];
}
async function job(db: Db, id: string): Promise<Job | undefined> {
  const [j] = await db<Job[]>`
    select id::text, org_id::text, created_by::text, title, type, status::text, deadline < current_date as past, min_tier::text, min_skill_levels
      from market.job_posts where id = ${id}`;
  return j;
}

/** `job_public(id)`: the student's view of a job; `standing` from ranking and work. */
export async function jobPublic(db: Db, me: string, id: string, standing: Standing): Promise<Row> {
  const j = await job(db, id);
  const [ok] = j
    ? await db<{ show: boolean }[]>`
        select o.status = 'verified' and (${j.status} = 'live' or exists (select 1 from market.job_applications a where a.job_id = ${id} and a.student_id = ${me}))
               and not exists (select 1 from market.company_blocks b where b.student_id = ${me} and b.org_id = o.id) as show
          from market.organizations o where o.id = ${j.org_id}`
    : [];
  if (!j || !ok?.show) throw refused("job_not_found");
  const missing = await unmet(db, standing, j.min_tier, j.min_skill_levels);
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', j.id, 'title', j.title, 'type', j.type, 'location', j.location, 'remote', j.remote,
      'salary_min', j.salary_min, 'salary_max', j.salary_max, 'currency', j.currency, 'pay_period', j.pay_period,
      'openings', j.openings, 'deadline', j.deadline, 'description', j.description, 'status', j.status, 'min_tier', j.min_tier,
      'requirements', (select coalesce(jsonb_agg(jsonb_build_object('name', coalesce(s.name, e ->> 'skill'), 'min_level', (e ->> 'min_level')::integer)), '[]'::jsonb)
                         from jsonb_array_elements(j.min_skill_levels) e left join market.skills s on s.id = e ->> 'skill'),
      'unmet', ${JSON.stringify(missing)}::text::jsonb,
      'org', jsonb_build_object('id', o.id, 'name', o.name, 'slug', o.slug, 'city', o.city),
      'application', (select jsonb_build_object('id', a.id, 'stage', a.stage) from market.job_applications a where a.job_id = j.id and a.student_id = ${me}),
      'invited', exists (select 1 from market.job_invites i where i.job_id = j.id and i.student_id = ${me})) as v
      from market.job_posts j join market.organizations o on o.id = j.org_id where j.id = ${id}`;
  return r!.v;
}

/** application.moved: an application's stage (created as `applied`), for trust's analytics and metrics. Ids only. */
export const applicationMoved = (id: string, jobId: string, orgId: string, studentId: string, stage: string, from: string | null, actorId: string | null): NewEvent => ({
  type: "application.moved",
  subjects: [studentId],
  payload: { application_id: id, job_id: jobId, org_id: orgId, student_id: studentId, stage, from, actor_id: actorId },
});

/**
 * `apply_to_job(job, note)`. `eligible` is cv_eligible (people and identity), `standing` the student's tier and
 * levels, `cvCode` credentials' latest valid code.
 */
export async function apply(tx: Tx, p: { me: string; jobId: string; note: string; eligible: boolean; standing: Standing; cvCode: string | null }): Promise<string> {
  if (!p.eligible) throw refused("only_students_with_a_finished_profile");
  const j = await job(tx, p.jobId);
  const [open] = j
    ? await tx<{ ok: boolean }[]>`
        select exists (select 1 from market.organizations o where o.id = ${j.org_id} and o.status = 'verified')
           and not exists (select 1 from market.company_blocks b where b.student_id = ${p.me} and b.org_id = ${j.org_id}) as ok`
    : [];
  if (!j || j.status !== "live" || j.past || !open?.ok) throw refused("this_job_isn_t_open_for_applications");
  const note = p.note.trim() || null;
  if (note && len(note) > 300) throw refused("keep_the_note_under_300_characters");
  const missing = await unmet(tx, p.standing, j.min_tier, j.min_skill_levels);
  if (missing.length) throw refusedWith("you_don_t_meet_the_requirements_yet", missing.join(", "));
  await limit(tx, `apply:${p.me}`, 30, 86_400);
  const [dup] = await tx`select 1 from market.job_applications where job_id = ${p.jobId} and student_id = ${p.me}`;
  if (dup) throw refused("you_already_applied_to_this_job");
  const [a] = await tx<{ id: string }[]>`insert into market.job_applications (job_id, student_id, note, cv_code) values (${p.jobId}, ${p.me}, ${note}, ${p.cvCode}) returning id::text`;
  await tx`insert into market.application_events (application_id, stage, actor_id) values (${a!.id}, 'applied', ${p.me})`;
  await emitOrgEvent(tx, j.org_id, "application.created", { application_id: a!.id, job_id: j.id, candidate_id: p.me });
  const events = [applicationMoved(a!.id, j.id, j.org_id, p.me, "applied", null, p.me)];
  if (j.created_by) events.push(notice({ user: j.created_by, actor: null, type: "job_application_received", entityType: "job_application", entityId: a!.id }));
  await publish(tx, events);
  return a!.id;
}

export async function withdraw(tx: Tx, me: string, id: string): Promise<void> {
  const [a] = await tx<{ job_id: string; org_id: string; before: string }[]>`
    update market.job_applications a set stage = 'withdrawn', stage_changed_at = now() from market.job_posts j,
           (select stage::text as before from market.job_applications where id = ${id}) b
     where a.id = ${id} and a.student_id = ${me} and a.stage not in ('hired', 'rejected', 'withdrawn') and j.id = a.job_id
    returning a.job_id::text, j.org_id::text, b.before`;
  if (!a) throw refused("application_not_found");
  await tx`insert into market.application_events (application_id, stage, actor_id) values (${id}, 'withdrawn', ${me})`;
  await publish(tx, [applicationMoved(id, a.job_id, a.org_id, me, "withdrawn", a.before, me)]);
}

/** `job_applicants(job)`: names, departments, tiers and top skills as placeholders. */
export async function applicants(db: Db, orgId: string, jobId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'job', jsonb_build_object('id', j.id, 'title', j.title, 'status', j.status, 'type', j.type, 'openings', j.openings, 'min_tier', j.min_tier, 'min_skill_levels', j.min_skill_levels),
      'applicants', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'id', a.id, 'student_id', a.student_id, 'name', '$name:' || a.student_id, 'university', case when m.university_id is not null then '$university:' || m.university_id end,
                 'department', '$department:' || a.student_id, 'batch', m.graduation_year, 'tier', '$tier:' || a.student_id, 'note', a.note, 'stage', a.stage,
                 'reject_reason', a.reject_reason, 'applied_at', a.applied_at, 'stage_changed_at', a.stage_changed_at, 'cv_code', a.cv_code,
                 'skills', '$skills:' || a.student_id) order by a.applied_at)
          from market.job_applications a left join market.members m on m.user_id = a.student_id
         where a.job_id = j.id and a.stage <> 'withdrawn'), '[]'::jsonb)) as v
      from market.job_posts j where j.id = ${jobId} and j.org_id = ${orgId}`;
  if (!r) throw refused("job_not_found");
  return r.v;
}

/** `move_application_one(org, actor, id, stage, reason)`: forward only; a rejection needs a reason; hired records a hire. */
export async function moveOne(tx: Tx, p: { orgId: string; actor: string; id: string; stage: string; reason: string | null }): Promise<NewEvent[]> {
  const [a] = await tx<{ id: string; job_id: string; student_id: string; stage: string; job_type: string }[]>`
    select a.id::text, a.job_id::text, a.student_id::text, a.stage::text, jp.type as job_type
      from market.job_applications a join market.job_posts jp on jp.id = a.job_id
     where a.id = ${p.id} and jp.org_id = ${p.orgId} for update of a`;
  if (!a) throw refused("application_not_found");
  if (["hired", "rejected", "withdrawn"].includes(a.stage)) throw refusedWith("this_application_is_already", a.stage);
  if (p.stage === "rejected") {
    if (!p.reason || !["skills_gap", "position_filled", "other"].includes(p.reason)) throw refused("pick_a_reason_skills_gap_position_filled");
  } else if ((STAGES as readonly string[]).includes(p.stage)) {
    if (STAGES.indexOf(p.stage as (typeof STAGES)[number]) <= STAGES.indexOf(a.stage as (typeof STAGES)[number])) throw refused("applications_only_move_forward");
  } else throw refused("unknown_stage");
  const reason = p.stage === "rejected" ? p.reason : null;
  await tx`update market.job_applications set stage = ${p.stage}::market.application_stage, reject_reason = ${reason}, stage_changed_at = now() where id = ${a.id}`;
  await tx`insert into market.application_events (application_id, stage, reject_reason, actor_id) values (${a.id}, ${p.stage}::market.application_stage, ${reason}, ${p.actor})`;
  const events: NewEvent[] = [
    applicationMoved(a.id, a.job_id, p.orgId, a.student_id, p.stage, a.stage, p.actor),
    notice({ user: a.student_id, actor: null, type: "application_stage", entityType: "job_application", entityId: a.id, data: { stage: p.stage, reason } }),
  ];
  if (p.stage === "hired") {
    const [h] = await tx<{ id: string; kind: string; hired_at: Date }[]>`
      insert into market.hires (org_id, student_id, job_id, application_id, hired_by, job_type, kind)
      values (${p.orgId}, ${a.student_id}, ${a.job_id}, ${a.id}, ${p.actor}, ${a.job_type}, ${a.job_type === "internship" ? "intern" : "full_time"})
      on conflict (application_id) do nothing returning id::text, kind, hired_at`;
    await orgLog(tx, p.orgId, p.actor, a.student_id, "hired");
    if (h) events.push({ type: "hire.recorded", subjects: [a.student_id], payload: { hire_id: h.id, org_id: p.orgId, student_id: a.student_id, job_id: a.job_id, job_type: a.job_type, kind: h.kind, hired_by: p.actor, hired_at: h.hired_at.toISOString() } });
  }
  return events;
}

export async function move(tx: Tx, p: { orgId: string; actor: string; id: string; stage: string; reason: string | null }): Promise<void> {
  await publish(tx, await moveOne(tx, p));
}

/** `bulk_move_applications(ids, stage, reason)`: all or none, at most 100. */
export async function bulkMove(tx: Tx, p: { orgId: string; actor: string; ids: string[]; stage: string; reason: string | null }): Promise<number> {
  if (p.ids.length > 100) throw refused("move_up_to_100_at_a_time");
  const events: NewEvent[] = [];
  for (const id of p.ids) events.push(...(await moveOne(tx, { ...p, id })));
  await publish(tx, events);
  return p.ids.length;
}

/** `application_label(reason)`. */
export const LABEL: Record<string, string> = {
  skills_gap: "The skills didn't match this role closely enough.",
  position_filled: "The position has been filled.",
};
export const label = (r: string | null) => (r ? (LABEL[r] ?? "The company has decided not to go ahead.") : "The company has decided not to go ahead.");

export async function applicationGet(db: Db, me: string, id: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', a.id, 'stage', a.stage, 'note', a.note, 'applied_at', a.applied_at,
      'reason', case when a.stage = 'rejected' then case a.reject_reason when 'skills_gap' then ${LABEL["skills_gap"]!} when 'position_filled' then ${LABEL["position_filled"]!}
                                                     else 'The company has decided not to go ahead.' end end,
      'job', jsonb_build_object('id', j.id, 'title', j.title, 'type', j.type),
      'org', jsonb_build_object('name', o.name, 'slug', o.slug),
      'history', (select coalesce(jsonb_agg(jsonb_build_object('stage', e.stage, 'at', e.at) order by e.at, e.id), '[]'::jsonb) from market.application_events e where e.application_id = a.id)) as v
      from market.job_applications a join market.job_posts j on j.id = a.job_id join market.organizations o on o.id = j.org_id
     where a.id = ${id} and a.student_id = ${me}`;
  if (!r) throw refused("application_not_found");
  return r.v;
}

export async function hiresList(db: Db, orgId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', h.id, 'hired_at', h.hired_at, 'kind', h.kind, 'job_title', j.title,
             'student_name', case when h.student_id is not null then '$name:' || h.student_id end,
             'asked', o.asked_at is not null, 'answer', o.answer, 'answered_at', o.answered_at, 'due', o.asked_at is not null and o.answer is null) order by h.hired_at desc), '[]'::jsonb) as v
      from market.hires h left join market.job_posts j on j.id = h.job_id left join market.hire_outcomes o on o.hire_id = h.id
     where h.org_id = ${orgId}`;
  return r!.v;
}

export async function answerOutcome(tx: Tx, me: string, orgId: string, hireId: string, answer: string): Promise<void> {
  if (!["yes", "partly", "no", "left"].includes(answer)) throw refused("answer_yes_partly_no_or_left");
  const r = await tx`
    update market.hire_outcomes o set answer = ${answer}, answered_at = now(), answered_by = ${me} from market.hires h
     where o.hire_id = ${hireId} and h.id = o.hire_id and h.org_id = ${orgId} and o.answer is null`;
  if (r.count === 0) throw refused("there_is_no_open_question_for_this_hire");
}

/** `ask_hire_outcomes()` (daily): 90 days after a hire, the hirer (or the first admin) is asked how it went. */
export async function askOutcomes(tx: Tx): Promise<number> {
  const rows = await tx<{ id: string; to: string | null }[]>`
    with h as (
      select hi.* from market.hires hi where hi.hired_at <= now() - interval '90 days' and not exists (select 1 from market.hire_outcomes o where o.hire_id = hi.id) limit 500),
    ins as (insert into market.hire_outcomes (hire_id) select id from h on conflict do nothing returning hire_id)
    select h.id::text, (select m.user_id::text from market.org_members m where m.org_id = h.org_id and m.status = 'active' and (m.user_id = h.hired_by or m.role = 'admin')
                         order by (m.user_id = h.hired_by) desc, m.created_at limit 1) as to
      from h join ins on ins.hire_id = h.id`;
  await publish(tx, rows.filter((r) => r.to).map((r) => notice({ user: r.to!, actor: null, type: "hire_outcome_due", entityType: "hire", entityId: r.id })));
  return rows.length;
}

/** `invite_to_apply(job, students)`: up to 50, skipping anyone the organisation can't see or who applied. */
export async function inviteToApply(tx: Tx, p: { me: string; orgId: string; jobId: string; students: string[] }): Promise<number> {
  const [j] = await tx<{ status: string }[]>`select status::text from market.job_posts where id = ${p.jobId} and org_id = ${p.orgId}`;
  if (!j || j.status !== "live") throw refused("pick_one_of_your_live_jobs");
  if (p.students.length > 50) throw refused("invite_up_to_50_people_at_a_time");
  await limit(tx, `invite_apply:${p.me}`, 100, 86_400);
  const events: NewEvent[] = [];
  for (const s of [...new Set(p.students)]) {
    if (!(await access(tx, p.orgId, s))) continue;
    const [applied] = await tx`select 1 from market.job_applications where job_id = ${p.jobId} and student_id = ${s}`;
    if (applied) continue;
    const ins = await tx`insert into market.job_invites (job_id, student_id, invited_by) values (${p.jobId}, ${s}, ${p.me}) on conflict do nothing returning 1`;
    if (ins.length === 0) continue;
    await orgLog(tx, p.orgId, p.me, s, "invited_to_apply");
    events.push(notice({ user: s, actor: null, type: "job_invite", entityType: "job_post", entityId: p.jobId }));
  }
  await publish(tx, events);
  return events.length;
}

/** `company_page(slug)`: signed-in readers; a pending organisation only to its members. Never hiring statistics. */
export async function companyPage(db: Db, me: string, slug: string): Promise<Row> {
  const [r] = await db<{ v: Row; show: boolean }[]>`
    with o as (select o.*, exists (select 1 from market.org_members m where m.org_id = o.id and m.user_id = ${me} and m.status = 'active') as member
                 from market.organizations o where o.slug = ${slug})
    select o.status = 'verified' or o.member as show,
           jsonb_build_object(
             'id', o.id, 'slug', o.slug, 'name', o.name, 'about', o.about, 'website', o.website, 'industry', o.industry,
             'size', o.size, 'city', o.city, 'locations', to_jsonb(o.locations), 'status', o.status, 'is_member', o.member,
             'blocked', exists (select 1 from market.company_blocks b where b.student_id = ${me} and b.org_id = o.id),
             'roles', case when o.status = 'verified' then coalesce((
                        select jsonb_agg(jsonb_build_object('id', j.id, 'title', j.title, 'type', j.type, 'location', j.location, 'remote', j.remote, 'deadline', j.deadline)
                                         order by j.published_at desc)
                          from market.job_posts j where j.org_id = o.id and j.status = 'live' and j.deadline >= current_date), '[]'::jsonb) else '[]'::jsonb end) as v
      from o`;
  if (!r || !r.show) throw refused("company_not_found");
  return r.v;
}

export async function updateCompanyPage(tx: Tx, orgId: string, p: { about?: string; locations?: unknown; linkedin_url?: string; industry?: string; size?: string }): Promise<void> {
  const about = (p.about ?? "").trim() || null;
  if (about && len(about) > 1500) throw refused("keep_the_about_text_under_1_500");
  const locations = (Array.isArray(p.locations) ? p.locations : [])
    .map((x) => (typeof x === "string" ? x.trim() : ""))
    .filter((x) => len(x) >= 2 && len(x) <= 60)
    .slice(0, 10);
  const linkedin = (p.linkedin_url ?? "").trim() || null;
  if (linkedin && !/^https:\/\/([a-z]{2,3}\.)?linkedin\.com\/\S+$/.test(linkedin)) throw refused("enter_a_linkedin_page_address_starting");
  const industry = (p.industry ?? "").trim();
  if (len(industry) < 2 || len(industry) > 60 || !["1-10", "11-50", "51-200", "201-1000", "1000+"].includes(p.size ?? "")) throw refused("enter_the_industry_and_company_size");
  const [updated] = await tx<{ id: string; name: string; slug: string; status: string; verified_at: Date | null }[]>`
    update market.organizations set about = ${about}, locations = ${locations}::text[], linkedin_url = ${linkedin}, industry = ${industry}, size = ${p.size!}, updated_at = now()
     where id = ${orgId}
    returning id::text, name, slug, status::text as status, verified_at`;
  if (updated) await publish(tx, [orgStatusChanged(updated)]);
}

/** `close_expired_jobs()` (daily). */
export async function closeExpiredJobs(tx: Tx): Promise<number> {
  const r = await tx`update market.job_posts set status = 'closed', closed_at = now(), updated_at = now() where status = 'live' and deadline < current_date`;
  return r.count;
}
