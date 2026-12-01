import { createHmac } from "node:crypto";
import type { NewEvent } from "@skilient/platform";
import { refused } from "../refusals";
import { limit, publish, uniAudit, type Db, type Row, type Tx } from "./db";
import { moduleOn } from "./ecosphere";
import { notice } from "./notices";
import type { Seat } from "./uni";

/**
 * University communications: announcements (content holds the post, its meta and targets; market checks the seat,
 * the targets, the category and the daily limit, and tells the reached members), university hides (content hides,
 * trust opens the case; trust's case.resolved restores or removes), university events and registrations with
 * rotating HMAC check-in codes. Ported from 20261019000000_uni_comms.sql.
 */

const len = (s: string) => Array.from(s).length;

// ---------------------------------------------------------------------------
// Announcements
// ---------------------------------------------------------------------------
export interface AnnouncementInput {
  body?: string;
  category?: string;
  expires_days?: number | string;
  pin_days?: number | string;
  departments?: unknown;
  batches?: unknown;
}
export interface Announcement {
  body: string;
  category: string | null;
  days: number;
  pin: number;
  departments: string[];
  batches: number[];
}

/**
 * `uni_post_announcement(p)`'s checks. `departmentIds` are the university's departments (people). Returns the
 * announcement as content takes it.
 */
export async function checkAnnouncement(tx: Tx, seat: Seat, p: AnnouncementInput, departmentIds: readonly string[]): Promise<Announcement> {
  const int = (v: unknown, d: number) => {
    if (v === undefined || v === null || v === "") return d;
    const n = Number(v);
    if (!Number.isInteger(n)) throw refused("check_the_expiry_pin_and_targets");
    return n;
  };
  const days = int(p.expires_days, 30);
  const pin = int(p.pin_days, 0);
  const asList = (v: unknown) => (v === undefined || v === null ? [] : Array.isArray(v) ? v : (() => { throw refused("check_the_expiry_pin_and_targets"); })());
  const depts = [...new Set(asList(p.departments).map((x) => String(x)))];
  if (depts.some((d) => !/^[0-9a-f-]{36}$/.test(d))) throw refused("check_the_expiry_pin_and_targets");
  const batches = [...new Set(asList(p.batches).map((x) => int(x, 0)))];
  const body = (p.body ?? "").trim();
  const cat = (p.category ?? "").trim() || null;
  if (len(body) < 1 || len(body) > 2000) throw refused("announcements_are_1_to_2_000_characters");
  if (days < 1 || days > 90 || pin < 0 || pin > 7) throw refused("announcements_expire_within_90_days_and");
  if (depts.length > 30 || batches.length > 10 || batches.some((b) => b < 1980 || b > 2100)) throw refused("check_the_targets");
  if (depts.some((d) => !departmentIds.includes(d))) throw refused("pick_departments_from_your_university_s");
  if (seat.role === "coordinator" && (depts.length !== 1 || depts[0] !== seat.department_id)) throw refused("coordinators_announce_to_their_own");
  if (cat) {
    const [ok] = await tx`select 1 from market.ecosphere_config where university_id = ${seat.university_id} and ${cat} = any(announcement_categories)`;
    if (!ok) throw refused("pick_a_category_from_your_list_settings");
  }
  await tx`select pg_advisory_xact_lock(hashtextextended(${`uni-announce:${seat.university_id}`}, 0))`;
  const [n] = await tx<{ n: number }[]>`
    select count(*)::int as n from market.announcement_log
     where university_id = ${seat.university_id} and created_at >= (date_trunc('day', now() at time zone 'Asia/Karachi')) at time zone 'Asia/Karachi'`;
  if (n!.n >= 3) throw refused("your_university_has_posted_3");
  return { body, category: cat, days, pin, departments: depts, batches };
}

/**
 * After content posted it: the log, the audit, and one in-app notice per reached member (students in the targets;
 * faculty at the university when no department is named), sent as batches of at most 500 recipients.
 */
