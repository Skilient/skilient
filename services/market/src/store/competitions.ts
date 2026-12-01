import type { NewEvent } from "@skilient/platform";
import { refused, refusedWith } from "../refusals";
import { audit, entitled, publish, type Db, type Row, type Tx } from "./db";
import { validRequirements } from "./hiring";
import { notice } from "./notices";
import { TIERS } from "./talent";

/**
 * Competitions (organisation briefs reviewed by accounts staff) and the parts university hackathons share: teams,
 * repository submissions, rubric scores, results with L3/L4 awards (competition.awarded for work), the tick and the
 * repository freeze (competition-freeze on the stack). Ported from 20261015000000_recruiter_jobs.sql and
 * supabase/functions/_shared/competitions/freeze.ts.
 */

const len = (s: string) => Array.from(s).length;

/** `rubric_ok(p)`: 2 to 6 criteria whose weights add up to 100. */
export function rubricOk(p: unknown): boolean {
  if (!Array.isArray(p) || p.length < 2 || p.length > 6) return false;
  let sum = 0;
  for (const e of p) {
    const o = e as Record<string, unknown> | null;
    if (!o || typeof o !== "object" || Array.isArray(o)) return false;
    const c = typeof o["criterion"] === "string" ? o["criterion"].trim() : "";
    const w = typeof o["weight"] === "number" || typeof o["weight"] === "string" ? String(o["weight"]) : "";
    if (len(c) < 2 || len(c) > 80 || !/^[0-9]{1,3}$/.test(w)) return false;
    sum += Number(w);
  }
  return sum === 100;
}

export interface CompetitionInput {
  title?: string;
  role?: string;
  skills?: unknown;
  brief?: string;
  brief_template?: string;
  starts_on?: string;
  ends_on?: string;
  team_size?: number | string;
  eligible_universities?: unknown;
  min_tier?: string;
  prize?: string;
  rubric?: unknown;
}

const isDate = (s: string | undefined): s is string => typeof s === "string" && /^\d{4}-\d{2}-\d{2}$/.test(s) && !Number.isNaN(Date.parse(s));
const days = (a: string, b: string) => Math.round((Date.parse(b) - Date.parse(a)) / 86_400_000);

/** `save_competition(id, p)`: a draft (or a rejected brief edited back to draft). */
export async function saveCompetition(tx: Tx, p: { me: string; orgId: string; id: string | null; input: CompetitionInput }): Promise<string> {
  if (!(await entitled(tx, p.orgId, "competitions.create"))) throw refused("competitions_aren_t_part_of_your_plan");
  const i = p.input;
  if ((i.starts_on && !isDate(i.starts_on)) || (i.ends_on && !isDate(i.ends_on))) throw refused("check_the_dates");
  if (!isDate(i.starts_on) || !isDate(i.ends_on) || days(i.starts_on, i.ends_on) < 7 || days(i.starts_on, i.ends_on) > 21) throw refused("a_competition_runs_7_to_21_days");
  const title = (i.title ?? "").trim();
  const role = (i.role ?? "").trim();
  if (len(title) < 3 || len(title) > 100 || len(role) < 2 || len(role) > 80) throw refused("give_the_competition_a_title_and_name");
  const brief = (i.brief ?? "").trim();
  if (len(brief) < 100 || len(brief) > 6000) throw refused("the_brief_is_100_to_6_000_characters");
  const size = i.team_size === undefined || i.team_size === "" ? 1 : Number(i.team_size);
  if (!Number.isInteger(size) || size < 1 || size > 3) throw refused("teams_are_1_to_3_people");
  const prize = (i.prize ?? "").trim();
  if (len(prize) < 3 || len(prize) > 300) throw refused("a_prize_is_required");
  const skills = i.skills ?? [];
  if (!validRequirements(skills) || (skills as unknown[]).length === 0) throw refused("add_the_skills_the_brief_tests");
  const rubric = i.rubric ?? [];
  if (!rubricOk(rubric)) throw refused("the_rubric_needs_2_to_6_criteria_whose");
  const unis = Array.isArray(i.eligible_universities) ? (i.eligible_universities as unknown[]).map(String) : [];
  if (unis.some((u) => !/^[0-9a-f-]{36}$/.test(u))) throw refused("invalid_input");
  const tier = i.min_tier || null;
  if (tier && !(TIERS as readonly string[]).includes(tier)) throw refused("invalid_input");
  const tpl = i.brief_template || null;
  const startsAt = `${i.starts_on} 00:00 Asia/Karachi`;
  const endsAt = `${i.ends_on} 23:59:59 Asia/Karachi`;
  if (!p.id) {
    const [c] = await tx<{ id: string }[]>`
      insert into market.competitions (org_id, created_by, title, role, skills, brief, brief_template, starts_at, ends_at, team_size, eligible_universities, min_tier, prize, rubric)
      values (${p.orgId}, ${p.me}, ${title}, ${role}, ${JSON.stringify(skills)}::text::jsonb, ${brief}, ${tpl}, ${startsAt}::text::timestamptz, ${endsAt}::text::timestamptz, ${size},
              ${unis}::uuid[], ${tier}::market.ranking_tier, ${prize}, ${JSON.stringify(rubric)}::text::jsonb)
      returning id::text`;
    return c!.id;
  }
  const [c] = await tx<{ status: string }[]>`select status::text from market.competitions where id = ${p.id} and org_id = ${p.orgId} for update`;
  if (!c) throw refused("competition_not_found");
  if (!["draft", "rejected"].includes(c.status)) throw refused("only_a_draft_or_rejected_brief_can_be");
  await tx`
    update market.competitions
       set title = ${title}, role = ${role}, skills = ${JSON.stringify(skills)}::text::jsonb, brief = ${brief}, brief_template = ${tpl},
           starts_at = ${startsAt}::text::timestamptz, ends_at = ${endsAt}::text::timestamptz, team_size = ${size}, eligible_universities = ${unis}::uuid[],
           min_tier = ${tier}::market.ranking_tier, prize = ${prize}, rubric = ${JSON.stringify(rubric)}::text::jsonb, status = 'draft'
     where id = ${p.id}`;
  return p.id;
}

