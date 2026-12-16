import { refused } from "../refusals";
import { limit, limitOf, publish, uniAudit, type Db, type Row, type Tx, periodOf } from "./db";
import { notice } from "./notices";
import type { Seat } from "./uni";

/**
 * Job fairs (invites, booths, the queue under the per-booth lock, interview slots, the report). Ported from
 * 20261020000000_uni_fairs.sql. The DM a booth opens is messaging's (OpenContactThread, labelled with the
 * organisation). University hackathons and judging retired in December 2026 (part 3.5).
 */

const len = (s: string) => Array.from(s).length;

/** `suppress_groups(groups)`: counts under 5 hidden; if exactly one is, the next smallest too. */
export function suppressGroups(groups: { label: string; count: number }[]): { label: string; count: number | null }[] {
  const hidden = groups.filter((g) => g.count < 5).length;
  let next: string | null = null;
  if (hidden === 1) next = [...groups].filter((g) => g.count >= 5).sort((a, b) => a.count - b.count || (a.label < b.label ? -1 : a.label > b.label ? 1 : 0))[0]?.label ?? null;
  return [...groups]
    .sort((a, b) => (a.label < b.label ? -1 : a.label > b.label ? 1 : 0))
    .map((g) => ({ ...g, count: g.count < 5 || g.label === next ? null : g.count }));
}

/** The start of the university's licence year for a counted feature (billing's published period; a year back without one). */
async function licenceStart(db: Db, universityId: string, key: "uni.job_fairs"): Promise<Date> {
  const [r] = await db<{ at: Date }[]>`select now() - interval '1 year' as at`;
  return periodOf(db, universityId, key, r!.at);
}

// ---------------------------------------------------------------------------
// Fairs (owner, admin or career)
// ---------------------------------------------------------------------------
export async function saveFair(tx: Tx, seat: Seat, id: string | null, p: { title?: string; description?: string; starts_at?: string; ends_at?: string }): Promise<string> {
  const s = p.starts_at ? Date.parse(p.starts_at) : NaN;
  const e = p.ends_at ? Date.parse(p.ends_at) : NaN;
  if ((p.starts_at && Number.isNaN(s)) || (p.ends_at && Number.isNaN(e))) throw refused("check_the_dates");
  if (Number.isNaN(s) || Number.isNaN(e) || e <= s || e > s + 7 * 86_400_000) throw refused("a_fair_ends_after_it_starts_and_lasts_up");
  const title = (p.title ?? "").trim();
  if (len(title) < 3 || len(title) > 120) throw refused("fair_titles_are_3_to_120_characters");
  const desc = (p.description ?? "").trim() || null;
  let out: string;
  if (!id) {
    await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-fairs:${seat.university_id}`}, 0))`;
    const since = await licenceStart(tx, seat.university_id, "uni.job_fairs");
    const [n] = await tx<{ n: number }[]>`
      select count(*)::int as n from market.job_fairs where university_id = ${seat.university_id} and status <> 'cancelled' and created_at >= ${since}`;
    if (n!.n >= ((await limitOf(tx, seat.university_id, "uni.job_fairs")) ?? 0)) throw refused("your_university_s_plan_has_no_job_fairs");
    const [f] = await tx<{ id: string }[]>`
      insert into market.job_fairs (university_id, title, description, starts_at, ends_at, created_by)
      values (${seat.university_id}, ${title}, ${desc}, ${new Date(s)}, ${new Date(e)}, ${seat.user_id}) returning id::text`;
    out = f!.id;
  } else {
    const [f] = await tx<{ id: string }[]>`
      update market.job_fairs set title = ${title}, description = ${desc}, starts_at = ${new Date(s)}, ends_at = ${new Date(e)}
       where id = ${id} and university_id = ${seat.university_id} and status <> 'cancelled' and ends_at > now() returning id::text`;
    if (!f) throw refused("fair_not_found");
    out = f.id;
  }
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "fair.save", targetType: "job_fair", targetId: out, detail: { title } });
  return out;
}

export async function setFairStatus(tx: Tx, seat: Seat, id: string, action: string): Promise<void> {
  let r;
  if (action === "publish") r = await tx`update market.job_fairs set status = 'published' where id = ${id} and university_id = ${seat.university_id} and status = 'draft'`;
  else if (action === "cancel") r = await tx`update market.job_fairs set status = 'cancelled' where id = ${id} and university_id = ${seat.university_id} and status <> 'cancelled'`;
  else throw refused("unknown_action");
  if (r.count === 0) throw refused("fair_not_found");
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: `fair.${action}`, targetType: "job_fair", targetId: id });
}