export async function announced(tx: Tx, seat: Seat, postId: string, a: Announcement): Promise<void> {
  await tx`insert into market.announcement_log (post_id, university_id, created_by) values (${postId}, ${seat.university_id}, ${seat.user_id})`;
  const reached = await tx<{ user_id: string }[]>`
    select v.user_id::text from market.members v
     where v.university_id = ${seat.university_id} and v.role in ('student', 'faculty') and v.status <> 'deleting' and v.user_id <> ${seat.user_id}
       and (cardinality(${a.departments}::uuid[]) = 0 or v.department_id = any(${a.departments}::uuid[]))
       and (cardinality(${a.batches}::int[]) = 0 or v.role = 'faculty' or v.graduation_year = any(${a.batches}::int[]))`;
  const events: NewEvent[] = [];
  for (let i = 0; i < reached.length; i += 500)
    events.push({
      type: "market.notice_batch",
      subjects: [],
      payload: { user_ids: reached.slice(i, i + 500).map((r) => r.user_id), actor_id: null, notice_type: "uni_announcement", entity_type: "post", entity_id: postId, data: { university_id: seat.university_id } },
    });
  await publish(tx, events);
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "announcement.post", targetType: "post", targetId: postId, detail: { departments: a.departments, batches: a.batches, pin_days: a.pin } });
}

/** `uni_end_announcement(post)`'s market half: a coordinator ends only their own. */
export async function checkEnd(db: Db, seat: Seat, postId: string): Promise<void> {
  const [r] = await db`select 1 from market.announcement_log where post_id = ${postId} and university_id = ${seat.university_id} and (${seat.role} <> 'coordinator' or created_by = ${seat.user_id})`;
  if (!r) throw refused("announcement_not_found");
}
export async function ended(tx: Tx, seat: Seat, postId: string): Promise<void> {
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "announcement.end", targetType: "post", targetId: postId });
}

export async function postedToday(db: Db, universityId: string): Promise<number> {
  const [n] = await db<{ n: number }[]>`
    select count(*)::int as n from market.announcement_log
     where university_id = ${universityId} and created_at >= (date_trunc('day', now() at time zone 'Asia/Karachi')) at time zone 'Asia/Karachi'`;
  return n!.n;
}

// ---------------------------------------------------------------------------
// University hides
// ---------------------------------------------------------------------------
/** What content says about a post or comment the university wants hidden (its UniversityHideTarget read). */
export interface HideTarget {
  inFeed: boolean;
  alreadyHidden: boolean;
  authorId: string | null;
  postId: string | null;
}

/** university_hide.changed for content (content hides or shows the post or comment). */
export const hideChanged = (targetType: string, targetId: string, hidden: boolean): NewEvent => ({
  type: "university_hide.changed",
  subjects: [],
  payload: { target_type: targetType, target_id: targetId, hidden },
});

/** `uni_hide(type, id, reason)`'s checks, before trust opens the case. */
export async function checkHide(tx: Tx, seat: Seat, type: string, reason: string, t: HideTarget | null): Promise<void> {
  if (len(reason.trim()) < 3 || len(reason.trim()) > 500) throw refused("give_a_reason_3_to_500_characters_the");
  if (type !== "post" && type !== "comment") throw refused("unknown_content");
  if (!t?.inFeed) throw refused(type === "post" ? "only_posts_in_your_university_feed_can" : "only_comments_in_your_university_feed");
  if (t.alreadyHidden) throw refused("already_hidden");
  await limit(tx, `uni_hide:${seat.university_id}`, 100, 86_400);
}

export async function recordHide(tx: Tx, p: { seat: Seat; type: string; id: string; reason: string; t: HideTarget; caseId: string | null }): Promise<string> {
  const [h] = await tx<{ id: string }[]>`
    insert into market.university_hides (university_id, target_type, target_id, author_id, hidden_by, reason, case_id)
    values (${p.seat.university_id}, ${p.type}, ${p.id}, ${p.t.authorId}, ${p.seat.user_id}, ${p.reason.trim()}, ${p.caseId}) returning id::text`;
  await uniAudit(tx, { universityId: p.seat.university_id, actorId: p.seat.user_id, action: "moderation.hide", targetType: p.type, targetId: p.id, detail: { reason: p.reason.trim() } });
  const events = [hideChanged(p.type, p.id, true)];
  if (p.t.authorId)
    events.push(notice({ user: p.t.authorId, actor: null, type: "content_hidden_by_university", entityType: p.type, entityId: p.id, data: { hide_id: h!.id, post_id: p.t.postId } }));
  await publish(tx, events);
  return h!.id;
}