export async function submitCompetition(tx: Tx, orgId: string, id: string): Promise<void> {
  const [c] = await tx<{ status: string; soon: boolean }[]>`
    select status::text, starts_at <= now() + interval '1 day' as soon from market.competitions where id = ${id} and org_id = ${orgId} for update`;
  if (!c) throw refused("competition_not_found");
  if (!["draft", "rejected"].includes(c.status)) throw refused("this_brief_was_already_sent_for_review");
  if (c.soon) throw refused("start_at_least_two_days_from_now_so_a");
  const [other] = await tx`
    select 1 from market.competitions x where x.org_id = ${orgId} and x.id <> ${id} and x.status in ('in_review', 'approved', 'live', 'frozen', 'judged')
       and date_trunc('quarter', x.created_at) = date_trunc('quarter', now())`;
  if (other) throw refused("your_plan_includes_one_competition_per");
  await tx`update market.competitions set status = 'in_review' where id = ${id}`;
}

const TEAMS = (db: Db, competition: ReturnType<Db>) => db`coalesce((
  select jsonb_agg(jsonb_build_object(
           'id', t.id, 'name', t.name, 'repo_url', t.repo_url, 'submitted_at', t.submitted_at, 'frozen_sha', t.frozen_sha, 'frozen_note', t.frozen_note,
           'scores', t.scores, 'total', t.total, 'feedback', t.feedback, 'placement', t.placement,
           'members', (select coalesce(jsonb_agg('$name:' || m.student_id order by m.created_at), '[]'::jsonb)
                         from market.competition_team_members m where m.team_id = t.id and m.status = 'joined'))
         order by t.total desc nulls last, t.created_at)
    from market.competition_teams t where t.competition_id = ${competition}), '[]'::jsonb)`;

export async function competitionManage(db: Db, orgId: string, id: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('competition', to_jsonb(c) - 'created_by' - 'reviewed_by', 'teams', ${TEAMS(db, db`c.id`)}) as v
      from market.competitions c where c.id = ${id} and c.org_id = ${orgId}`;
  if (!r) throw refused("competition_not_found");
  return r.v;
}

export async function competitionsForOrg(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', c.id, 'title', c.title, 'status', c.status, 'starts_at', c.starts_at, 'ends_at', c.ends_at,
             'teams', (select count(*) from market.competition_teams t where t.competition_id = c.id), 'review_note', c.review_note) order by c.created_at desc), '[]'::jsonb) as v
      from market.competitions c where c.org_id = ${orgId}`;
  return { entitled: await entitled(db, orgId, "competitions.create"), items: r!.v };
}

