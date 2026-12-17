import { createHash } from "node:crypto";
import { rateLimit, uuidv7 } from "@skilient/platform";
import { eventWindowBlock, guestBlockReason, guestRule } from "../domain/events";
import { guestHolder, MANAGE } from "../domain/ticket";
import { refused, refusedWith } from "../refusals";
import type { ResolvedEmail } from "./checkin";
import { event as eventRow, guestLimits, type Db, type Filler, type Row, type Tx } from "./db";
import { isPaid } from "./events";
import { publish, registered } from "./publish";
import { checkAnswers, lockTicket, nextWaitlistPosition, promoteWaitlist, seatsTaken } from "./registrations";
import type { Tickets } from "./tickets";

/**
 * Guests: people without an account who register for an event by email (December 2026 rework, part 3.2;
 * docs/scope-2026-12-rework.md sections 5.1 to 5.3). A guest is an email attendee with a name; their registration
 * points at the attendee instead of a user, and takes its seat under the ticket type's row lock like any other.
 * The 6-digit code that proves the address is identity's (SendAddressCode, CheckAddressCode). Their ticket page
 * opens with a token derived from the event's secret (never stored). Check-in is an email check-in, so close-out
 * lists them under walk_ins and credentials holds their entries for a claim. When a guest finishes onboarding with
 * the same address, their registrations gain the user id (`linkGuests`). Names and addresses go `keep_days` after
 * the event (`eraseGuests`).
 */

const sha = (s: string) => createHash("sha256").update(s, "utf8").digest("hex");

/** Who hosts, for a page without placeholders the visitor can't open: the society, or the student's name. */
const HOST = `case when e.society_id is not null then jsonb_build_object('type', 'society', 'name', s.name, 'logo_path', s.logo_path)
                 when e.host_user_id is not null then jsonb_build_object('type', 'user', 'name', '$name:' || e.host_user_id, 'avatar', '$avatar:' || e.host_user_id)
                 when e.host_org_id is not null then coalesce(
                   (select jsonb_build_object('type', 'org', 'name', o.name, 'slug', o.slug, 'logo_path', o.logo_path, 'verified', o.status = 'verified')
                      from community.organizations o where o.org_id = e.host_org_id),
                   jsonb_build_object('type', 'org'))
                 else jsonb_build_object('type', e.host_type) end`;

/**
 * `public_event(id)`: what a signed-out visitor sees. A public event shows its whole page; any other a teaser (title,
 * cover, when, host, university). `guests` says which addresses may register without an account: any, any
 * university's, those universities', or none.
 */