/**
 * `university_hide_decided` (trigger on report_cases): trust's case.resolved. Dismissed or warned shows the content
 * again (content_restored); anything else marks the hide removed.
 */
export async function caseDecided(tx: Tx, p: { targetType: string; targetId: string; status: string; staffId: string | null; reason: string | null }): Promise<number> {
  const hides = await tx<{ id: string; author_id: string | null }[]>`
    select id::text, author_id::text from market.university_hides where target_type = ${p.targetType} and target_id = ${p.targetId} and status = 'hidden' for update`;
  const restore = p.status === "dismissed" || p.status === "warned";
  const events: NewEvent[] = [];
  for (const h of hides) {
    await tx`
      update market.university_hides set status = ${restore ? "restored" : "removed"}, decided_by = ${p.staffId}, decided_at = now(), decision_reason = ${p.reason}
       where id = ${h.id}`;
    if (restore) {
      events.push(hideChanged(p.targetType, p.targetId, false));
      if (h.author_id) events.push(notice({ user: h.author_id, actor: null, type: "content_restored", entityType: p.targetType, entityId: p.targetId }));
    }
  }
  await publish(tx, events);
  return hides.length;
}

export async function opsHides(db: Db, caseId: string | null): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', h.id, 'university', '$university:' || h.university_id, 'target_type', h.target_type, 'target_id', h.target_id,
             'reason', h.reason, 'status', h.status, 'hidden_by', case when h.hidden_by is not null then '$name:' || h.hidden_by end, 'case_id', h.case_id,
             'created_at', h.created_at, 'decided_at', h.decided_at, 'decision_reason', h.decision_reason) order by h.created_at desc), '[]'::jsonb) as v
      from (select * from market.university_hides where ${caseId}::uuid is null or case_id = ${caseId}::uuid order by created_at desc limit 200) h`;
  return r!.v;
}

/** `uni_moderation()`'s hides (the cases list is trust's, read by the handler). */
export async function hidesFor(db: Db, universityId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', h.id, 'target_type', h.target_type, 'target_id', h.target_id, 'reason', h.reason, 'status', h.status,
             'hidden_by', case when h.hidden_by is not null then '$name:' || h.hidden_by end, 'created_at', h.created_at, 'decided_at', h.decided_at,
             'case_id', h.case_id) order by h.created_at desc), '[]'::jsonb) as v
      from (select * from market.university_hides where university_id = ${universityId} order by created_at desc limit 100) h`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// University events
// ---------------------------------------------------------------------------
export interface Viewer {
  id: string;
  universityId: string | null;
  role: string | null;
  status: string | null;
}
export async function viewerOf(db: Db, me: string): Promise<Viewer> {
  const [m] = await db<{ university_id: string | null; role: string; status: string }[]>`select university_id::text, role, status from market.members where user_id = ${me}`;
  return { id: me, universityId: m?.university_id ?? null, role: m?.role ?? null, status: m?.status ?? null };
}

/** The per-event secret: HMAC of the event id under the Key Vault secret `market-checkin-key` (event_secrets on the stack). */
export const eventSecret = (key: Buffer, eventId: string) => createHmac("sha256", key).update(`uni-event:${eventId}`).digest();
/** `event_code(event, window)`: 24 hex characters of HMAC(secret, "<event>:<window>"). */
export const eventCode = (key: Buffer, eventId: string, window: number) =>
  createHmac("sha256", eventSecret(key, eventId)).update(`${eventId}:${window}`).digest("hex").slice(0, 24);

const going = (db: Db, e: ReturnType<Db>) => db`(select count(*)::int from market.uni_event_registrations r where r.event_id = ${e} and r.cancelled_at is null)`;
const visible = (db: Db, v: Viewer) => db`(e.scope = 'global' or e.university_id = ${v.universityId}::uuid)
  and coalesce((select (c.modules ->> 'events')::boolean from market.ecosphere_config c where c.university_id = e.university_id), true)`;
const attendable = (db: Db, v: Viewer) => db`(e.cancelled_at is null and ${v.role ?? ""} in ('student', 'faculty') and ${v.status ?? ""} <> 'deleting' and ${visible(db, v)})`;