interface Comp {
  id: string;
  title: string;
  status: string;
  ended: boolean;
  team_size: number;
  eligible_universities: string[];
  min_tier: string | null;
  org_id: string | null;
  university_id: string | null;
  host_type: string;
  skills: { skill: string }[];
  rubric: { criterion: string; weight: number | string }[];
}
export async function comp(db: Db, id: string, lock = false): Promise<Comp | undefined> {
  const q = db`
    select id::text, title, status::text, ends_at <= now() as ended, team_size, eligible_universities::text[], min_tier::text, org_id::text,
           university_id::text, host_type, skills, rubric from market.competitions where id = ${id}`;
  const [c] = lock ? await db<Comp[]>`${q} for update` : await db<Comp[]>`${q}`;
  return c;
}

/** A student's facts for entering (cv_eligible, university, tier), read by the handler from people, identity and ranking. */
export interface Entrant {
  eligible: boolean;
  universityId: string | null;
  tier: string | null;
}
const below = (tier: string | null, min: string | null) =>
  Boolean(min && TIERS.indexOf((tier ?? "raw") as (typeof TIERS)[number]) < TIERS.indexOf(min as (typeof TIERS)[number]));

/** `competition_public(id)`. */
export async function competitionPublic(db: Db, me: string, id: string, e: Entrant): Promise<Row> {
  const c = await comp(db, id);
  if (!c || !["approved", "live", "frozen", "judged"].includes(c.status) || (c.eligible_universities.length > 0 && !c.eligible_universities.includes(e.universityId ?? "")))
    throw refused("competition_not_found");
  const unmet = below(e.tier, c.min_tier) ? [`${c.min_tier![0]!.toUpperCase()}${c.min_tier!.slice(1)} tier`] : [];
  const [r] = await db<{ v: Row }[]>`
    with mine as (select team_id from market.competition_team_members where competition_id = ${id} and student_id = ${me})
    select jsonb_build_object(
      'id', c.id, 'title', c.title, 'role', c.role, 'brief', c.brief, 'status', c.status, 'prize', c.prize,
      'starts_at', c.starts_at, 'ends_at', c.ends_at, 'team_size', c.team_size, 'min_tier', c.min_tier, 'rubric', c.rubric,
      'eligible', ${unmet.length === 0}::boolean, 'unmet', ${JSON.stringify(unmet)}::text::jsonb,
      'skills', (select coalesce(jsonb_agg(coalesce(s.name, e ->> 'skill')), '[]'::jsonb) from jsonb_array_elements(c.skills) e left join market.skills s on s.id = e ->> 'skill'),
      'org', (select jsonb_build_object('name', o.name, 'slug', o.slug) from market.organizations o where o.id = c.org_id),
      'team', (select jsonb_build_object(
                 'id', t.id, 'name', t.name, 'is_lead', t.lead_id = ${me}, 'repo_url', t.repo_url, 'submitted_at', t.submitted_at, 'frozen_sha', t.frozen_sha,
                 'total', case when c.status = 'judged' then t.total end, 'placement', case when c.status = 'judged' then t.placement end,
                 'feedback', case when c.status = 'judged' then t.feedback end,
                 'my_status', (select m.status from market.competition_team_members m where m.team_id = t.id and m.student_id = ${me}),
                 'members', (select coalesce(jsonb_agg(jsonb_build_object('name', '$name:' || m.student_id, 'status', m.status) order by m.created_at), '[]'::jsonb)
                               from market.competition_team_members m where m.team_id = t.id))
                 from market.competition_teams t where t.id = (select team_id from mine))) as v
      from market.competitions c where c.id = ${id}`;
  return r!.v;
}

