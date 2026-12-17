import { uuidv7 } from "@skilient/platform";
import { computeEventBlockReason, narrowsAudience, postAudience, SCOPES, type BlockViewer, type EventBlock } from "../domain/events";
import { refused, refusedWith } from "../refusals";
import {
  AUDIENCE,
  canSeeSociety,
  inAudience,
  event as eventRow,
  eventLimits,
  hostLimits,
  isEventHost,
  isEventOfficer,
  isEventStaff,
  isOfficer,
  isOrgMember,
  orgHost,
  requireEventOfficer,
  requireOfficer,
  requireUser,
  society,
  ticketFeeSettings,
  universityOf,
  type Db,
  type Event,
  type Filler,
  type Row,
  type StaffCheck,
  type Tx,
} from "./db";
import { cohostChanged, eventUpdated, fileReleased, publish } from "./publish";
import type { Files } from "./societies";

/**
 * Society events: create and edit (officers only; students can't create events), publish, cancel, co-hosts, the
 * lists and the event page. Ported from 20261111000002_society_events.sql.
 */

/** Seals a new event's ticket secret (src/domain/ticket.ts) under community-ticket-key. */
export type SealNewSecret = (eventId: string) => Buffer;

/** Cards for a list of events, in the order given (one query). */
export async function cards(db: Db, me: string | null, ids: readonly string[], extra: (id: string) => Row = () => ({})): Promise<Row[]> {
  if (ids.length === 0) return [];
  const myUni = await universityOf(db, me);
  const rows = await db.unsafe<{ id: string; c: Row }[]>(
    `select e.id::text as id, ${cardSql("e")} as c from community.events e where e.id = any($3::uuid[])`,
    [me, myUni, ids] as never[],
  );
  const byId = new Map(rows.map((r) => [r.id, r.c]));
  return ids.filter((id) => byId.has(id)).map((id) => ({ ...byId.get(id)!, ...extra(id) }));
}

/** `event_card_v2(id)` as SQL text over $1 (the reader) and $2 (the reader's university): what lists, tickets and pages share. */
export function cardSql(alias: string): string {
  return `jsonb_build_object(
      'id', ${alias}.id, 'title', ${alias}.title, 'type', ${alias}.type, 'status', ${alias}.status, 'starts_at', ${alias}.starts_at, 'ends_at', ${alias}.ends_at,
      'location', ${alias}.location, 'link', ${alias}.link, 'cover_path', ${alias}.cover_path,
      'society', (select jsonb_build_object('id', so.id, 'name', so.name, 'slug', so.slug, 'logo_path', so.logo_path) from community.societies so where so.id = ${alias}.society_id),
      'host', case when ${alias}.host_user_id is not null then jsonb_build_object('type', 'user', 'id', ${alias}.host_user_id,
                 'name', '$name:' || ${alias}.host_user_id, 'username', '$username:' || ${alias}.host_user_id, 'avatar', '$avatar:' || ${alias}.host_user_id)
               when ${alias}.host_org_id is not null then coalesce(
                 (select jsonb_build_object('type', 'org', 'id', o.org_id, 'name', o.name, 'slug', o.slug, 'logo_path', o.logo_path, 'verified', o.status = 'verified')
                    from community.organizations o where o.org_id = ${alias}.host_org_id),
                 jsonb_build_object('type', 'org', 'id', ${alias}.host_org_id))
               else jsonb_build_object('type', ${alias}.host_type) end,
      'university', '$university:' || ${alias}.university_id, 'own_university', ${alias}.university_id = $2::uuid,
      'seats_left', (select coalesce(sum(greatest(t.capacity - (select count(*) from community.event_registrations r
                                                                   where r.ticket_type_id = t.id and r.status in ('confirmed', 'held')), 0)), 0)
                       from community.event_ticket_types t where t.event_id = ${alias}.id),
      'paid', exists (select 1 from community.event_ticket_types t where t.event_id = ${alias}.id and t.price_pkr is not null),
      'friends_going', (select count(*) from community.event_registrations r
                         where r.event_id = ${alias}.id and r.status = 'confirmed'
                           and exists (select 1 from community.friendships f where f.user_id_a = least(r.user_id, $1::uuid) and f.user_id_b = greatest(r.user_id, $1::uuid))),
      'my_status', (select r.status from community.event_registrations r where r.event_id = ${alias}.id and r.user_id = $1::uuid))`;
}

export async function card(db: Db, me: string | null, id: string): Promise<Row> {
  return (await cards(db, me, [id]))[0]!;
}

// ---------------------------------------------------------------------------
// Who may register
// ---------------------------------------------------------------------------
export type Block = EventBlock;