/** `event_card(id)` as SQL for the reader (`organiser` lists the universities the reader may organise at). */
function card(db: Db, v: Viewer, organiser: readonly string[]) {
  return db`jsonb_build_object(
    'id', e.id, 'type', e.type, 'scope', e.scope, 'title', e.title, 'description', e.description, 'starts_at', e.starts_at, 'ends_at', e.ends_at,
    'location', e.location, 'link', e.link, 'capacity', e.capacity, 'going', ${going(db, db`e.id`)}, 'cancelled', e.cancelled_at is not null,
    'university', '$university:' || e.university_id, 'university_slug', '$university_slug:' || e.university_id,
    'my_status', (select case when r.cancelled_at is not null then null when r.checked_in_at is not null then 'checked_in' else 'going' end
                    from market.uni_event_registrations r where r.event_id = e.id and r.user_id = ${v.id}),
    'can_attend', ${attendable(db, v)}, 'can_organise', e.university_id = any(${[...organiser]}::uuid[]))`;
}

export async function eventsList(db: Db, v: Viewer, when: string, organiser: readonly string[]): Promise<Row[]> {
  if (!["upcoming", "past", "mine"].includes(when)) throw refused("unknown_list");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(${card(db, v, organiser)} order by case when ${when} = 'past' then -extract(epoch from e.starts_at) else extract(epoch from e.starts_at) end), '[]'::jsonb) as v
      from (select e.* from market.uni_events e
             where ${visible(db, v)}
               and case ${when} when 'upcoming' then e.ends_at >= now() and e.cancelled_at is null when 'past' then e.ends_at < now()
                   else exists (select 1 from market.uni_event_registrations r where r.event_id = e.id and r.user_id = ${v.id} and r.cancelled_at is null) end
             order by case when ${when} = 'past' then e.starts_at end desc, e.starts_at limit 100) e`;
  return r!.v;
}

export async function eventDetail(db: Db, v: Viewer, id: string, organiser: readonly string[], staffAt: readonly string[]): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select ${card(db, v, organiser)} as v from market.uni_events e where e.id = ${id} and (${visible(db, v)} or e.university_id = any(${[...staffAt]}::uuid[]))`;
  if (!r) throw refused("event_not_found");
  return r.v;
}

export interface EventInput {
  type?: string;
  scope?: string;
  title?: string;
  description?: string;
  starts_at?: string;
  ends_at?: string;
  location?: string;
  link?: string;
  capacity?: number | string;
}