/** `create_team(competition, name)`. */
export async function createTeam(tx: Tx, p: { me: string; competitionId: string; name: string; e: Entrant }): Promise<string> {
  const c = await comp(tx, p.competitionId, true);
  if (!c || !["approved", "live"].includes(c.status) || c.ended) throw refused("registration_isn_t_open");
  if (!p.e.eligible) throw refused("only_students_with_a_finished_profile_2");
  if (c.eligible_universities.length > 0 && !c.eligible_universities.includes(p.e.universityId ?? "")) throw refused("this_competition_isn_t_open_to_your");
  if (below(p.e.tier, c.min_tier)) throw refusedWith("you_need_tier_to_enter", `${c.min_tier![0]!.toUpperCase()}${c.min_tier!.slice(1)}`);
  const name = p.name.trim();
  if (len(name) < 2 || len(name) > 60) throw refused("name_your_team_2_to_60_characters");
  const [already] = await tx`select 1 from market.competition_team_members where competition_id = ${p.competitionId} and student_id = ${p.me}`;
  if (already) throw refused("you_re_already_in_a_team_for_this");
  try {
    return await tx.savepoint(async (sp) => {
      const [t] = await sp<{ id: string }[]>`insert into market.competition_teams (competition_id, name, lead_id) values (${p.competitionId}, ${name}, ${p.me}) returning id::text`;
      await sp`insert into market.competition_team_members (team_id, competition_id, student_id, status) values (${t!.id}, ${p.competitionId}, ${p.me}, 'joined')`;
      return t!.id;
    });
  } catch (err) {
    if ((err as { code?: string }).code === "23505") throw refused("that_team_name_is_taken_in_this");
    throw err;
  }
}