/** `event_block_reason(event, user)`: why someone can't register, or null when they can. */
export async function blockReason(db: Db, e: Event, user: string): Promise<Block | null> {
  const [m] = await db<(BlockViewer & { now: Date })[]>`
    select m.role, m.status, m.university_id::text, m.department_hash, m.graduation_year, now() as now
      from (select 1) one left join community.members m on m.user_id = ${user}`;
  return computeEventBlockReason(e, m!, m!.now);
}

/**
 * Batch card metadata (registration window, eligibility, viewer block reason) kept separate from the
 * golden `cardSql` payload so golden tests remain unchanged while list cards show accurate status (UX-065).
 */
export async function eventCardMeta(
  db: Db,
  me: string | null,
  ids: readonly string[],
): Promise<Map<string, { registration_opens_at: string | null; registration_closes_at: string | null; eligibility: Event["eligibility"]; block_reason: string | null }>> {
  const out = new Map<string, { registration_opens_at: string | null; registration_closes_at: string | null; eligibility: Event["eligibility"]; block_reason: string | null }>();
  if (ids.length === 0) return out;
  const [m] = await db<(BlockViewer & { now: Date })[]>`
    select m.role, m.status, m.university_id::text, m.department_hash, m.graduation_year, now() as now
      from (select 1) one left join community.members m on m.user_id = ${me}`;
  const rows = await db<
    {
      id: string;
      status: string;
      ends_at: Date;
      university_id: string;
      registration_opens_at: Date | null;
      registration_closes_at: Date | null;
      eligibility: Event["eligibility"];
    }[]
  >`
    select id::text, status, ends_at, university_id::text, registration_opens_at, registration_closes_at, eligibility
      from community.events where id = any(${ids as string[]}::uuid[])`;
  for (const e of rows) {
    const block = computeEventBlockReason(e, m!, m!.now);
    out.set(e.id, {
      registration_opens_at: e.registration_opens_at ? e.registration_opens_at.toISOString() : null,
      registration_closes_at: e.registration_closes_at ? e.registration_closes_at.toISOString() : null,
      eligibility: e.eligibility,
      block_reason: block?.text ?? null,
    });
  }
  return out;
}

// ---------------------------------------------------------------------------
// Create, edit, publish, cancel
// ---------------------------------------------------------------------------
export interface EventInput {
  id: string | null;
  type: string;
  title: string;
  description: string;
  cover_path: string | null;
  location: string;
  link: string;
  sessions: { title: string; starts_at: string; ends_at: string }[];
  ticket_types: { name: string; capacity: number; price_pkr: number | null }[];
  eligibility: { scope: string; departments: string[]; batches: number[]; universities?: string[] };
  team: { min: number; max: number } | null;
  approval_mode: string;
  registration_opens_at: string | null;
  registration_closes_at: string | null;
  questions: { label: string; kind: string; options: string[]; required: boolean }[];
  record_kinds: string[] | null;
  completed_min: number | null;
  volunteer_hours: boolean;
  refund_policy: string;
  refund_days: number | null;
  fee_bearer?: string;
  cohosts: string[];
  /** Students asked to co-host, by id (the API resolves their usernames). */
  cohost_users?: string[];
}

const nul = (s: string | null | undefined) => (s ?? "").trim() || null;

/**
 * Who an event is saved for: a verified society (by one of its officers), or the caller, a student hosting as
 * themself (December 2026 rework, part 3). Organisations join in part 3.4.
 */