/** `save_event(id, p)` (owner, admin or comms). */
export async function saveEvent(tx: Tx, seat: Seat, id: string | null, p: EventInput): Promise<string> {
  if (!(await moduleOn(tx, seat.university_id, "events"))) throw refused("turn_on_the_events_module_first_settings");
  const starts = p.starts_at ? Date.parse(p.starts_at) : NaN;
  const ends = p.ends_at ? Date.parse(p.ends_at) : NaN;
  const capRaw = p.capacity === undefined || p.capacity === null || p.capacity === "" ? null : Number(p.capacity);
  if ((p.starts_at && Number.isNaN(starts)) || (p.ends_at && Number.isNaN(ends)) || (capRaw !== null && !Number.isInteger(capRaw))) throw refused("check_the_dates_and_capacity");
  if (Number.isNaN(starts) || Number.isNaN(ends) || ends <= starts || ends > starts + 14 * 86_400_000) throw refused("an_event_ends_after_it_starts_and_lasts");
  const [w] = await tx<{ ok: boolean }[]>`select ${new Date(starts)}::timestamptz between now() - interval '1 hour' and now() + interval '1 year' as ok`;
  if (!id && !w!.ok) throw refused("events_start_within_the_next_year");
  const type = p.type ?? "";
  const scope = p.scope ?? "university";
  if (!["talk", "workshop", "hackathon", "competition", "other"].includes(type) || !["university", "global"].includes(scope)) throw refused("pick_the_event_type_and_who_can_come");
  const title = (p.title ?? "").trim();
  if (len(title) < 3 || len(title) > 120) throw refused("event_titles_are_3_to_120_characters");
  const location = (p.location ?? "").trim() || null;
  const link = (p.link ?? "").trim() || null;
  if (!location && !link) throw refused("give_a_place_or_an_https_link");
  if (capRaw !== null && (capRaw < 1 || capRaw > 20000)) throw refused("capacity_is_1_to_20_000_or_leave_it");
  const desc = (p.description ?? "").trim() || null;
  let out: string;
  if (!id) {
    await limit(tx, `uni_event:${seat.university_id}`, 30, 86_400);
    const [e] = await tx<{ id: string }[]>`
      insert into market.uni_events (university_id, created_by, type, scope, title, description, starts_at, ends_at, location, link, capacity)
      values (${seat.university_id}, ${seat.user_id}, ${type}, ${scope}, ${title}, ${desc}, ${new Date(starts)}, ${new Date(ends)}, ${location}, ${link}, ${capRaw}) returning id::text`;
    out = e!.id;
  } else {
    if (capRaw !== null) {
      const [g] = await tx<{ n: number }[]>`select ${going(tx, tx`${id}::uuid`)} as n`;
      if (capRaw < g!.n) throw refused("more_people_are_already_going_than_that");
    }
    const [e] = await tx<{ id: string }[]>`
      update market.uni_events set type = ${type}, scope = ${scope}, title = ${title}, description = ${desc}, starts_at = ${new Date(starts)}, ends_at = ${new Date(ends)},
             location = ${location}, link = ${link}, capacity = ${capRaw}, updated_at = now()
       where id = ${id} and university_id = ${seat.university_id} and cancelled_at is null returning id::text`;
    if (!e) throw refused("event_not_found");
    out = e.id;
  }
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "event.save", targetType: "event", targetId: out, detail: { title } });
  return out;
}

/** `rsvp_event(id)`: the event row lock serialises the last seats. */
export async function rsvp(tx: Tx, v: Viewer, id: string): Promise<void> {
  const [e] = await tx<{ capacity: number | null; over: boolean; ok: boolean }[]>`
    select e.capacity, e.ends_at < now() as over, ${attendable(tx, v)} as ok from market.uni_events e where e.id = ${id} for update`;
  if (!e || !e.ok) throw refused("event_not_found");
  if (e.over) throw refused("this_event_is_over");
  const [already] = await tx`select 1 from market.uni_event_registrations where event_id = ${id} and user_id = ${v.id} and cancelled_at is null`;
  if (already) return;
  const [g] = await tx<{ n: number }[]>`select ${going(tx, tx`${id}::uuid`)} as n`;
  if (e.capacity !== null && g!.n >= e.capacity) throw refused("this_event_is_full");
  await tx`
    insert into market.uni_event_registrations (event_id, user_id) values (${id}, ${v.id})
    on conflict (event_id, user_id) do update set cancelled_at = null, registered_at = now(), reminded_at = null`;
}

export async function cancelRsvp(tx: Tx, me: string, id: string): Promise<void> {
  const r = await tx`update market.uni_event_registrations set cancelled_at = now() where event_id = ${id} and user_id = ${me} and cancelled_at is null and checked_in_at is null`;
  if (r.count === 0) throw refused("you_aren_t_going_to_this_event");
}

export async function cancelEvent(tx: Tx, seat: Seat, id: string): Promise<void> {
  const [e] = await tx<{ id: string }[]>`
    update market.uni_events set cancelled_at = now(), updated_at = now() where id = ${id} and university_id = ${seat.university_id} and cancelled_at is null returning id::text`;
  if (!e) throw refused("event_not_found");
  const going = await tx<{ user_id: string }[]>`select user_id::text from market.uni_event_registrations where event_id = ${id} and cancelled_at is null`;
  await publish(tx, going.map((g) => notice({ user: g.user_id, actor: null, type: "uni_event_cancelled", entityType: "event", entityId: id })));
  await uniAudit(tx, { universityId: seat.university_id, actorId: seat.user_id, action: "event.cancel", targetType: "event", targetId: id });
}