/** `invite_team_member(team, username)`. `other` is people's answer for the username (a student, onboarded, not blocked). */
export async function inviteTeamMember(tx: Tx, p: { me: string; teamId: string; other: string | null }): Promise<void> {
  const [t] = await tx<{ competition_id: string }[]>`select competition_id::text from market.competition_teams where id = ${p.teamId} and lead_id = ${p.me}`;
  if (!t) throw refused("team_not_found");
  const c = (await comp(tx, t.competition_id))!;
  if (!["approved", "live"].includes(c.status) || c.ended) throw refused("registration_is_closed");
  if (!p.other || p.other === p.me) throw refused("no_student_has_that_username");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.competition_team_members where team_id = ${p.teamId}`;
  if (n!.n >= c.team_size) throw refusedWith("this_team_is_full_up_to_people", c.team_size);
  const [dup] = await tx`select 1 from market.competition_team_members where competition_id = ${c.id} and student_id = ${p.other}`;
  if (dup) throw refused("that_student_is_already_in_a_team");
  await tx`insert into market.competition_team_members (team_id, competition_id, student_id) values (${p.teamId}, ${c.id}, ${p.other})`;
  await publish(tx, [notice({ user: p.other, actor: p.me, type: "team_invite", entityType: "competition", entityId: c.id, data: { team_id: p.teamId } })]);
}

export async function respondTeamInvite(tx: Tx, me: string, teamId: string, accept: boolean): Promise<void> {
  const r = accept
    ? await tx`update market.competition_team_members set status = 'joined' where team_id = ${teamId} and student_id = ${me} and status = 'invited'`
    : await tx`delete from market.competition_team_members where team_id = ${teamId} and student_id = ${me} and status = 'invited'`;
  if (r.count === 0) throw refused("invite_not_found");
}

export async function submitRepo(tx: Tx, me: string, teamId: string, url: string): Promise<void> {
  const u = url.trim().replace(/(\.git|\/)$/, "");
  const [c] = await tx<{ status: string; ended: boolean }[]>`
    select c.status::text, c.ends_at <= now() as ended from market.competitions c join market.competition_teams t on t.competition_id = c.id
     where t.id = ${teamId} and t.lead_id = ${me}`;
  if (!c) throw refused("team_not_found");
  if (c.status !== "live" || c.ended) throw refused("submissions_are_frozen");
  if (!/^https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(u)) throw refused("paste_the_repository_address_like_https");
  await tx`update market.competition_teams set repo_url = ${u}, submitted_at = now() where id = ${teamId}`;
}

/** The rubric total: each criterion 0 to 10, weighted (weights add up to 100), rounded to two places. */
export function rubricTotal(rubric: Comp["rubric"], scores: Record<string, unknown>): number {
  let total = 0;
  for (const e of rubric) {
    const raw = scores[e.criterion];
    const v = typeof raw === "number" ? raw : typeof raw === "string" && raw.trim() !== "" && !Number.isNaN(Number(raw)) ? Number(raw) : null;
    if (v === null || v < 0 || v > 10) throw refused("score_every_criterion_from_0_to_10");
    total += (v * Number(e.weight)) / 10;
  }
  return Math.round(total * 100) / 100;
}

/** `score_team(team, scores, feedback)` (the organisation's competitions). */
export async function scoreTeam(tx: Tx, p: { orgId: string; teamId: string; scores: Record<string, unknown>; feedback: string }): Promise<void> {
  const [t] = await tx<{ competition_id: string; repo_url: string | null }[]>`select competition_id::text, repo_url from market.competition_teams where id = ${p.teamId}`;
  const c = t ? await comp(tx, t.competition_id) : undefined;
  if (!t || !c || c.org_id !== p.orgId) throw refused("entry_not_found");
  if (c.status !== "frozen") throw refused("entries_can_be_scored_after_the_deadline_2");
  if (!t.repo_url) throw refused("this_team_didn_t_submit_a_repository");
  const total = rubricTotal(c.rubric, p.scores);
  const fb = Array.from(p.feedback.trim()).slice(0, 2000).join("") || null;
  await tx`update market.competition_teams set scores = ${JSON.stringify(p.scores)}::text::jsonb, total = ${total}, feedback = ${fb} where id = ${p.teamId}`;
}

/**
 * Placements by total (rank, ties share), awards for every member of a scored team (winner for first place), the
 * result notices, and competition.awarded so work records the awards and recomputes levels. Shared by
 * finish_competition and finish_hackathon.
 */
export async function placeAndAward(tx: Tx, c: Comp): Promise<string | null> {
  await tx`
    update market.competition_teams t set placement = r.rank
      from (select id, rank() over (order by total desc) as rank from market.competition_teams where competition_id = ${c.id} and total is not null) r
     where t.id = r.id`;
  const [w] = await tx<{ id: string }[]>`select id::text from market.competition_teams where competition_id = ${c.id} and placement = 1 order by created_at limit 1`;
  const winner = w?.id ?? null;
  const members = await tx<{ student_id: string; team_id: string }[]>`
    select tm.student_id::text, t.id::text as team_id from market.competition_team_members tm join market.competition_teams t on t.id = tm.team_id
     where tm.competition_id = ${c.id} and tm.status = 'joined' and t.total is not null`;
  const skills = c.skills.map((s) => s.skill);
  const events: NewEvent[] = [];
  for (const m of members) {
    const kind = m.team_id === winner ? "winner" : "participant";
    if (skills.length)
      await tx`
        insert into market.competition_awards (student_id, competition_id, skill_id, kind)
        select ${m.student_id}, ${c.id}, s, ${kind} from unnest(${skills}::text[]) s
        on conflict (student_id, competition_id, skill_id) do update set kind = excluded.kind`;
    events.push(
      { type: "competition.awarded", subjects: [m.student_id], payload: { competition_id: c.id, student_id: m.student_id, kind, skill_ids: skills } },
      notice({ user: m.student_id, actor: null, type: "competition_result", entityType: "competition", entityId: c.id, data: { winner: m.team_id === winner } }),
    );
  }
  await publish(tx, events);
  return winner;
}

export async function finishCompetition(tx: Tx, orgId: string, id: string): Promise<void> {
  const c = await comp(tx, id, true);
  if (!c || c.org_id !== orgId) throw refused("competition_not_found");
  if (c.status !== "frozen") throw refused("finish_a_competition_after_its_deadline");
  const [open] = await tx`select 1 from market.competition_teams t where t.competition_id = ${id} and t.repo_url is not null and t.total is null`;
  if (open) throw refused("score_every_submitted_entry_first");
  const winner = await placeAndAward(tx, c);
  await tx`update market.competitions set status = 'judged', winner_team_id = ${winner} where id = ${id}`;
}

// ---------------------------------------------------------------------------
// Staff review (accounts or super admin with two-factor; audited)
// ---------------------------------------------------------------------------
export async function opsCompetitions(db: Db, status: string): Promise<Row[]> {
  if (!["draft", "in_review", "rejected", "approved", "live", "frozen", "judged"].includes(status)) throw refused("invalid_input");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', c.id, 'title', c.title, 'org', o.name, 'role', c.role, 'prize', c.prize, 'starts_at', c.starts_at, 'ends_at', c.ends_at,
             'status', c.status, 'brief', c.brief, 'rubric', c.rubric, 'skills', c.skills) order by c.created_at), '[]'::jsonb) as v
      from market.competitions c join market.organizations o on o.id = c.org_id where c.status::text = ${status}`;
  return r!.v;
}