export async function publicEvent(db: Db, eventId: string, fill: Filler): Promise<Row> {
  const e = await eventRow(db, eventId);
  if (!e || e.status === "draft") throw refused("event_not_found");
  const paid = await isPaid(db, eventId);
  const rule = guestRule(e);
  const guests = rule.kind === "none" || e.team_max !== null || paid ? "none" : rule.kind;
  const full = e.eligibility.scope === "public";
  const [n] = await db<{ now: Date }[]>`select now()`;
  const window = eventWindowBlock(e, n!.now);
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', e.id, 'title', e.title, 'type', e.type, 'status', e.status, 'starts_at', e.starts_at, 'ends_at', e.ends_at,
      'cover_path', e.cover_path, 'host', ${db.unsafe(HOST)}, 'university', '$university:' || e.university_id,
      'scope', e.eligibility ->> 'scope', 'public', ${full}::boolean, 'online', e.link is not null,
      'cancel_reason', e.cancel_reason,
      'description', case when ${full}::boolean then e.description end,
      'location', case when ${full}::boolean then e.location end,
      'sessions', case when ${full}::boolean then coalesce((select jsonb_agg(jsonb_build_object('title', x.title, 'starts_at', x.starts_at, 'ends_at', x.ends_at) order by x.position)
                                                             from community.event_sessions x where x.event_id = e.id), '[]'::jsonb) end,
      'approval_mode', e.approval_mode,
      'guests', ${guests}::text,
      'guest_universities', case when ${guests}::text = 'universities' then (select jsonb_agg('$university:' || u) from jsonb_array_elements_text(${db.json(rule.kind === "universities" ? rule.ids : [])}::jsonb) u) end,
      'registration_open', ${window === null}::boolean, 'block_reason', ${window?.text ?? null}::text,
      'ticket_types', case when ${guests}::text <> 'none' then coalesce((select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name,
                                                    'left', greatest(t.capacity - (select count(*) from community.event_registrations g
                                                                                    where g.ticket_type_id = t.id and g.status in ('confirmed', 'held')), 0)) order by t.position)
                                         from community.event_ticket_types t where t.event_id = e.id and t.price_pkr is null), '[]'::jsonb) end,
      'questions', case when ${guests}::text <> 'none' then coalesce((select jsonb_agg(jsonb_build_object('position', q.position, 'label', q.label, 'kind', q.kind, 'options', q.options, 'required', q.required) order by q.position)
                                    from community.event_questions q where q.event_id = e.id), '[]'::jsonb) end) as v
      from community.events e left join community.societies s on s.id = e.society_id where e.id = ${eventId}`;
  return fill(r!.v);
}

export interface GuestForm {
  event_id: string;
  name: string;
  email: string;
  ticket_type_id: string;
  answers: unknown[];
  /** The visitor's network, hashed by web; null when unknown. */
  network: string | null;
}

/**
 * Checks a guest's form before the code goes out: the event takes guests with this address (identity's
 * ResolveEmails says which universities own its domain and whether an account holds it), the form is complete,
 * and the limits per address and per network. Returns the event's title for the code's email.
 */
export async function checkGuestForm(tx: Tx, p: GuestForm, resolved: ResolvedEmail): Promise<{ title: string }> {
  const e = await eventRow(tx, p.event_id);
  if (!e || e.status === "draft") throw refused("event_not_found");
  const paid = await isPaid(tx, e.id);
  const [n] = await tx<{ now: Date }[]>`select now()`;
  const block = guestBlockReason({ ...e, paid }, resolved.university_ids, n!.now);
  if (block) throw refusedWith(block.reason, ...block.values);
  if (resolved.user_id) throw refused("guest_has_account");
  const [prev] = await tx<{ status: string }[]>`
    select r.status from community.event_registrations r join community.event_email_attendees a on a.id = r.email_attendee_id
     where r.event_id = ${e.id} and a.email = ${p.email}`;
  if (prev && prev.status !== "cancelled") throw refused("already_registered");
  const [t] = await tx<{ id: string }[]>`select id::text from community.event_ticket_types where id = ${p.ticket_type_id} and event_id = ${e.id} and price_pkr is null`;
  if (!t) throw refused("pick_ticket_type");
  const questions = await tx<{ position: number; label: string; required: boolean }[]>`
    select position, label, required from community.event_questions where event_id = ${e.id} order by position`;
  checkAnswers(questions, p.answers);
  const L = await guestLimits(tx);
  if (!(await rateLimit(tx, `guest_form:${sha(p.email)}`, L.per_email_hour, 3600))) throw refused("rate_limited");
  if (p.network && !(await rateLimit(tx, `guest_form_net:${p.network}`, L.per_network_hour, 3600))) throw refused("rate_limited");
  return { title: e.title };
}

/** Keeps the form until the code is entered (identity's challenge, 15 minutes); a newer form replaces it. */
export async function holdGuestForm(tx: Tx, p: GuestForm, challengeId: string): Promise<string> {
  await tx`delete from community.guest_codes where (event_id = ${p.event_id} and email = ${p.email}) or expires_at < now()`;
  const id = uuidv7();
  await tx`
    insert into community.guest_codes (id, event_id, email, name, ticket_type_id, answers, challenge_id, expires_at)
    values (${id}, ${p.event_id}, ${p.email}, ${p.name}, ${p.ticket_type_id}, ${JSON.stringify(p.answers)}::text::jsonb, ${challengeId}, now() + interval '15 minutes')`;
  return id;
}

export interface HeldForm {
  id: string;
  event_id: string;
  email: string;
  name: string;
  ticket_type_id: string;
  answers: unknown[];
  challenge_id: string;
}

/** The form waiting for its code, or null once it expired or was used. */
export async function heldForm(db: Db, pendingId: string): Promise<HeldForm | null> {
  const [f] = await db<HeldForm[]>`
    select id::text, event_id::text, email, name, ticket_type_id::text, answers, challenge_id::text
      from community.guest_codes where id = ${pendingId} and expires_at > now()`;
  return f ?? null;
}

/**
 * `register_guest`: once identity has checked the code, the seat is taken under the ticket type's lock, exactly as
 * a student's (confirmed, pending for approval, or the waitlist). Rules that could have changed since the form was
 * checked are checked again.
 */
export async function registerGuest(tx: Tx, f: HeldForm, signer: Tickets): Promise<{ status: string; waitlist_position: number | null; token: string }> {
  const e = await eventRow(tx, f.event_id);
  if (!e || e.status === "draft") throw refused("event_not_found");
  const [n] = await tx<{ now: Date }[]>`select now()`;
  const window = eventWindowBlock(e, n!.now);
  if (window) throw refusedWith(window.reason, ...window.values);
  await tx`delete from community.guest_codes where id = ${f.id}`;
  const t = await lockTicket(tx, f.ticket_type_id, e.id);
  if (!t || t.price_pkr !== null) throw refused("pick_ticket_type");
  const [a] = await tx<{ id: string }[]>`
    insert into community.event_email_attendees (id, event_id, email, name) values (${uuidv7()}, ${e.id}, ${f.email}, ${f.name})
    on conflict (event_id, email) do update set name = excluded.name returning id::text`;
  const [prev] = await tx<{ id: string; status: string }[]>`
    select id::text, status from community.event_registrations where event_id = ${e.id} and email_attendee_id = ${a!.id}`;
  if (prev && prev.status !== "cancelled") throw refused("already_registered");
  let status: string;
  let position: number | null = null;
  if (e.approval_mode === "manual") status = "pending";
  else if ((await seatsTaken(tx, t.id)) < t.capacity) status = "confirmed";
  else {
    status = "waitlisted";
    position = await nextWaitlistPosition(tx, t.id);
  }
  const [r] = await tx<{ id: string }[]>`
    insert into community.event_registrations (id, event_id, user_id, email_attendee_id, ticket_type_id, status, waitlist_position, answers, registered_at)
    values (${uuidv7()}, ${e.id}, null, ${a!.id}, ${t.id}, ${status}, ${position}, ${JSON.stringify(f.answers)}::text::jsonb, now())
    on conflict (event_id, email_attendee_id) where email_attendee_id is not null do update
      set ticket_type_id = excluded.ticket_type_id, status = excluded.status, waitlist_position = excluded.waitlist_position,
          answers = excluded.answers, registered_at = now(), cancelled_at = null, checked_in_at = null, reminded_at = null,
          reminded_1h_at = null, decided_at = null, emails_off = false
    returning id::text`;
  await publish(tx, [registered({ id: r!.id, event_id: e.id, society_id: e.society_id, user_id: null, status, waitlist_position: position }, prev?.status ?? null, "registered", false, null)]);
  return { status, waitlist_position: position, token: await signer.manageToken(tx, e.id, r!.id, a!.id) };
}

interface GuestRow {
  id: string;
  event_id: string;
  user_id: string | null;
  attendee_id: string;
  status: string;
  ticket_type_id: string | null;
}

/** The guest registration a token opens, or a refusal (the same one for a bad token and a missing row). */
async function byToken(db: Db, token: string, signer: Tickets, lock = false): Promise<GuestRow> {
  const m = MANAGE.exec(token.trim());
  if (!m) throw refused("guest_ticket_not_found");
  const [r] = lock
    ? await db<GuestRow[]>`
        select id::text, event_id::text, user_id::text, email_attendee_id::text as attendee_id, status, ticket_type_id::text
          from community.event_registrations where id = ${m[1]!} and email_attendee_id is not null for update`
    : await db<GuestRow[]>`
        select id::text, event_id::text, user_id::text, email_attendee_id::text as attendee_id, status, ticket_type_id::text
          from community.event_registrations where id = ${m[1]!} and email_attendee_id is not null`;
  if (!r || !(await signer.manageMatches(db, r.event_id, r.id, r.attendee_id, token.trim()))) throw refused("guest_ticket_not_found");
  const [a] = await db<{ erased: boolean }[]>`select erased_at is not null as erased from community.event_email_attendees where id = ${r.attendee_id}`;
  if (!a || a.erased) throw refused("guest_ticket_not_found");
  return r;
}

/** `guest_ticket(token)`: the guest's ticket page, with the signed QR once confirmed and the online link. */
export async function guestTicket(db: Db, token: string, signer: Tickets, fill: Filler): Promise<Row> {
  const g = await byToken(db, token, signer);
  const e = (await eventRow(db, g.event_id))!;
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'id', e.id, 'title', e.title, 'type', e.type, 'event_status', e.status, 'starts_at', e.starts_at, 'ends_at', e.ends_at,
      'cover_path', e.cover_path, 'host', ${db.unsafe(HOST)}, 'location', e.location,
      'link', case when r.status = 'confirmed' then e.link end, 'cancel_reason', e.cancel_reason,
      'sessions', coalesce((select jsonb_agg(jsonb_build_object('title', x.title, 'starts_at', x.starts_at, 'ends_at', x.ends_at) order by x.position)
                              from community.event_sessions x where x.event_id = e.id), '[]'::jsonb),
      'status', r.status, 'waitlist_position', r.waitlist_position, 'emails_off', r.emails_off, 'name', a.name, 'email', a.email,
      'ticket_type', (select t.name from community.event_ticket_types t where t.id = r.ticket_type_id),
      'linked', r.user_id is not null,
      'checked_in', exists (select 1 from community.event_checkins c where c.email_attendee_id = a.id and c.removed_at is null),
      'can_cancel', r.status not in ('cancelled', 'declined') and e.status in ('published', 'live')
                    and not exists (select 1 from community.event_checkins c where c.email_attendee_id = a.id and c.removed_at is null)) as v
      from community.event_registrations r join community.events e on e.id = r.event_id join community.event_email_attendees a on a.id = r.email_attendee_id
      left join community.societies s on s.id = e.society_id
     where r.id = ${g.id}`;
  const confirmed = g.status === "confirmed" && e.status !== "cancelled";
  const holder = guestHolder(g.attendee_id);
  return fill({
    ...r!.v,
    payload: confirmed ? await signer.payload(db, e.id, g.id, holder) : null,
    code: confirmed ? await signer.shortCode(db, e.id, g.id, holder) : null,
  });
}

