import { appendEvents, createConsumer, type Consumer, type LoggedEvent, type Logger, type NewEvent } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import type { Tx } from "./db";
import { linkGuests, linkGuestsByHash } from "./guests";
import { fileReleased, memberChanged, publish, registered, termChanged } from "./publish";
import { lockTicket, promoteWaitlist, seatsTaken } from "./registrations";

/**
 * Community's event-fed copies (one consumer, `community.copies`). Each event type has one owning producer role;
 * anything else is logged and dropped. Idempotent throughout.
 *
 * | Event (v1)         | From     | Effect                                                                          |
 * | ------------------ | -------- | ------------------------------------------------------------------------------- |
 * | profile.updated    | people   | a members row: role, university, status, department hash, batch, onboarding; on |
 * |                    |          | finishing onboarding, guest registrations under the confirmed address link       |
 * | friendship.changed | people   | "friends going" on event cards                                                  |
 * | user.deleted       | identity | the user's rows, as the stack's cascades did; user.deletion_confirmed           |
 * | config.changed     | trust    | societies.limits, events.ticket_limits, events.limits and events.guests (staff edit in /ops) |
 */
export const COPIES_CONSUMER = "community.copies";
export const COPY_EVENTS = ["profile.updated", "friendship.changed", "user.deleted", "config.changed", "record.email_claimed", "org.status_changed", "org.member_changed", "ticket.paid", "ticket.refunded"] as const;

const OWNER: Record<(typeof COPY_EVENTS)[number], readonly string[]> = {
  "profile.updated": ["svc_people"],
  "friendship.changed": ["svc_people"],
  "user.deleted": ["svc_identity"],
  "config.changed": ["svc_trust"],
  "record.email_claimed": ["svc_credentials"],
  "org.status_changed": ["svc_market"],
  "org.member_changed": ["svc_market"],
  "ticket.paid": ["svc_billing"],
  "ticket.refunded": ["svc_billing"],
};

/** The settings community keeps a copy of (trust owns them; services/trust/src/domain/config.ts isCopiedKey). */
const CONFIG_KEYS = ["societies.limits", "events.ticket_limits", "events.limits", "events.guests", "events.ticket_fee"];

const id = z.uuid();
const S = {
  profile: z.object({
    user_id: id,
    role: z.string().max(40),
    university_id: id.nullable(),
    department_hash: z.string().max(80).nullable().optional(),
    graduation_year: z.number().int().nullable().optional(),
    status: z.string().max(40),
    onboarding_complete: z.boolean(),
  }),
  friendship: z.object({ user_a: id, user_b: id, friends: z.boolean() }),
  config: z.object({ key: z.string(), version: z.number().int().min(1), value: z.record(z.string(), z.unknown()) }),
  emailClaimed: z.object({ user_id: id, email_hash: z.string().regex(/^[0-9a-f]{64}$/) }),
  orgStatus: z.object({
    org_id: id,
    title: z.string().max(120),
    slug: z.string().max(80),
    logo_path: z.string().max(300).nullable().optional(),
    status: z.string().max(40),
    verified_at: z.string().nullable().optional(),
  }),
  orgMember: z.object({
    user_id: id,
    org_domain: z.string().nullable().optional(),
    org_id: id.nullable().optional(),
    active: z.boolean().optional(),
  }),
  ticketPaid: z.object({
    checkout_id: id,
    registration_id: id,
    event_id: id,
  }),
  ticketRefunded: z.object({
    checkout_id: id,
    registration_id: id,
    event_id: id,
  }),
};

export type CopyOutcome = "applied" | "ignored" | "wrong_producer" | "invalid_payload" | "unknown_type";

/**
 * Confirmed addresses of students finishing onboarding in this batch (identity's EmailsOf, one call per batch, in
 * the consumer's prepare): their guest registrations link to the account (December 2026 rework, part 3.2).
 */
export type EmailsOf = (userIds: string[]) => Promise<Map<string, string>>;