export async function reviewCompetition(tx: Tx, p: { me: string; id: string; approve: boolean; reason: string }): Promise<void> {
  const [c] = await tx<{ status: string; org_id: string | null }[]>`select status::text, org_id::text from market.competitions where id = ${p.id} for update`;
  if (!c || c.status !== "in_review") throw refused("brief_not_found_or_not_waiting_for");
  const reason = p.reason.trim();
  if (!p.approve && len(reason) < 3) throw refused("tell_the_organisation_why_for_example");
  const to = p.approve ? "approved" : "rejected";
  await tx`update market.competitions set status = ${to}, review_note = ${reason || null}, reviewed_by = ${p.me}, reviewed_at = now() where id = ${p.id}`;
  await audit(tx, {
    staffId: p.me,
    action: p.approve ? "competition.approve" : "competition.reject",
    targetType: "competition",
    targetId: p.id,
    reason: reason || "approved brief",
    before: { status: "in_review" },
    after: { status: to },
  });
  const members = await tx<{ user_id: string }[]>`
    select user_id::text from market.org_members where org_id = ${c.org_id} and status = 'active' and role in ('admin', 'recruiter')`;
  await publish(tx, members.map((m) => notice({ user: m.user_id, actor: null, type: "competition_decided", entityType: "competition", entityId: p.id, data: { approved: p.approve } })));
}

// ---------------------------------------------------------------------------
// Jobs: competitions-tick (every 10 minutes) and competition-freeze (every 5 minutes)
// ---------------------------------------------------------------------------
export async function competitionsTick(tx: Tx): Promise<number> {
  const a = await tx`update market.competitions set status = 'live' where status = 'approved' and starts_at <= now()`;
  const b = await tx`update market.competitions set status = 'frozen' where status = 'live' and ends_at <= now()`;
  return a.count + b.count;
}

const REPO = /^https:\/\/github\.com\/([A-Za-z0-9_.-]+)\/([A-Za-z0-9_.-]+)$/;

/** `runCompetitionFreeze`: each submitted repository's latest commit where GitHub answers without a token. */
export async function freezeRepos(tx: Tx, out: { fetch: typeof fetch; token?: string }): Promise<{ recorded: number; unreadable: number; retry: number }> {
  const rows = await tx<{ team_id: string; repo_url: string }[]>`
    select t.id::text as team_id, t.repo_url from market.competition_teams t join market.competitions c on c.id = t.competition_id
     where c.status in ('frozen', 'judged') and t.repo_url is not null and t.frozen_checked_at is null order by c.ends_at limit 50`;
  const result = { recorded: 0, unreadable: 0, retry: 0 };
  const record = (team: string, sha: string | null, note: string) => tx`
    update market.competition_teams set frozen_sha = ${sha && /^[0-9a-f]{40}$/.test(sha) ? sha : null}, frozen_checked_at = now(), frozen_note = ${note.slice(0, 200)}
     where id = ${team} and frozen_checked_at is null`;
  for (const row of rows) {
    const m = REPO.exec(row.repo_url);
    if (!m) {
      await record(row.team_id, null, "not a GitHub repository address");
      result.unreadable++;
      continue;
    }
    try {
      const res = await out.fetch(`https://api.github.com/repos/${m[1]}/${m[2]}/commits?per_page=1`, {
        signal: AbortSignal.timeout(8000),
        headers: { accept: "application/vnd.github+json", "user-agent": "SkilientCompetitionFreeze/1.0", ...(out.token ? { authorization: `Bearer ${out.token}` } : {}) },
      });
      if (res.status === 200) {
        const body = (await res.json()) as { sha?: string }[];
        const sha = typeof body[0]?.sha === "string" ? body[0].sha : null;
        await record(row.team_id, sha, sha ? "ok" : "repository has no commits");
        if (sha) result.recorded++;
        else result.unreadable++;
      } else if ([404, 403, 451, 409].includes(res.status)) {
        const text = res.status === 403 ? await res.text().catch(() => "") : "";
        if (res.status === 403 && /rate limit/i.test(text)) result.retry++;
        else {
          await record(row.team_id, null, "repository not readable (private or missing)");
          result.unreadable++;
        }
      } else result.retry++;
    } catch {
      result.retry++;
    }
  }
  return result;
}