export type HostInput = { type: "society"; id: string } | { type: "user" } | { type: "org"; id: string };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** `save_society_event(society, p)`, a student's own event, or an outside organisation's event (part 3.4). */
export async function saveEvent(tx: Tx, me: string | null, host: HostInput, p: EventInput, files: Files, seal: SealNewSecret): Promise<string> {
  let universityId: string | null = null;
  let societyId: string | null = null;
  let hostUser: string | null = null;
  let hostOrg: string | null = null;
  if (host.type === "society") {
    const s = await requireOfficer(tx, host.id, me);
    if (s.status !== "verified") throw refused("events_once_verified");
    universityId = s.university_id;
    societyId = s.id;
  } else if (host.type === "org") {
    if (!me || !(await isOrgMember(tx, host.id, me))) throw refused("org_not_member");
    const o = await orgHost(tx, host.id);
    if (!o) throw refused("org_not_member");
    hostOrg = o.org_id;
  } else {
    const m = await requireUser(tx, me);
    if (m.role !== "student" || !m.university_id) throw refused("students_host");
    universityId = m.university_id;
    hostUser = m.id;
  }
  const L = await eventLimits(tx);
  if (p.sessions.length < 1 || p.sessions.length > L.max_sessions) throw refusedWith("event_sessions", L.max_sessions);
  if (p.ticket_types.length < 1 || p.ticket_types.length > L.max_ticket_types) throw refusedWith("event_ticket_types", L.max_ticket_types);
  if (p.questions.length > L.max_questions) throw refusedWith("up_to_questions", L.max_questions);
  const times = p.sessions.map((x) => [new Date(x.starts_at), new Date(x.ends_at)] as const);
  if (times.some(([a, b]) => Number.isNaN(a.getTime()) || Number.isNaN(b.getTime()))) throw refused("session_times");
  const start = new Date(Math.min(...times.map(([a]) => a.getTime())));
  const end = new Date(Math.max(...times.map(([, b]) => b.getTime())));
  if (end <= start) throw refused("session_times");
  for (const t of p.ticket_types) if (t.price_pkr !== null && (t.price_pkr < L.min_pkr || t.price_pkr > L.max_pkr)) throw refusedWith("ticket_prices", L.min_pkr, L.max_pkr);
  // Paid tickets: open to any host once gateway_enabled is turned on in events.ticket_fee (part 3b); until then societies keep receipt upload (Ahmed Q52).
  const feeCfg = await ticketFeeSettings(tx);
  if (!feeCfg.gateway_enabled && (hostUser || hostOrg) && p.ticket_types.some((t) => t.price_pkr !== null)) throw refused("paid_for_societies");
  const feeBearer = p.fee_bearer === "host" ? "host" : "buyer";
  const scope = p.eligibility.scope || (hostOrg ? "all" : "university");
  if (!(SCOPES as readonly string[]).includes(scope)) throw refused("unknown_eligibility");
  if (hostOrg && (scope === "university" || scope === "groups")) throw refused("unknown_eligibility");
  const universities = scope === "universities" ? [...new Set(p.eligibility.universities ?? [])] : [];
  if (scope === "universities" && (universities.length < 1 || universities.length > 20 || universities.some((u) => !UUID.test(u)))) throw refused("pick_universities");
  // Covers sit in society-media (media's `group` folders, checked here): a society's, student's or org's own folder.
  const folder = societyId ?? hostUser ?? hostOrg!;
  const cover = nul(p.cover_path);
  if (cover && (cover.split("/")[0] !== folder || !(await files.exists("society-media", cover)))) throw refused("upload_cover_again");

  let id = p.id;
  let registered_ = false;
  let changed = false;
  let old: Event | undefined;
  if (id) {
    old = await eventRow(tx, id, true);
    // Only the event's own host edits it: the same society, student or organisation.
    if (!old || old.society_id !== societyId || old.host_user_id !== hostUser || old.host_org_id !== hostOrg) throw refused("event_not_found");
    if (old.status === "ended" || old.status === "cancelled") throw refused("event_frozen");
    const [r] = await tx<{ x: boolean }[]>`select exists (select 1 from community.event_registrations where event_id = ${id} and status <> 'cancelled') as x`;
    registered_ = r!.x;
  }
  const eligibility = { scope, departments: p.eligibility.departments, batches: p.eligibility.batches, ...(scope === "universities" ? { universities } : {}) };
  // Certificates come only from verified hosts (Ahmed, Q9): societies and verified organisations; students issue none.
  const recordKinds = hostUser ? ["attended"] : p.record_kinds?.length ? p.record_kinds : ["attended"];
  const completedMin = hostUser ? null : p.completed_min;
  const volunteerHours = hostUser ? false : p.volunteer_hours;
  const feed = hostOrg ? "global" : postAudience(scope);
  const location = nul(p.location);
  const link = nul(p.link);
  if (!id) {
    id = uuidv7();
    await tx`
      insert into community.events (id, university_id, society_id, host_user_id, host_org_id, created_by, type, scope, title, description, starts_at, ends_at, location, link,
                                    status, record_kinds, completed_min, volunteer_hours, team_min, team_max, approval_mode,
                                    registration_opens_at, registration_closes_at, eligibility, cover_path, refund_policy, refund_days, fee_bearer)
      values (${id}, ${universityId}, ${societyId}, ${hostUser}, ${hostOrg}, ${me}, ${p.type}, ${feed}, ${p.title.trim()}, ${nul(p.description)},
              ${start}, ${end}, ${location}, ${link}, 'draft', ${recordKinds}::text[], ${completedMin}, ${volunteerHours},
              ${p.team?.min ?? null}, ${p.team?.max ?? null}, ${p.approval_mode || "automatic"},
              ${p.registration_opens_at}, ${p.registration_closes_at}, ${JSON.stringify(eligibility)}::text::jsonb,
              ${cover}, ${p.refund_policy || "none"}, ${p.refund_days}, ${feeBearer})`;
    await tx`insert into community.event_secrets (event_id, sealed) values (${id}, ${seal(id)})`;
  } else {
    // After the first registration the audience can't narrow; capacity never drops below given-out seats.
    if (registered_ && narrowsAudience(old!.eligibility, { scope, universities }, old!.university_id)) throw refused("eligibility_narrow");
    changed =
      ["published", "live"].includes(old!.status) &&
      (old!.starts_at.getTime() !== start.getTime() || old!.ends_at.getTime() !== end.getTime() || old!.location !== location || old!.link !== link);
    await tx`
      update community.events
         set type = ${p.type}, scope = ${feed}, title = ${p.title.trim()}, description = ${nul(p.description)},
             starts_at = ${start}, ends_at = ${end}, location = ${location}, link = ${link},
             record_kinds = ${recordKinds}::text[], completed_min = ${completedMin}, volunteer_hours = ${volunteerHours},
             team_min = case when ${registered_}::boolean then team_min else ${p.team?.min ?? null}::smallint end,
             team_max = case when ${registered_}::boolean then team_max else ${p.team?.max ?? null}::smallint end,
             approval_mode = ${p.approval_mode || "automatic"},
             registration_opens_at = ${p.registration_opens_at}, registration_closes_at = ${p.registration_closes_at},
             eligibility = ${JSON.stringify(eligibility)}::text::jsonb, cover_path = coalesce(${cover}, cover_path),
             refund_policy = ${p.refund_policy || "none"}, refund_days = ${p.refund_days}, fee_bearer = ${feeBearer}, updated_at = now()
       where id = ${id}`;
    await tx`delete from community.event_questions where event_id = ${id}`;
  }

  // Sessions are replaced only while nobody has checked in.
  const [checked] = await tx<{ x: boolean }[]>`select exists (select 1 from community.event_checkins where event_id = ${id}) as x`;
  if (!checked!.x) {
    await tx`delete from community.event_sessions where event_id = ${id}`;
    const sorted = [...p.sessions].sort((a, b) => new Date(a.starts_at).getTime() - new Date(b.starts_at).getTime());
    let i = 0;
    for (const x of sorted) {
      i += 1;
      await tx`
        insert into community.event_sessions (id, event_id, position, title, starts_at, ends_at)
        values (${uuidv7()}, ${id}, ${i}, ${nul(x.title)}, ${new Date(x.starts_at)}, ${new Date(x.ends_at)})`;
    }
  }

  // Ticket types by position: existing ones keep their id (registrations point at them).
  let i = 0;
  for (const t of p.ticket_types) {
    i += 1;
    const [cur] = await tx<{ id: string; taken: number }[]>`
      select t.id::text, (select count(*)::int from community.event_registrations r where r.ticket_type_id = t.id and r.status in ('confirmed', 'held')) as taken
        from community.event_ticket_types t where t.event_id = ${id} and t.position = ${i}`;
    if (cur) {
      if (t.capacity < cur.taken) throw refused("capacity_below_seats");
      await tx`
        update community.event_ticket_types
           set name = ${t.name.trim()}, capacity = ${t.capacity}, price_pkr = case when ${registered_}::boolean then price_pkr else ${t.price_pkr}::int end
         where id = ${cur.id}`;
    } else {
      await tx`
        insert into community.event_ticket_types (id, event_id, position, name, capacity, price_pkr)
        values (${uuidv7()}, ${id}, ${i}, ${t.name.trim()}, ${t.capacity}, ${t.price_pkr})`;
    }
  }
  await tx`
    delete from community.event_ticket_types t where t.event_id = ${id} and t.position > ${i}
       and not exists (select 1 from community.event_registrations r where r.ticket_type_id = t.id)`;

  i = 0;
  for (const q of p.questions) {
    i += 1;
    await tx`
      insert into community.event_questions (event_id, position, label, kind, options, required)
      values (${id}, ${i}, ${q.label.trim()}, ${q.kind || "short"}, ${q.options.map((o) => o.trim()).filter((o) => o !== "")}::text[], ${q.required})`;
  }

  // Co-hosts: verified societies invited by slug, and students by id (their usernames, resolved by people); they accept.
  const events = [];
  const by = { society_id: societyId, user_id: hostUser };
  for (const slug of p.cohosts) {
    const [co] = await tx<{ id: string }[]>`
      select so.id::text from community.societies so
       where so.slug = ${slug} and so.status = 'verified' and so.id is distinct from ${societyId}::uuid
         and not exists (select 1 from community.event_cohosts c where c.event_id = ${id} and c.society_id = so.id)`;
    if (co) {
      await tx`insert into community.event_cohosts (event_id, society_id) values (${id}, ${co.id})`;
      events.push(cohostChanged(id, { society_id: co.id, user_id: null }, by, "pending", me));
    }
  }
  for (const user of new Set(p.cohost_users ?? [])) {
    const [co] = await tx<{ id: string }[]>`
      select m.user_id::text as id from community.members m
       where m.user_id = ${user} and m.role = 'student' and m.onboarding_complete and m.user_id is distinct from ${hostUser}::uuid
         and not exists (select 1 from community.event_cohosts c where c.event_id = ${id} and c.user_id = m.user_id)`;
    if (co) {
      await tx`insert into community.event_cohosts (event_id, user_id) values (${id}, ${co.id})`;
      events.push(cohostChanged(id, { society_id: null, user_id: co.id }, by, "pending", me));
    }
  }
  if (changed) {
    const e = (await eventRow(tx, id))!;
    events.push(eventUpdated(e, e.status, "details", await isPaid(tx, id), me));
  }
  if (old && cover && old.cover_path && old.cover_path !== cover) events.push(...fileReleased("society-media", old.cover_path, me));
  await publish(tx, events);
  return id;
}