/** `event_checkin_code(id)`: the code on the organiser's screen, changing every 30 seconds. */
export async function checkinCode(db: Db, key: Buffer, id: string, organiser: readonly string[]): Promise<Row> {
  const [e] = await db<{ university_id: string; open: boolean; now: Date; going: number; checked_in: number }[]>`
    select e.university_id::text, (e.cancelled_at is null and now() between e.starts_at - interval '2 hours' and e.ends_at + interval '2 hours') as open, now() as now,
           ${going(db, db`e.id`)} as going,
           (select count(*)::int from market.uni_event_registrations r where r.event_id = e.id and r.checked_in_at is not null) as checked_in
      from market.uni_events e where e.id = ${id}`;
  if (!e || !organiser.includes(e.university_id)) throw refused("event_not_found");
  if (!e.open) throw refused("check_in_opens_2_hours_before_the_event");
  const window = Math.floor(e.now.getTime() / 30_000);
  return { token: eventCode(key, id, window), changes_at: new Date((window + 1) * 30_000).toISOString().replace("Z", "+00:00"), going: e.going, checked_in: e.checked_in };
}

/** `check_in_event(id, token)`: the code on the screen now or 30 seconds ago; a walk-in takes a seat if one is free. */
export async function checkIn(tx: Tx, key: Buffer, v: Viewer, id: string, token: string): Promise<string> {
  await limit(tx, `event_checkin:${v.id}`, 20, 600);
  const [e] = await tx<{ capacity: number | null; ok: boolean; open: boolean; now: Date }[]>`
    select e.capacity, ${attendable(tx, v)} as ok, now() between e.starts_at - interval '2 hours' and e.ends_at + interval '2 hours' as open, now() as now
      from market.uni_events e where e.id = ${id} for update`;
  if (!e || !e.ok) throw refused("event_not_found");
  const window = Math.floor(e.now.getTime() / 30_000);
  if (![eventCode(key, id, window), eventCode(key, id, window - 1)].includes(token)) throw refused("that_code_has_changed_scan_the_screen");
  if (!e.open) throw refused("check_in_is_closed");
  const [r] = await tx<{ checked_in_at: Date | null; cancelled_at: Date | null }[]>`
    select checked_in_at, cancelled_at from market.uni_event_registrations where event_id = ${id} and user_id = ${v.id}`;
  if (r?.checked_in_at && !r.cancelled_at) return "already";
  if (!r || r.cancelled_at) {
    const [g] = await tx<{ n: number }[]>`select ${going(tx, tx`${id}::uuid`)} as n`;
    if (e.capacity !== null && g!.n >= e.capacity) throw refused("this_event_is_full");
  }
  await tx`
    insert into market.uni_event_registrations (event_id, user_id, checked_in_at) values (${id}, ${v.id}, now())
    on conflict (event_id, user_id) do update set cancelled_at = null, checked_in_at = now()`;
  return "checked_in";
}

export async function uniEvents(db: Db, seat: Seat): Promise<Row> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', e.id, 'type', e.type, 'scope', e.scope, 'title', e.title, 'description', e.description, 'starts_at', e.starts_at, 'ends_at', e.ends_at,
             'location', e.location, 'link', e.link, 'capacity', e.capacity, 'cancelled', e.cancelled_at is not null, 'going', ${going(db, db`e.id`)},
             'checked_in', (select count(*) from market.uni_event_registrations r where r.event_id = e.id and r.checked_in_at is not null)) order by e.starts_at desc), '[]'::jsonb) as v
      from (select * from market.uni_events where university_id = ${seat.university_id} order by starts_at desc limit 200) e`;
  return { module_on: await moduleOn(db, seat.university_id, "events"), can_edit: ["owner", "admin", "comms"].includes(seat.role), items: r!.v };
}

/** uni-events-hourly: a reminder to everyone going, once, within the 24 hours before. */
export async function remindEvents(tx: Tx): Promise<number> {
  const due = await tx<{ user_id: string; id: string }[]>`
    update market.uni_event_registrations r set reminded_at = now() from market.uni_events e
     where e.id = r.event_id and r.cancelled_at is null and r.reminded_at is null and e.cancelled_at is null and e.starts_at between now() and now() + interval '24 hours'
    returning r.user_id::text, e.id::text`;
  await publish(tx, due.map((d) => notice({ user: d.user_id, actor: null, type: "uni_event_reminder", entityType: "event", entityId: d.id })));
  return due.length;
}