/** `invite_fair_company(fair, email, token_hash)`. `recruiterDomain`: neither webmail nor a university's (identity, people). */
export async function inviteCompany(tx: Tx, seat: Seat, p: { fairId: string; email: string; tokenHash: string; recruiterDomain: boolean }): Promise<string> {
  const [f] = await tx`select 1 from market.job_fairs where id = ${p.fairId} and university_id = ${seat.university_id} and status <> 'cancelled' and ends_at > now()`;
  if (!f) throw refused("fair_not_found");
  const email = p.email.trim().toLowerCase();
  if (!/^[^@\s]+@[^@\s]+$/.test(email) || email.length > 254) throw refused("enter_a_valid_email_address");
  if (!p.recruiterDomain) throw refused("invite_a_company_email_not_a_webmail_or");
  if (!/^[0-9a-f]{64}$/.test(p.tokenHash)) throw refused("invalid_invite");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.job_fair_invites where fair_id = ${p.fairId}`;
  if (n!.n >= 200) throw refused("up_to_200_invites_a_fair");
  await limit(tx, `fair_invite:${seat.user_id}`, 100, 86_400);
  const [i] = await tx<{ id: string }[]>`insert into market.job_fair_invites (fair_id, email, token_hash, invited_by) values (${p.fairId}, ${email}, ${p.tokenHash}, ${seat.user_id}) returning id::text`;
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "fair.invite", targetType: "job_fair", targetId: p.fairId, detail: { email } });
  return i!.id;
}

/** `accept_fair_invite(token_hash)` by an organisation admin (verification not required). */
export async function acceptFairInvite(tx: Tx, orgId: string, tokenHash: string): Promise<string> {
  const [i] = await tx<{ id: string; fair_id: string; email: string; dead: boolean }[]>`
    select id::text, fair_id::text, email, (revoked_at is not null or accepted_at is not null) as dead from market.job_fair_invites where token_hash = ${tokenHash} for update`;
  if (!i || i.dead) throw refused("invite_not_found");
  const [o] = await tx<{ domain: string }[]>`select domain from market.organizations where id = ${orgId}`;
  if (i.email.split("@").pop()?.toLowerCase() !== o!.domain) throw refused("this_invite_is_for_another_company");
  const [b] = await tx<{ id: string }[]>`
    insert into market.job_fair_booths (fair_id, org_id) values (${i.fair_id}, ${orgId}) on conflict (fair_id, org_id) do update set org_id = excluded.org_id returning id::text`;
  await tx`update market.job_fair_invites set accepted_at = now(), accepted_org_id = ${orgId} where id = ${i.id}`;
  return b!.id;
}

export async function fairInvitePreview(db: Db, tokenHash: string): Promise<Row | null> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object('fair', f.title, 'university', '$university:' || f.university_id, 'starts_at', f.starts_at, 'ends_at', f.ends_at, 'email', i.email) as v
      from market.job_fair_invites i join market.job_fairs f on f.id = i.fair_id
     where i.token_hash = ${tokenHash} and i.revoked_at is null and i.accepted_at is null and f.status <> 'cancelled' and f.ends_at > now()`;
  return r?.v ?? null;
}

/** `is_booth_member(booth)`: two-factor and an active seat in the booth's organisation. */
export async function boothMember(db: Db, me: string | null, aal: string | null, boothId: string): Promise<boolean> {
  if (!me || aal !== "aal2") return false;
  const [r] = await db`select 1 from market.job_fair_booths b join market.org_members m on m.org_id = b.org_id where b.id = ${boothId} and m.user_id = ${me} and m.status = 'active'`;
  return Boolean(r);
}

export async function saveBooth(tx: Tx, boothId: string, roles: string[], about: string): Promise<void> {
  const r = roles.map((x) => x.trim()).filter((x) => len(x) >= 2 && len(x) <= 80);
  if (r.length > 10 || len(about) > 1000) throw refused("up_to_10_roles_and_1_000_characters");
  await tx`update market.job_fair_booths set roles = ${r}::text[], about = ${about.trim() || null} where id = ${boothId}`;
}