export async function isPaid(db: Db, eventId: string): Promise<boolean> {
  const [r] = await db<{ x: boolean }[]>`select exists (select 1 from community.event_ticket_types where event_id = ${eventId} and price_pkr is not null) as x`;
  return r!.x;
}

/**
 * `publish_event(event)`'s checks, before the event post is made (content). Returns what the post needs. A student
 * host also needs an account old enough and room under their limit of upcoming events (`events.limits`, Ahmed Q14).
 */
export async function publishChecks(
  db: Db,
  me: string | null,
  eventId: string,
  checkPayoutReady?: (hostType: "user" | "society" | "org", hostId: string) => Promise<boolean>,
): Promise<{ event: Event; body: string; audience: "university" | "global" }> {
  const e = await requireEventOfficer(db, eventId, me);
  if (!(await isEventHost(db, e, me))) throw refused("host_publishes");
  if (e.status !== "draft") throw refused("event_published");
  const [n] = await db<{ past: boolean }[]>`select ${e.starts_at}::timestamptz <= now() as past`;
  if (n!.past) throw refused("first_session_future");
  await checkHostLimits(db, e);
  if (await isPaid(db, eventId)) {
    const feeCfg = await ticketFeeSettings(db);
    if (feeCfg.gateway_enabled) {
      const hostId = e.host_type === "society" ? e.society_id! : e.host_type === "org" ? e.host_org_id! : e.host_user_id!;
      if (e.society_id) {
        const s = (await society(db, e.society_id))!;
        if (s.paid_paused) throw refused("paid_paused");
      }
      if (checkPayoutReady && !(await checkPayoutReady(e.host_type, hostId))) throw refused("payout_details_first");
    } else {
      if (!e.society_id) throw refused("paid_for_societies");
      const s = (await society(db, e.society_id))!;
      if (s.paid_paused) throw refused("paid_paused");
      const [d] = await db<{ x: boolean }[]>`select exists (select 1 from community.society_payment_methods where society_id = ${s.id} and status = 'active') as x`;
      if (!d!.x) throw refused("payment_details_first");
    }
  }
  return { event: e, body: `${e.title}${e.description !== null ? `\n\n${e.description}` : ""}`.slice(0, 2000), audience: postAudience(e.eligibility.scope ?? "university") };
}