/** `update_guest_registration(token, action)`: cancel (frees the seat, promotes the waitlist), or emails off and on. */
export async function updateGuest(tx: Tx, token: string, action: "cancel" | "emails_off" | "emails_on", signer: Tickets): Promise<string> {
  const g = await byToken(tx, token, signer, true);
  if (action !== "cancel") {
    await tx`update community.event_registrations set emails_off = ${action === "emails_off"} where id = ${g.id}`;
    return g.status;
  }
  if (g.status === "cancelled") return g.status;
  const [c] = await tx<{ x: boolean }[]>`select exists (select 1 from community.event_checkins where email_attendee_id = ${g.attendee_id} and removed_at is null) as x`;
  if (c!.x) throw refused("already_checked_in");
  const e = (await eventRow(tx, g.event_id))!;
  if (!["published", "live"].includes(e.status)) throw refusedWith("block_ended");
  const t = g.ticket_type_id ? await lockTicket(tx, g.ticket_type_id) : undefined;
  await tx`update community.event_registrations set status = 'cancelled', cancelled_at = now(), waitlist_position = null, hold_expires_at = null where id = ${g.id}`;
  await publish(tx, [registered({ id: g.id, event_id: g.event_id, society_id: e.society_id, user_id: g.user_id, status: "cancelled", waitlist_position: null }, g.status, "cancelled", false, null)]);
  if (t) await promoteWaitlist(tx, t.id);
  return "cancelled";
}