export async function addSlots(tx: Tx, boothId: string, starts: string, count: number, minutes: number): Promise<number> {
  const [f] = await tx<{ starts_at: Date; ends_at: Date }[]>`select x.starts_at, x.ends_at from market.job_fairs x join market.job_fair_booths b on b.fair_id = x.id where b.id = ${boothId}`;
  if (count < 1 || count > 40 || minutes < 15 || minutes > 60) throw refused("add_1_to_40_slots_of_15_to_60_minutes");
  const s = Date.parse(starts);
  if (Number.isNaN(s) || s < f!.starts_at.getTime() || s + count * minutes * 60_000 > f!.ends_at.getTime()) throw refused("slots_fall_inside_the_fair_s_dates");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.job_fair_slots where booth_id = ${boothId}`;
  if (n!.n + count > 200) throw refused("up_to_200_slots_a_booth");
  await tx`
    insert into market.job_fair_slots (booth_id, starts_at, ends_at)
    select ${boothId}, ${new Date(s)}::timestamptz + make_interval(mins => i * ${minutes}), ${new Date(s)}::timestamptz + make_interval(mins => (i + 1) * ${minutes})
      from generate_series(0, ${count - 1}) i`;
  return count;
}

export async function leaveBooth(tx: Tx, me: string, boothId: string): Promise<void> {
  await tx`update market.job_fair_queue set status = 'left', ended_at = coalesce(ended_at, now()) where booth_id = ${boothId} and student_id = ${me} and status <> 'left'`;
  await tx`update market.job_fair_slots set student_id = null, booked_at = null where booth_id = ${boothId} and student_id = ${me} and held_at is null`;
}

export async function myBooths(db: Db, orgId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('fair_id', f.id, 'booth_id', b.id, 'title', f.title, 'university', '$university:' || f.university_id,
             'starts_at', f.starts_at, 'ends_at', f.ends_at, 'status', f.status) order by f.starts_at desc), '[]'::jsonb) as v
      from market.job_fair_booths b join market.job_fairs f on f.id = b.fair_id where b.org_id = ${orgId}`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// Students: eligibility, the queue, slots
// ---------------------------------------------------------------------------

/**
 * `fair_eligible(fair, user)`: a student of the fair's university, active or a graduate. The stack also required a
 * graduate to have graduated within 12 months; people's copy carries no graduation date (decisions.md 2026-12-01).
 */
const eligible = (db: Db, fair: ReturnType<Db>, user: string) => db`exists (
  select 1 from market.job_fairs f join market.members p on p.user_id = ${user}
   where f.id = ${fair} and p.university_id = f.university_id and p.role = 'student' and p.status in ('active', 'graduate'))`;

/** `join_fair_queue(booth)`: the student's lock (three queues at most), then the booth's row lock for the position. */
export async function joinQueue(tx: Tx, me: string, boothId: string): Promise<number> {
  await tx`select pg_advisory_xact_lock(hashtextextended(${`fair-student:${me}`}, 0))`;
  const [b] = await tx<{ fair_id: string; org_id: string; next_position: number }[]>`
    select fair_id::text, org_id::text, next_position from market.job_fair_booths where id = ${boothId} for update`;
  if (!b) throw refused("booth_not_found");
  const [ok] = await tx<{ eligible: boolean; verified: boolean; live: boolean }[]>`
    select ${eligible(tx, tx`${b.fair_id}::uuid`, me)} as eligible,
           exists (select 1 from market.organizations o where o.id = ${b.org_id} and o.status = 'verified') as verified,
           (select f.status = 'published' and now() between f.starts_at and f.ends_at from market.job_fairs f where f.id = ${b.fair_id}) as live`;
  if (!ok!.eligible || !ok!.verified) throw refused("booth_not_found");
  if (!ok!.live) throw refused("queues_open_while_the_fair_is_live");
  const [already] = await tx`select 1 from market.job_fair_queue where booth_id = ${boothId} and student_id = ${me} and status in ('waiting', 'called', 'talking')`;
  if (already) throw refused("you_re_already_in_this_queue");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.job_fair_queue where student_id = ${me} and status in ('waiting', 'called', 'talking')`;
  if (n!.n >= 3) throw refused("you_can_wait_in_up_to_3_queues_at_once");
  await tx`update market.job_fair_booths set next_position = next_position + 1 where id = ${boothId}`;
  await tx`insert into market.job_fair_queue (booth_id, student_id, position) values (${boothId}, ${me}, ${b.next_position})`;
  return b.next_position;
}

/** A student on a booth's screen: name, department and tier as placeholders, skills at L2+ (`$skills2`). */
const studentCard = (db: Db, s: ReturnType<Db>) => db`jsonb_build_object('name', '$name:' || ${s}, 'department', '$department:' || ${s},
  'batch', (select graduation_year from market.members where user_id = ${s}), 'tier', '$tier:' || ${s}, 'skills', '$skills2:' || ${s})`;

export async function boothQueue(tx: Tx, boothId: string): Promise<Row> {
  const [f] = await tx<{ over: boolean }[]>`
    select now() > x.ends_at + interval '14 days' as over from market.job_fairs x join market.job_fair_booths b on b.fair_id = x.id where b.id = ${boothId}`;
  if (f!.over) throw refused("fair_access_ended_14_days_after_the_fair");
  await tx`update market.job_fair_queue set status = 'skipped', ended_at = now() where booth_id = ${boothId} and status = 'called' and called_at <= now() - interval '5 minutes'`;
  const [r] = await tx<{ v: Row }[]>`
    select jsonb_build_object(
      'booth', (select jsonb_build_object('id', b.id, 'roles', to_jsonb(b.roles), 'about', b.about) from market.job_fair_booths b where b.id = ${boothId}),
      'queue', coalesce((select jsonb_agg(jsonb_build_object('id', q.id, 'position', q.position, 'status', q.status, 'joined_at', q.joined_at, 'called_at', q.called_at,
                                                             'thread_id', q.thread_id, 'student', ${studentCard(tx, tx`q.student_id`)}) order by q.position)
                           from market.job_fair_queue q where q.booth_id = ${boothId} and q.status <> 'left'), '[]'::jsonb),
      'slots', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'starts_at', s.starts_at, 'ends_at', s.ends_at, 'held', s.held_at is not null,
                                                             'student', case when s.student_id is not null then ${studentCard(tx, tx`s.student_id`)} end) order by s.starts_at)
                           from market.job_fair_slots s where s.booth_id = ${boothId} and s.cancelled_at is null), '[]'::jsonb)) as v`;
  return r!.v;
}

/** The next waiting student, under the booth's row lock (`fair_call_next`'s first half; messaging opens the DM). */
export async function nextInQueue(tx: Tx, boothId: string): Promise<{ queueId: string; studentId: string; orgId: string; fairId: string }> {
  const [b] = await tx<{ org_id: string; fair_id: string; live: boolean; verified: boolean }[]>`
    select b.org_id::text, b.fair_id::text, (f.status = 'published' and now() between f.starts_at and f.ends_at) as live,
           exists (select 1 from market.organizations o where o.id = b.org_id and o.status = 'verified') as verified
      from market.job_fair_booths b join market.job_fairs f on f.id = b.fair_id where b.id = ${boothId} for update of b`;
  if (!b!.live) throw refused("call_students_while_the_fair_is_live");
  if (!b!.verified) throw refused("your_organisation_isn_t_verified_yet");
  await tx`update market.job_fair_queue set status = 'skipped', ended_at = now() where booth_id = ${boothId} and status = 'called' and called_at <= now() - interval '5 minutes'`;
  const [q] = await tx<{ id: string; student_id: string }[]>`
    select id::text, student_id::text from market.job_fair_queue where booth_id = ${boothId} and status = 'waiting' order by position limit 1 for update`;
  if (!q) throw refused("nobody_is_waiting");
  return { queueId: q.id, studentId: q.student_id, orgId: b!.org_id, fairId: b!.fair_id };
}

export async function called(tx: Tx, n: { queueId: string; studentId: string; fairId: string }, threadId: string): Promise<void> {
  await tx`update market.job_fair_queue set status = 'called', called_at = now(), thread_id = ${threadId} where id = ${n.queueId}`;
  await publish(tx, [notice({ user: n.studentId, actor: null, type: "fair_called", entityType: "job_fair", entityId: n.fairId, data: { thread_id: threadId, queue_id: n.queueId } })]);
}

export async function answerCall(tx: Tx, me: string, queueId: string): Promise<string> {
  const [q] = await tx<{ thread_id: string | null }[]>`
    update market.job_fair_queue set status = 'talking' where id = ${queueId} and student_id = ${me} and status = 'called' and called_at > now() - interval '5 minutes'
    returning thread_id::text`;
  if (!q) throw refused("this_call_has_ended_join_the_queue_again");
  return q.thread_id ?? "";
}

/** `fair_mark(kind, id)`: a conversation done, or an interview held (booth members only). */
export async function mark(tx: Tx, me: string, kind: string, id: string): Promise<void> {
  const member = (booth: ReturnType<Tx>) => tx`exists (select 1 from market.job_fair_booths b join market.org_members m on m.org_id = b.org_id where b.id = ${booth} and m.user_id = ${me} and m.status = 'active')`;
  let r;
  if (kind === "done") r = await tx`update market.job_fair_queue q set status = 'done', ended_at = now() where q.id = ${id} and q.status in ('called', 'talking') and ${member(tx`q.booth_id`)}`;
  else if (kind === "held") r = await tx`update market.job_fair_slots s set held_at = now() where s.id = ${id} and s.student_id is not null and s.held_at is null and ${member(tx`s.booth_id`)}`;
  else throw refused("unknown_action");
  if (r.count === 0) throw refused("not_found");
}

export async function bookSlot(tx: Tx, me: string, slotId: string): Promise<void> {
  const [s] = await tx<{ booth_id: string; student_id: string | null; cancelled_at: Date | null; started: boolean; fair_id: string; published: boolean }[]>`
    select s.booth_id::text, s.student_id::text, s.cancelled_at, s.starts_at <= now() as started, f.id::text as fair_id, f.status = 'published' as published
      from market.job_fair_slots s join market.job_fair_booths b on b.id = s.booth_id join market.job_fairs f on f.id = b.fair_id where s.id = ${slotId} for update of s`;
  const [ok] = s ? await tx<{ e: boolean }[]>`select ${eligible(tx, tx`${s.fair_id}::uuid`, me)} as e` : [];
  if (!s || !ok?.e || !s.published) throw refused("slot_not_found");
  if (s.student_id || s.cancelled_at || s.started) throw refused("that_slot_is_taken_pick_another");
  const [mine] = await tx`select 1 from market.job_fair_slots where booth_id = ${s.booth_id} and student_id = ${me} and cancelled_at is null and held_at is null`;
  if (mine) throw refused("you_already_have_an_interview_slot_with");
  await tx`update market.job_fair_slots set student_id = ${me}, booked_at = now() where id = ${slotId}`;
}

/** `fair_view(fair)`: a student, a booth member or the university's career staff (`staff`). */
export async function fairView(db: Db, me: string, fairId: string, staffAt: readonly string[]): Promise<Row> {
  const [f] = await db<{ university_id: string; student: boolean; booth: string | null }[]>`
    select f.university_id::text, ${eligible(db, db`f.id`, me)} as student,
           (select b.id::text from market.job_fair_booths b join market.org_members m on m.org_id = b.org_id where b.fair_id = f.id and m.user_id = ${me} and m.status = 'active') as booth
      from market.job_fairs f where f.id = ${fairId} and f.status <> 'draft'`;
  if (!f || (!f.student && !f.booth && !staffAt.includes(f.university_id))) throw refused("fair_not_found");
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', f.id, 'title', f.title, 'description', f.description, 'starts_at', f.starts_at, 'ends_at', f.ends_at,
      'status', case when f.status = 'cancelled' then 'cancelled' when now() < f.starts_at then 'upcoming' when now() > f.ends_at then 'ended' else 'live' end,
      'university', '$university:' || f.university_id, 'viewer', ${f.booth ? "recruiter" : f.student ? "student" : "admin"}::text, 'my_booth', ${f.booth}::uuid,
      'booths', coalesce((select jsonb_agg(jsonb_build_object(
                  'id', b.id, 'company', o.name, 'company_slug', o.slug, 'roles', to_jsonb(b.roles), 'about', b.about,
                  'waiting', (select count(*) from market.job_fair_queue q where q.booth_id = b.id and q.status = 'waiting'),
                  'open_slots', (select count(*) from market.job_fair_slots s where s.booth_id = b.id and s.student_id is null and s.cancelled_at is null and s.starts_at > now()),
                  'my_queue', (select jsonb_build_object('id', q.id, 'status', q.status, 'position', q.position,
                                                         'ahead', (select count(*) from market.job_fair_queue q2 where q2.booth_id = b.id and q2.status = 'waiting' and q2.position < q.position),
                                                         'thread_id', q.thread_id)
                                 from market.job_fair_queue q where q.booth_id = b.id and q.student_id = ${me} and q.status in ('waiting', 'called', 'talking') limit 1),
                  'my_slot', (select jsonb_build_object('id', s.id, 'starts_at', s.starts_at, 'ends_at', s.ends_at)
                                from market.job_fair_slots s where s.booth_id = b.id and s.student_id = ${me} and s.cancelled_at is null limit 1),
                  'slots', case when ${f.student} then (select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'starts_at', s.starts_at, 'ends_at', s.ends_at) order by s.starts_at), '[]'::jsonb)
                                                         from market.job_fair_slots s where s.booth_id = b.id and s.student_id is null and s.cancelled_at is null and s.starts_at > now()) end)
                  order by o.name)
                  from market.job_fair_booths b join market.organizations o on o.id = b.org_id and o.status = 'verified' where b.fair_id = f.id), '[]'::jsonb)) as v
      from market.job_fairs f where f.id = ${fairId}`;
  return r!.v;
}