/**
 * A student host's limits: an account at least `student_account_days` old (from when community first saw it) and
 * fewer than `student_upcoming` upcoming published events. Under `lock` the host's member row is locked first, so two
 * publishes at once can't both take the last place.
 */
async function checkHostLimits(db: Db, e: Event, lock = false): Promise<void> {
  if (e.host_type === "org") {
    const o = await orgHost(db, e.host_org_id!);
    if (!o || o.status !== "verified") throw refused("org_unverified");
    return;
  }
  if (e.host_type !== "user") return;
  const H = await hostLimits(db);
  const [m] = lock
    ? await db<{ young: boolean }[]>`select joined_at > now() - make_interval(days => ${H.student_account_days}) as young from community.members where user_id = ${e.host_user_id} for update`
    : await db<{ young: boolean }[]>`select joined_at > now() - make_interval(days => ${H.student_account_days}) as young from community.members where user_id = ${e.host_user_id}`;
  if (!m || m.young) throw refusedWith("host_account_too_new", H.student_account_days);
  const [n] = await db<{ upcoming: number }[]>`
    select count(*)::int as upcoming from community.events
     where host_user_id = ${e.host_user_id} and id <> ${e.id} and status in ('published', 'live') and ends_at > now()`;
  if (n!.upcoming >= H.student_upcoming) throw refusedWith("host_upcoming_limit", H.student_upcoming);
}