async function onboardingEmails(sql: postgres.Sql, events: readonly LoggedEvent[], emailsOf?: EmailsOf): Promise<Map<string, string>> {
  if (!emailsOf) return new Map();
  const done = [
    ...new Set(
      events
        .filter((e) => e.type === "profile.updated" && e.producer === "svc_people" && e.payload["onboarding_complete"] === true)
        .map((e) => String(e.payload["user_id"] ?? ""))
        .filter((u) => id.safeParse(u).success),
    ),
  ];
  if (done.length === 0) return new Map();
  const already = await sql<{ user_id: string }[]>`select user_id::text from community.members where user_id = any(${done}::uuid[]) and onboarding_complete`;
  const fresh = done.filter((u) => !already.some((a) => a.user_id === u));
  return fresh.length ? emailsOf(fresh.slice(0, 500)) : new Map();
}

/** Applies one event (the consumer's handler; exported for tests and replays). `emails` are prepare's addresses. */
export async function applyCopyEvent(
  tx: Tx,
  event: Pick<LoggedEvent, "type" | "producer" | "payload" | "version" | "subjects">,
  emails: Map<string, string> = new Map(),
): Promise<CopyOutcome> {
  if (event.version !== 1) return "invalid_payload";
  const type = event.type as (typeof COPY_EVENTS)[number];
  if (!(type in OWNER)) return "unknown_type";
  if (!OWNER[type].includes(event.producer)) return "wrong_producer";
  switch (type) {
    case "profile.updated": {
      const r = S.profile.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      const p = r.data;
      const [was] = await tx<{ done: boolean }[]>`select onboarding_complete as done from community.members where user_id = ${p.user_id}`;
      await tx`
        insert into community.members (user_id, role, university_id, department_hash, graduation_year, status, onboarding_complete)
        values (${p.user_id}, ${p.role}, ${p.university_id}, ${p.department_hash ?? null}, ${p.graduation_year ?? null}, ${p.status}, ${p.onboarding_complete})
        on conflict (user_id) do update set role = excluded.role, university_id = excluded.university_id, department_hash = excluded.department_hash,
          graduation_year = excluded.graduation_year, status = excluded.status, onboarding_complete = excluded.onboarding_complete, updated_at = now()`;
      const email = emails.get(p.user_id);
      if (p.onboarding_complete && !was?.done && email && p.role === "student") await linkGuests(tx, p.user_id, email);
      return "applied";
    }
    case "friendship.changed": {
      const r = S.friendship.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      const [a, b] = r.data.user_a < r.data.user_b ? [r.data.user_a, r.data.user_b] : [r.data.user_b, r.data.user_a];
      if (r.data.friends) await tx`insert into community.friendships (user_id_a, user_id_b) values (${a}, ${b}) on conflict do nothing`;
      else await tx`delete from community.friendships where user_id_a = ${a} and user_id_b = ${b}`;
      return "applied";
    }
    case "user.deleted": {
      const user = event.subjects[0] ?? (typeof event.payload["user_id"] === "string" ? event.payload["user_id"] : null);
      if (!user || !id.safeParse(user).success) return "invalid_payload";
      await deleteUser(tx, user);
      return "applied";
    }
    case "config.changed": {
      const r = S.config.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      if (!CONFIG_KEYS.includes(r.data.key)) return "applied";
      await tx`
        insert into community.config (key, version, value) values (${r.data.key}, ${r.data.version}, ${JSON.stringify(r.data.value)}::text::jsonb)
        on conflict (key) do update set version = excluded.version, value = excluded.value, updated_at = now()
         where community.config.version < excluded.version`;
      return "applied";
    }
    case "record.email_claimed": {
      const r = S.emailClaimed.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      await linkGuestsByHash(tx, r.data.user_id, r.data.email_hash);
      return "applied";
    }
    case "org.status_changed": {
      const r = S.orgStatus.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      const p = r.data;
      await tx`
        insert into community.organizations (org_id, name, slug, logo_path, status, verified_at)
        values (${p.org_id}, ${p.title}, ${p.slug}, ${p.logo_path ?? null}, ${p.status}, ${p.verified_at ? new Date(p.verified_at) : null})
        on conflict (org_id) do update
          set name = excluded.name, slug = excluded.slug, logo_path = excluded.logo_path,
              status = excluded.status, verified_at = excluded.verified_at, updated_at = now()`;
      return "applied";
    }
    case "org.member_changed": {
      const r = S.orgMember.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      const p = r.data;
      const active = p.active ?? (p.org_domain !== null && p.org_domain !== undefined);
      if (active && p.org_id) {
        await tx`
          insert into community.org_members (org_id, user_id)
          values (${p.org_id}, ${p.user_id})
          on conflict (org_id, user_id) do update set updated_at = now()`;
      } else if (p.org_id) {
        await tx`delete from community.org_members where org_id = ${p.org_id} and user_id = ${p.user_id}`;
      } else {
        await tx`delete from community.org_members where user_id = ${p.user_id}`;
      }
      return "applied";
    }
    case "ticket.paid": {
      const r = S.ticketPaid.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      const p = r.data;
      const [reg] = await tx<{ id: string; event_id: string; society_id: string | null; user_id: string | null; ticket_type_id: string | null; status: string }[]>`
        select r.id::text, r.event_id::text, e.society_id::text, r.user_id::text, r.ticket_type_id::text, r.status
          from community.event_registrations r
          join community.events e on e.id = r.event_id
         where r.id = ${p.registration_id} and r.event_id = ${p.event_id}
         for update of r`;
      if (!reg) return "ignored";
      if (reg.status === "confirmed") return "applied";
      // Check capacity if the hold had already expired; confirm if seat is still held or free.
      let canConfirm = reg.status === "held";
      if (!canConfirm && reg.ticket_type_id) {
        const t = await lockTicket(tx, reg.ticket_type_id);
        if (t && (await seatsTaken(tx, t.id)) < t.capacity) canConfirm = true;
      }
      if (!canConfirm) return "applied";
      await tx`
        update community.event_registrations
           set status = 'confirmed', hold_expires_at = null, decided_at = coalesce(decided_at, now()), gateway_checkout_id = ${p.checkout_id}
         where id = ${reg.id}`;
      await publish(tx, [
        registered({ id: reg.id, event_id: reg.event_id, society_id: reg.society_id, user_id: reg.user_id, status: "confirmed", waitlist_position: null }, reg.status, "paid", true, null),
      ]);
      return "applied";
    }
    case "ticket.refunded": {
      const r = S.ticketRefunded.safeParse(event.payload);
      if (!r.success) return "invalid_payload";
      const p = r.data;
      const [reg] = await tx<{ id: string; event_id: string; society_id: string | null; user_id: string | null; ticket_type_id: string | null; status: string }[]>`
        select r.id::text, r.event_id::text, e.society_id::text, r.user_id::text, r.ticket_type_id::text, r.status
          from community.event_registrations r
          join community.events e on e.id = r.event_id
         where r.id = ${p.registration_id} and r.event_id = ${p.event_id}
         for update of r`;
      if (!reg || reg.status === "cancelled") return "applied";
      const t = reg.ticket_type_id ? await lockTicket(tx, reg.ticket_type_id) : undefined;
      await tx`
        update community.event_registrations
           set status = 'cancelled', cancelled_at = now(), waitlist_position = null, hold_expires_at = null
         where id = ${reg.id}`;
      await publish(tx, [
        registered({ id: reg.id, event_id: reg.event_id, society_id: reg.society_id, user_id: reg.user_id, status: "cancelled", waitlist_position: null }, reg.status, "cancelled", true, null),
      ]);
      if (t) await promoteWaitlist(tx, t.id);
      return "applied";
    }
  }
}