/** `uni_fair(id)`: invites, booths, the report (departments from people, suppressed under 5). */
export async function uniFair(db: Db, seat: Seat, id: string): Promise<{ doc: Row; attendees: string[] }> {
  const [r] = await db<{ v: Row; attendees: string[] }[]>`
    with f as (select * from market.job_fairs where id = ${id} and university_id = ${seat.university_id}),
    a as (select coalesce(array_agg(distinct x.student_id), '{}') as ids from (
            select q.student_id from market.job_fair_queue q join market.job_fair_booths b on b.id = q.booth_id where b.fair_id = ${id}
            union select s.student_id from market.job_fair_slots s join market.job_fair_booths b on b.id = s.booth_id where b.fair_id = ${id} and s.student_id is not null) x)
    select a.ids::text[] as attendees, jsonb_build_object(
      'fair', to_jsonb(f) - 'created_by',
      'invites', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'email', i.email, 'accepted', i.accepted_at is not null, 'company', o.name, 'verified', o.status = 'verified')
                                            order by i.created_at desc) from market.job_fair_invites i left join market.organizations o on o.id = i.accepted_org_id where i.fair_id = f.id), '[]'::jsonb),
      'booths', coalesce((select jsonb_agg(jsonb_build_object('company', o.name, 'verified', o.status = 'verified',
                            'waiting', (select count(*) from market.job_fair_queue q where q.booth_id = b.id and q.status = 'waiting'),
                            'conversations', (select count(*) from market.job_fair_queue q where q.booth_id = b.id and q.status in ('talking', 'done')),
                            'interviews_booked', (select count(*) from market.job_fair_slots s where s.booth_id = b.id and s.student_id is not null),
                            'interviews_held', (select count(*) from market.job_fair_slots s where s.booth_id = b.id and s.held_at is not null)) order by o.name)
                           from market.job_fair_booths b join market.organizations o on o.id = b.org_id where b.fair_id = f.id), '[]'::jsonb),
      'report', jsonb_build_object(
        'attendees', cardinality(a.ids),
        'conversations', (select count(*) from market.job_fair_queue q join market.job_fair_booths b on b.id = q.booth_id where b.fair_id = f.id and q.status in ('talking', 'done')),
        'interviews_held', (select count(*) from market.job_fair_slots s join market.job_fair_booths b on b.id = s.booth_id where b.fair_id = f.id and s.held_at is not null),
        'contacts', (select count(*) from market.contact_requests c where c.student_id = any(a.ids) and c.org_id in (select b.org_id from market.job_fair_booths b where b.fair_id = f.id)
                       and c.created_at between f.starts_at and f.ends_at + interval '90 days'),
        'hires', (select count(*) from market.hires h where h.student_id = any(a.ids) and h.org_id in (select b.org_id from market.job_fair_booths b where b.fair_id = f.id)
                    and h.hired_at between f.starts_at and f.ends_at + interval '90 days'))) as v
      from f, a`;
  if (!r) throw refused("fair_not_found");
  return { doc: r.v, attendees: r.attendees };
}

export async function uniFairs(db: Db, seat: Seat): Promise<Row> {
  const since = await licenceStart(db, seat.university_id, "uni.job_fairs");
  const [r] = await db<{ used: number; v: Row[] }[]>`
    select (select count(*)::int from market.job_fairs f where f.university_id = ${seat.university_id} and f.status <> 'cancelled' and f.created_at >= ${since}) as used,
           coalesce((select jsonb_agg(jsonb_build_object('id', f.id, 'title', f.title, 'status', f.status, 'starts_at', f.starts_at, 'ends_at', f.ends_at,
                                                          'booths', (select count(*) from market.job_fair_booths b where b.fair_id = f.id)) order by f.starts_at desc)
                       from market.job_fairs f where f.university_id = ${seat.university_id}), '[]'::jsonb) as v`;
  return { limit: await limitOf(db, seat.university_id, "uni.job_fairs"), used: r!.used, items: r!.v };
}