/** `publish_event(event)`: the draft is published with its post (made by content as the host). */
export async function markPublished(tx: Tx, me: string | null, eventId: string, postId: string | null): Promise<void> {
  const e = await requireEventOfficer(tx, eventId, me, true);
  if (e.status !== "draft") throw refused("event_published");
  await checkHostLimits(tx, e, true);
  await tx`update community.events set status = 'published', published_at = now(), post_id = ${postId}, updated_at = now() where id = ${eventId}`;
  await publish(tx, [eventUpdated({ ...e, status: "published" }, "draft", "published", await isPaid(tx, eventId), me)]);
}

/** `cancel_society_event(event, reason)`; paid registrants are owed refunds (payments.ts). */
export async function cancelEvent(tx: Tx, me: string | null, eventId: string, reason: string | null, refunds: (tx: Tx, eventId: string, actor: string | null) => Promise<void>): Promise<void> {
  const e = await requireEventOfficer(tx, eventId, me, true);
  if (e.status === "ended" || e.status === "cancelled") throw refusedWith("event_already", e.status);
  await tx`update community.events set status = 'cancelled', cancelled_at = now(), cancel_reason = ${nul(reason)}, updated_at = now() where id = ${eventId}`;
  await publish(tx, [eventUpdated({ ...e, status: "cancelled" }, e.status, "cancelled", await isPaid(tx, eventId), me)]);
  await refunds(tx, eventId, me);
}