/**
 * user.deleted, as the stack's cascades from auth.users did: the user's memberships (a president's society keeps
 * its other members; its president seat is empty until staff act, as on the stack), terms, invites, requests,
 * follows, applications, registrations, check-ins, results, hours, feedback, staff seats and payments (their
 * receipts released to media). Societies the user created stay (created_by on the stack was set null) and their
 * requests go (they cascaded from the account).
 */
export async function deleteUser(tx: Tx, userId: string): Promise<void> {
  const events: NewEvent[] = [];
  const memberships = await tx<{ society_id: string }[]>`delete from community.society_members where user_id = ${userId} returning society_id::text`;
  events.push(...memberships.map((m) => memberChanged(m.society_id, userId, null, null)));
  const terms = await tx<{ id: string; society_id: string; user_id: string; role: string; term_start: string; term_end: string; confirmed_by: string | null }[]>`
    delete from community.society_terms where user_id = ${userId} and ended_at is null
    returning id::text, society_id::text, user_id::text, role, term_start::text, term_end::text, confirmed_by::text`;
  events.push(...terms.map((t) => termChanged(t, "ended")));
  await tx`delete from community.society_terms where user_id = ${userId}`;
  await tx`update community.society_terms set confirmed_by = null, confirmed_at = null where confirmed_by = ${userId}`;
  await tx`delete from community.society_invites where invitee_id = ${userId}`;
  await tx`update community.society_invites set invited_by = null where invited_by = ${userId}`;
  await tx`delete from community.society_join_requests where user_id = ${userId}`;
  await tx`delete from community.society_follows where user_id = ${userId}`;
  const proofs = await tx<{ proof_path: string | null }[]>`delete from community.society_requests where requester_id = ${userId} returning proof_path`;
  for (const p of proofs) events.push(...fileReleased("society-documents", p.proof_path, userId));
  await tx`update community.societies set created_by = null where created_by = ${userId}`;
  await tx`update community.societies set verified_by = null where verified_by = ${userId}`;
  await tx`update community.society_requests set claimed_by = null where claimed_by = ${userId}`;
  await tx`delete from community.induction_applications where applicant_id = ${userId}`;
  await tx`update community.induction_applications set decided_by = null where decided_by = ${userId}`;
  await tx`update community.induction_rounds set created_by = null where created_by = ${userId}`;
  const receipts = await tx<{ receipt_path: string | null }[]>`delete from community.event_payments where user_id = ${userId} returning receipt_path`;
  for (const r of receipts) events.push(...fileReleased("event-receipts", r.receipt_path, userId));
  await tx`update community.event_payments set decided_by = null where decided_by = ${userId}`;
  await tx`delete from community.event_checkins where user_id = ${userId}`;
  await tx`update community.event_checkins set checked_in_by = null where checked_in_by = ${userId}`;
  await tx`update community.event_checkins set removed_by = null where removed_by = ${userId}`;
  await tx`delete from community.event_registrations where user_id = ${userId}`;
  await tx`update community.event_registrations set added_by = null where added_by = ${userId}`;
  await tx`delete from community.event_results where user_id = ${userId}`;
  await tx`delete from community.volunteer_logs where user_id = ${userId}`;
  await tx`delete from community.event_feedback where user_id = ${userId}`;
  await tx`delete from community.event_staff where user_id = ${userId}`;
  await tx`update community.event_teams set captain_id = null where captain_id = ${userId}`;
  await tx`update community.event_email_attendees set claimed_by = null where claimed_by = ${userId}`;
  await tx`update community.event_messages set sender_id = null where sender_id = ${userId}`;
  await tx`update community.events set created_by = null where created_by = ${userId}`;
  await tx`update community.society_payment_methods set proposed_by = null where proposed_by = ${userId}`;
  await tx`update community.society_payment_methods set confirmed_by = null where confirmed_by = ${userId}`;
  await tx`update community.society_audit_log set actor_id = null where actor_id = ${userId}`;
  await tx`delete from community.members where user_id = ${userId}`;
  await tx`delete from community.friendships where user_id_a = ${userId} or user_id_b = ${userId}`;
  events.push({ type: "user.deletion_confirmed", subjects: [userId], payload: { user_id: userId } });
  await appendEvents(tx, events);
}

export function copiesConsumer(options: { sql: postgres.Sql; logger?: Logger; pollMs?: number; emailsOf?: EmailsOf }): Consumer {
  return createConsumer({
    sql: options.sql,
    name: COPIES_CONSUMER,
    types: COPY_EVENTS,
    pollMs: options.pollMs,
    logger: options.logger,
    prepare: (events) => onboardingEmails(options.sql, events, options.emailsOf),
    handle: async (tx, event, emails) => {
      const outcome = await applyCopyEvent(tx, event, emails);
      if (outcome !== "applied" && outcome !== "ignored") options.logger?.warn("copies.skipped", { action: `consume.${event.type}`, outcome: "skipped", error_code: outcome });
    },
  });
}