/** `guest_contacts(registrations)`: notify's read for guests' emails. Erased guests are left out. */
export async function guestContacts(db: Db, registrationIds: readonly string[], signer: Tickets, fill: Filler): Promise<Row[]> {
  if (registrationIds.length === 0) return [];
  const rows = await db<{ v: Row & { attendee_id: string; event_id: string; registration_id: string } }[]>`
    select jsonb_build_object(
      'registration_id', r.id, 'event_id', e.id, 'attendee_id', a.id, 'email', a.email, 'name', a.name, 'event_title', e.title,
      'starts_at', e.starts_at, 'ends_at', e.ends_at, 'location', e.location, 'link', case when r.status = 'confirmed' then e.link end,
      'host', ${db.unsafe(HOST)}, 'status', r.status, 'waitlist_position', r.waitlist_position, 'emails_off', r.emails_off,
      'event_cancelled', e.status = 'cancelled') as v
      from community.event_registrations r join community.events e on e.id = r.event_id
      join community.event_email_attendees a on a.id = r.email_attendee_id
      left join community.societies s on s.id = e.society_id
     where r.id = any(${[...registrationIds]}::uuid[]) and a.email is not null`;
  const out: Row[] = [];
  for (const { v } of rows) out.push({ ...v, token: await signer.manageToken(db, v.event_id, v.registration_id, v.attendee_id) });
  return fill(out);
}