/** `event_edit_payload(event)`: the full form, to edit or to duplicate. */
export async function editPayload(db: Db, me: string | null, eventId: string, fill: Filler): Promise<Row> {
  await requireEventOfficer(db, eventId, me);
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', e.id, 'society_id', e.society_id, 'host_type', e.host_type, 'host_user_id', e.host_user_id, 'host_org_id', e.host_org_id,
      'status', e.status, 'type', e.type, 'title', e.title, 'description', e.description,
      'cover_path', e.cover_path, 'location', e.location, 'link', e.link,
      'sessions', coalesce((select jsonb_agg(jsonb_build_object('title', x.title, 'starts_at', x.starts_at, 'ends_at', x.ends_at) order by x.position)
                              from community.event_sessions x where x.event_id = e.id), '[]'::jsonb),
      'ticket_types', coalesce((select jsonb_agg(jsonb_build_object('name', t.name, 'capacity', t.capacity, 'price_pkr', t.price_pkr) order by t.position)
                                  from community.event_ticket_types t where t.event_id = e.id), '[]'::jsonb),
      'eligibility', e.eligibility, 'team', case when e.team_min is not null then jsonb_build_object('min', e.team_min, 'max', e.team_max) end,
      'approval_mode', e.approval_mode, 'registration_opens_at', e.registration_opens_at, 'registration_closes_at', e.registration_closes_at,
      'questions', coalesce((select jsonb_agg(jsonb_build_object('label', q.label, 'kind', q.kind, 'options', q.options, 'required', q.required) order by q.position)
                               from community.event_questions q where q.event_id = e.id), '[]'::jsonb),
      'record_kinds', e.record_kinds, 'completed_min', e.completed_min, 'volunteer_hours', e.volunteer_hours,
      'refund_policy', e.refund_policy, 'refund_days', e.refund_days, 'fee_bearer', e.fee_bearer,
      'cohosts', coalesce((select jsonb_agg(s.slug) from community.event_cohosts c join community.societies s on s.id = c.society_id where c.event_id = e.id), '[]'::jsonb),
      'cohost_users', coalesce((select jsonb_agg(jsonb_build_object('username', '$username:' || c.user_id, 'name', '$name:' || c.user_id, 'status', c.status))
                                  from community.event_cohosts c where c.event_id = e.id and c.user_id is not null), '[]'::jsonb)) as v
      from community.events e where e.id = ${eventId}`;
  return fill(r!.v);
}

/** `answer_cohost(event, society, accept)`: for a society (its officers answer), or with no society for the caller themself. */
export async function answerCohost(tx: Tx, me: string | null, eventId: string, societyId: string | null, accept: boolean): Promise<void> {
  if (!me || (societyId && !(await isOfficer(tx, societyId, me)))) throw refused("invitation_not_found");
  const status = accept ? "accepted" : "declined";
  const [c] = societyId
    ? await tx<{ host_society: string | null; host_user: string | null }[]>`
        update community.event_cohosts c set status = ${status} from community.events e
         where e.id = c.event_id and c.event_id = ${eventId} and c.society_id = ${societyId} and c.status = 'pending'
        returning e.society_id::text as host_society, e.host_user_id::text as host_user`
    : await tx<{ host_society: string | null; host_user: string | null }[]>`
        update community.event_cohosts c set status = ${status} from community.events e
         where e.id = c.event_id and c.event_id = ${eventId} and c.user_id = ${me} and c.status = 'pending'
        returning e.society_id::text as host_society, e.host_user_id::text as host_user`;
  if (!c) throw refused("invitation_not_found");
  const co = societyId ? { society_id: societyId, user_id: null } : { society_id: null, user_id: me };
  await publish(tx, [cohostChanged(eventId, co, { society_id: c.host_society, user_id: c.host_user }, status, me)]);
}

// ---------------------------------------------------------------------------
// Lists and the page
// ---------------------------------------------------------------------------
/** `society_events(when, type)`: upcoming | past | mine, own university first; every host's events in the reader's audience. */
export async function societyEvents(db: Db, me: string | null, when: string, type: string | null): Promise<Row[]> {
  const m = await requireUser(db, me);
  if (!["upcoming", "past", "mine"].includes(when)) throw refused("unknown_list");
  const ids = await db<{ id: string }[]>`
    select x.id::text from (
      select e.id, e.starts_at, e.university_id = ${m.university_id} as own
        from community.events e left join community.societies s on s.id = e.society_id
       where e.status <> 'draft' and (e.society_id is null or s.status = 'verified') and ${AUDIENCE(db, m.university_id)}
         and (${type ?? ""} = '' or e.type = ${type ?? ""})
         and case ${when}
               when 'upcoming' then e.ends_at >= now() and e.status <> 'cancelled'
               when 'past' then e.ends_at < now()
               else exists (select 1 from community.event_registrations r where r.event_id = e.id and r.user_id = ${m.id} and r.status <> 'cancelled')
             end
       order by (e.university_id = ${m.university_id}) desc, e.starts_at
       limit 200) x
     order by x.own desc, case when ${when} = 'past' then -extract(epoch from x.starts_at) else extract(epoch from x.starts_at) end`;
  return cards(db, m.id, ids.map((r) => r.id));
}

/** `society_event_list(society)`: the society's events (and those it co-hosts), drafts for its officers. */
export async function societyEventList(db: Db, me: string | null, societyId: string, staff: StaffCheck): Promise<Row[]> {
  if (!(await canSeeSociety(db, await society(db, societyId), me, staff))) throw refused("society_not_found");
  const officer = await isOfficer(db, societyId, me);
  const ids = await db<{ id: string }[]>`
    select e.id::text from community.events e
     where (e.society_id = ${societyId} or exists (select 1 from community.event_cohosts c where c.event_id = e.id and c.society_id = ${societyId} and c.status = 'accepted'))
       and (e.status <> 'draft' or ${officer}::boolean)
     order by e.starts_at desc limit 100`;
  return cards(db, me, ids.map((r) => r.id));
}

/** `event_page(event)`. */
export async function eventPage(db: Db, me: string | null, eventId: string, fill: Filler): Promise<Row> {
  const m = await requireUser(db, me);
  const e = await eventRow(db, eventId);
  if (!e) throw refused("event_not_found");
  const officer = await isEventOfficer(db, eventId, m.id);
  const staff = officer || (await isEventStaff(db, eventId, m.id));
  const [reg] = await db<{ x: boolean }[]>`select exists (select 1 from community.event_registrations where event_id = ${eventId} and user_id = ${m.id}) as x`;
  // Pending co-host invitations to the viewer, or to a society they're an officer of: they may open the page to answer.
  const invites = await db<{ society_id: string | null; name: string | null }[]>`
    select c.society_id, s.name from community.event_cohosts c left join community.societies s on s.id = c.society_id
     where c.event_id = ${eventId} and c.status = 'pending'
       and (c.user_id = ${m.id}
            or exists (select 1 from community.society_members x where x.society_id = c.society_id and x.user_id = ${m.id} and x.role in ('president', 'officer')))
     order by s.name nulls first`;
  const invited = invites.length > 0;
  if ((e.status === "draft" && !officer && !invited) || !(inAudience(e, m.university_id) || staff || reg!.x || invited)) throw refused("event_not_found");
  const block = await blockReason(db, e, m.id);
  const L = await eventLimits(db);
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'description', e.description, 'eligibility', e.eligibility, 'approval_mode', e.approval_mode,
      'registration_opens_at', e.registration_opens_at, 'registration_closes_at', e.registration_closes_at,
      'record_kinds', e.record_kinds, 'completed_min', e.completed_min, 'volunteer_hours', e.volunteer_hours,
      'team', case when e.team_min is not null then jsonb_build_object('min', e.team_min, 'max', e.team_max) end,
      'refund_policy', e.refund_policy, 'refund_days', e.refund_days, 'fee_bearer', e.fee_bearer, 'cancel_reason', e.cancel_reason, 'cancelled_at', e.cancelled_at,
      'officer', ${officer}::boolean, 'staff', ${staff}::boolean, 'block_reason', ${block?.text ?? null}::text,
      'cohosts', coalesce((select jsonb_agg(jsonb_build_object('name', s.name, 'slug', s.slug)) from community.event_cohosts c
                             join community.societies s on s.id = c.society_id where c.event_id = e.id and c.status = 'accepted'), '[]'::jsonb),
      'cohost_users', coalesce((select jsonb_agg(jsonb_build_object('name', '$name:' || c.user_id, 'username', '$username:' || c.user_id))
                                  from community.event_cohosts c where c.event_id = e.id and c.status = 'accepted' and c.user_id is not null), '[]'::jsonb),
      'my_cohost_invite', exists (select 1 from community.event_cohosts c where c.event_id = e.id and c.user_id = ${m.id} and c.status = 'pending'),
      'cohost_invites', ${db.json(invites.filter((i) => i.society_id !== null).map((i) => ({ society_id: i.society_id, name: i.name })))}::jsonb,
      'sessions', coalesce((select jsonb_agg(jsonb_build_object('id', x.id, 'title', x.title, 'starts_at', x.starts_at, 'ends_at', x.ends_at) order by x.position)
                              from community.event_sessions x where x.event_id = e.id), '[]'::jsonb),
      'ticket_types', coalesce((select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'capacity', t.capacity, 'price_pkr', t.price_pkr,
                                                                    'left', greatest(t.capacity - (select count(*) from community.event_registrations r
                                                                                                    where r.ticket_type_id = t.id and r.status in ('confirmed', 'held')), 0)) order by t.position)
                                  from community.event_ticket_types t where t.event_id = e.id), '[]'::jsonb),
      'questions', coalesce((select jsonb_agg(jsonb_build_object('position', q.position, 'label', q.label, 'kind', q.kind, 'options', q.options, 'required', q.required) order by q.position)
                               from community.event_questions q where q.event_id = e.id), '[]'::jsonb),
      'registration', (select jsonb_build_object(
          'id', r.id, 'status', r.status, 'waitlist_position', r.waitlist_position, 'ticket_type_id', r.ticket_type_id,
          'hold_expires_at', r.hold_expires_at,
          'team', (select jsonb_build_object('name', t.name, 'code', t.code,
                                             'members', (select count(*) from community.event_registrations y where y.team_id = t.id and y.status <> 'cancelled'))
                     from community.event_teams t where t.id = r.team_id))
          from community.event_registrations r where r.event_id = e.id and r.user_id = ${m.id}),
      'feedback_open', (select r.status from community.event_registrations r where r.event_id = e.id and r.user_id = ${m.id}) = 'confirmed'
                       and e.ends_at < now() and e.ends_at > now() - make_interval(days => ${L.feedback_days})
                       and not exists (select 1 from community.event_feedback f where f.event_id = e.id and f.user_id = ${m.id})) as v
      from community.events e where e.id = ${eventId}`;
  return fill({ ...(await card(db, m.id, eventId)), ...r!.v });
}

/** `org_events(org)`: drafts, upcoming and past events hosted by this organisation (part 3.4). */
export async function orgEvents(db: Db, me: string | null, orgId: string, fill: Filler): Promise<Row> {
  if (!me || !(await isOrgMember(db, orgId, me))) throw refused("org_not_member");
  const rows = await db<{ id: string; status: string; ends_at: Date }[]>`
    select id::text, status, ends_at from community.events where host_org_id = ${orgId} order by starts_at desc`;
  const all = await cards(db, me, rows.map((r) => r.id));
  const byId = new Map(all.map((c) => [String(c["id"]), c]));
  const now = Date.now();
  const drafts: Row[] = [];
  const upcoming: Row[] = [];
  const past: Row[] = [];
  for (const r of rows) {
    const c = byId.get(r.id);
    if (!c) continue;
    if (r.status === "draft") drafts.push(c);
    else if (r.status === "cancelled" || r.status === "ended" || r.ends_at.getTime() < now) past.push(c);
    else upcoming.push(c);
  }
  return fill({ drafts, upcoming, past });
}