/**
 * When a guest finishes onboarding with the same address (their confirmed email, identity's EmailsOf), their
 * registrations gain the user id, so /me/tickets shows them; the attendee keeps the address until erased, so the
 * emailed ticket still scans. A registration the student already holds for that event is left alone.
 */
export async function linkGuests(tx: Tx, userId: string, email: string): Promise<number> {
  const address = email.trim().toLowerCase();
  await tx`update community.event_email_attendees set claimed_by = ${userId} where email = ${address} and claimed_by is null`;
  const linked = await tx`
    update community.event_registrations r set user_id = ${userId}
      from community.event_email_attendees a
     where a.id = r.email_attendee_id and a.email = ${address} and r.user_id is null
       and not exists (select 1 from community.event_registrations x where x.event_id = r.event_id and x.user_id = ${userId})`;
  return linked.count;
}

/**
 * Links guest registrations when a student claims certificates using another verified email (December 2026 rework,
 * part 3.3; `record.email_claimed` carries only the SHA-256 hash of the trimmed lower-case address, never raw PII).
 */
export async function linkGuestsByHash(tx: Tx, userId: string, hash: string): Promise<number> {
  await tx`
    update community.event_email_attendees
       set claimed_by = ${userId}
     where email is not null and claimed_by is null
       and encode(sha256(convert_to(email, 'utf8')), 'hex') = ${hash}`;
  const linked = await tx`
    update community.event_registrations r set user_id = ${userId}
      from community.event_email_attendees a
     where a.id = r.email_attendee_id and a.email is not null and r.user_id is null
       and encode(sha256(convert_to(a.email, 'utf8')), 'hex') = ${hash}
       and not exists (select 1 from community.event_registrations x where x.event_id = r.event_id and x.user_id = ${userId})`;
  return linked.count;
}

/**
 * Erases guests' names and addresses `keep_days` after their event (daily, from event-closeout): the attendee row
 * stays, so headcounts and check-ins keep their history. Codes nobody entered go too.
 */
export async function eraseGuests(tx: Tx): Promise<number> {
  const L = await guestLimits(tx);
  const gone = await tx`
    update community.event_email_attendees a set email = null, name = null, erased_at = now()
      from community.events e
     where e.id = a.event_id and a.erased_at is null and e.ends_at < now() - make_interval(days => ${L.keep_days})`;
  const codes = await tx`delete from community.guest_codes where expires_at < now() - interval '1 day'`;
  return gone.count + codes.count;
}
