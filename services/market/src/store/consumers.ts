import { createConsumer, type Consumer, type LoggedEvent, type Logger, type NewEvent } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import { caseDecided } from "./comms";
import { publish, type Tx } from "./db";
import { fileReleased, memberChanged } from "./orgs";
import { applyOrgLimits, LIMIT_KEYS } from "./limits";
import { dropFromIndex } from "./talent";
import { seatChanged } from "./uni";

/**
 * Market's event-fed copies (one consumer, `market.copies`). Each event type has one owning producer role; anything
 * else is logged and dropped. Idempotent throughout. Payloads carry ids, enums and flags only.
 *
 * | Event (v1)              | From     | Effect                                                                           |
 * | ----------------------- | -------- | -------------------------------------------------------------------------------- |
 * | profile.updated         | people   | members: role, university, department, cohort, status, recruiter flags           |
 * | user.deleted            | identity | the user's rows, as the stack's cascades did; user.deletion_confirmed             |
 * | sanction.changed        | trust    | an organisation's throttle or suspension                                          |
 * | config.changed          | trust    | recruit.limits, openings.limits, marketing.stats_min                              |
 * | config.portals_changed  | trust    | portals.enabled                                                                   |
 * | case.resolved           | trust    | a university hide restored or removed (university_hide_decided)                  |
 * | entitlement.changed     | billing  | grants for organisations, universities and users (W12)                            |
 * | event.updated           | community| Openings' society events                                                          |
 * | induction.changed       | community| Openings' induction rounds                                                        |
 */
export const COPIES_CONSUMER = "market.copies";
export const COPY_EVENTS = [
  "profile.updated",
  "user.deleted",
  "sanction.changed",
  "config.changed",
  "config.portals_changed",
  "case.resolved",
  "entitlement.changed",
  "job.sponsored",
  "event.updated",
  "induction.changed",
] as const;

const OWNER: Record<(typeof COPY_EVENTS)[number], readonly string[]> = {
  "profile.updated": ["svc_people"],
  "user.deleted": ["svc_identity"],
  "sanction.changed": ["svc_trust"],
  "config.changed": ["svc_trust"],
  "config.portals_changed": ["svc_trust"],
  "case.resolved": ["svc_trust"],
  "entitlement.changed": ["svc_billing"],
  "job.sponsored": ["svc_billing"],
  "event.updated": ["svc_community"],
  "induction.changed": ["svc_community"],
};

const id = z.uuid();
const ts = z.string().nullable().optional();
const S = {
  profile: z.object({
    user_id: id,
    role: z.string().max(40),
    university_id: id.nullable(),
    department_id: id.nullable().optional(),
    department_hash: z.string().max(80).nullable().optional(),
    graduation_year: z.number().int().nullable().optional(),
    visibility: z.string().max(40).optional(),
    status: z.string().max(40),
    onboarding_complete: z.boolean(),
    recruiter_visible: z.boolean().optional(),
    looking_for: z.array(z.string().max(40)).max(20).optional(),
    availability: z.array(z.string().max(40)).max(10).optional(),
    remote_ok: z.boolean().optional(),
  }),
  sanction: z.object({ sanction_id: id, user_id: id.nullable().optional(), org_id: id.nullable().optional(), kind: z.string().max(20), until: ts, per_day: z.number().int().nullable().optional(), lifted: z.boolean().optional() }),
  config: z.object({ key: z.string().max(80), version: z.number().int().optional(), value: z.unknown() }),
  portals: z.object({ recruiter: z.boolean(), university: z.boolean(), faculty: z.boolean() }),
  resolved: z.object({ case_id: id, staff_id: id.nullable().optional(), action: z.string().max(40).nullable().optional() }),
  sponsored: z.object({ job_id: id, org_id: id, until: z.string().max(40).nullable() }),
  entitlement: z.object({ subject_id: id, key: z.string().max(80), value: z.unknown(), period_start: z.string().max(40).nullable().optional() }),
  event: z.object({ event_id: id, society_id: id.nullable().optional(), university_id: id.nullable().optional(), status: z.string().max(20), starts_at: ts, paid: z.boolean().optional() }),
  induction: z.object({ round_id: id, society_id: id.nullable().optional(), university_id: id.nullable().optional(), status: z.string().max(20), deadline: ts }),
};
const COPIED_KEYS = ["recruit.limits", "openings.limits", "marketing.stats_min"];

export type CopyOutcome = "applied" | "ignored" | "wrong_producer" | "invalid_payload" | "unknown_type";

/** Applies one event (the consumer's handler; exported for tests and replays). */
export async function applyCopyEvent(tx: Tx, event: Pick<LoggedEvent, "type" | "producer" | "payload" | "version" | "subjects">): Promise<CopyOutcome> {
  if (event.version !== 1) return "invalid_payload";
  const type = event.type as (typeof COPY_EVENTS)[number];
  if (!(type in OWNER)) return "unknown_type";
  if (!OWNER[type].includes(event.producer)) return "wrong_producer";
  const parse = <T>(s: z.ZodType<T>): T | null => {
    const r = s.safeParse(event.payload);
    return r.success ? r.data : null;
  };
  switch (type) {
    case "profile.updated": {
      const p = parse(S.profile);
      if (!p) return "invalid_payload";
      const [before] = await tx<{ recruiter_visible: boolean }[]>`select recruiter_visible from market.members where user_id = ${p.user_id}`;
      await tx`
        insert into market.members (user_id, role, university_id, department_id, department_hash, graduation_year, visibility, status, onboarding_complete,
                                    recruiter_visible, looking_for, availability, remote_ok)
        values (${p.user_id}, ${p.role}, ${p.university_id}, ${p.department_id ?? null}, ${p.department_hash ?? null}, ${p.graduation_year ?? null},
                ${p.visibility ?? "university"}, ${p.status}, ${p.onboarding_complete}, ${p.recruiter_visible ?? false}, ${p.looking_for ?? []}::text[],
                ${p.availability ?? []}::text[], ${p.remote_ok ?? false})
        on conflict (user_id) do update set role = excluded.role, university_id = excluded.university_id, department_id = excluded.department_id,
          department_hash = excluded.department_hash, graduation_year = excluded.graduation_year, visibility = excluded.visibility, status = excluded.status,
          onboarding_complete = excluded.onboarding_complete, recruiter_visible = excluded.recruiter_visible, looking_for = excluded.looking_for,
          availability = excluded.availability, remote_ok = excluded.remote_ok, updated_at = now()`;
      // profile_talent_sync: a student who stops being findable leaves the index now (the refresh job adds them back);
      // shortlist entries stay, hidden until the student is visible again.
      const visible = p.role === "student" && (p.recruiter_visible ?? false) && p.onboarding_complete && ["active", "graduate"].includes(p.status) && p.university_id !== null;
      if (!visible) await dropFromIndex(tx, p.user_id);
      else await tx`update market.talent_index set graduation_year = ${p.graduation_year ?? null}, university_id = ${p.university_id}, looking_for = ${p.looking_for ?? []}::text[] where student_id = ${p.user_id}`;
      if (before && before.recruiter_visible !== (p.recruiter_visible ?? false))
        await tx`update market.shortlist_items set hidden = ${!(p.recruiter_visible ?? false)} where student_id = ${p.user_id}`;
      return "applied";
    }
    case "user.deleted": {
      const user = event.subjects[0] ?? (typeof event.payload["user_id"] === "string" ? event.payload["user_id"] : null);
      if (!user || !id.safeParse(user).success) return "invalid_payload";
      await deleteUser(tx, user);
      return "applied";
    }
    case "sanction.changed": {
      const p = parse(S.sanction);
      if (!p) return "invalid_payload";
      if (!p.org_id && !p.user_id) return "ignored";
      await tx`
        insert into market.sanctions (sanction_id, user_id, org_id, kind, until, per_day, lifted)
        values (${p.sanction_id}, ${p.org_id ? null : (p.user_id ?? null)}, ${p.org_id ?? null}, ${p.kind}, ${p.until ?? null}, ${p.per_day ?? null}, ${p.lifted ?? false})
        on conflict (sanction_id) do update set kind = excluded.kind, until = excluded.until, per_day = excluded.per_day, lifted = excluded.lifted, updated_at = now()`;
      return "applied";
    }
    case "config.changed": {
      const p = parse(S.config);
      if (!p || !COPIED_KEYS.includes(p.key)) return "ignored";
      await tx`
        insert into market.config (key, value, version) values (${p.key}, ${JSON.stringify(p.value)}::text::jsonb, ${p.version ?? 1})
        on conflict (key) do update set value = excluded.value, version = excluded.version, updated_at = now() where market.config.version <= excluded.version`;
      return "applied";
    }
    case "config.portals_changed": {
      const p = parse(S.portals);
      if (!p) return "invalid_payload";
      await tx`update market.config set value = ${JSON.stringify(p)}::text::jsonb, updated_at = now() where key = 'portals.enabled'`;
      return "applied";
    }
    case "case.resolved": {
      const p = parse(S.resolved);
      if (!p) return "invalid_payload";
      const [h] = await tx<{ target_type: string; target_id: string }[]>`select target_type, target_id::text from market.university_hides where case_id = ${p.case_id} limit 1`;
      if (!h) return "ignored";
      const status = p.action === "dismiss" ? "dismissed" : p.action === "warn" ? "warned" : "actioned";
      await caseDecided(tx, { targetType: h.target_type, targetId: h.target_id, status, staffId: p.staff_id ?? null, reason: null });
      return "applied";
    }
    case "entitlement.changed": {
      const p = parse(S.entitlement);
      if (!p) return "invalid_payload";
      if (p.value === null || p.value === undefined || p.value === false) await tx`delete from market.entitlements where subject_id = ${p.subject_id} and key = ${p.key}`;
      else
        await tx`
          insert into market.entitlements (subject_id, key, value, period_start)
          values (${p.subject_id}, ${p.key}, ${JSON.stringify(p.value)}::text::jsonb, ${p.period_start ?? null}::text::timestamptz)
          on conflict (subject_id, key) do update set value = excluded.value, period_start = excluded.period_start, updated_at = now()`;
      if (LIMIT_KEYS.includes(p.key)) await applyOrgLimits(tx, p.subject_id);
      return "applied";
    }
    case "job.sponsored": {
      // The Sponsored label (job_posts.sponsored_until; billing's add-on). Never ranks a post above others.
      const p = parse(S.sponsored);
      if (!p) return "invalid_payload";
      await tx`update market.job_posts set sponsored_until = ${p.until}::text::timestamptz where id = ${p.job_id} and org_id = ${p.org_id}`;
      return "applied";
    }
    case "event.updated": {
      const p = parse(S.event);
      if (!p) return "invalid_payload";
      await tx`
        insert into market.community_openings (kind, id, society_id, university_id, status, starts_at, paid, published_at)
        values ('event', ${p.event_id}, ${p.society_id ?? null}, ${p.university_id ?? null}, ${p.status}, ${p.starts_at ?? null}, ${p.paid ?? false},
                case when ${p.status} = 'published' then now() end)
        on conflict (kind, id) do update set society_id = excluded.society_id, university_id = excluded.university_id, status = excluded.status,
          starts_at = excluded.starts_at, paid = excluded.paid, published_at = coalesce(market.community_openings.published_at, excluded.published_at), updated_at = now()`;
      return "applied";
    }
    case "induction.changed": {
      const p = parse(S.induction);
      if (!p) return "invalid_payload";
      await tx`
        insert into market.community_openings (kind, id, society_id, university_id, status, deadline, published_at)
        values ('induction', ${p.round_id}, ${p.society_id ?? null}, ${p.university_id ?? null}, ${p.status}, ${p.deadline ?? null}, case when ${p.status} = 'open' then now() end)
        on conflict (kind, id) do update set society_id = excluded.society_id, university_id = excluded.university_id, status = excluded.status,
          deadline = excluded.deadline, published_at = coalesce(market.community_openings.published_at, excluded.published_at), updated_at = now()`;
      return "applied";
    }
  }
}

/**
 * user.deleted, as the stack's cascades from auth.users did: seats in an organisation (gone; the organisation and its
 * other members stay), invites they sent (kept, inviter null), applications, hires (student null), contact requests,
 * notes about them (kept with a removal note, recruit_on_user_delete), views, blocks, shortlist entries, saved
 * searches, preferences, university seats and claims (letters released), answers, awards, registrations, fair queue
 * places and slots, team places, the copies. Logs keep their rows with the account's id gone.
 */
export async function deleteUser(tx: Tx, userId: string): Promise<void> {
  const events: NewEvent[] = [];
  const seats = await tx<{ org_id: string }[]>`delete from market.org_members where user_id = ${userId} returning org_id::text`;
  if (seats.length) events.push(memberChanged(userId, null));
  for (const col of ["invited_by"]) await tx.unsafe(`update market.org_members set ${col} = null where ${col} = $1`, [userId]);
  await tx`update market.org_invites set invited_by = null where invited_by = ${userId}`;
  await tx`update market.organizations set created_by = null where created_by = ${userId}`;
  await tx`update market.organizations set verified_by = null where verified_by = ${userId}`;
  await tx`update market.recruiter_notes set body = 'Note removed: the student deleted their account.', student_id = null where student_id = ${userId}`;
  await tx`update market.recruiter_notes set author_id = null where author_id = ${userId}`;
  await tx`delete from market.job_applications where student_id = ${userId}`;
  await tx`update market.application_events set actor_id = null where actor_id = ${userId}`;
  await tx`update market.hires set student_id = null where student_id = ${userId}`;
  await tx`update market.hires set hired_by = null where hired_by = ${userId}`;
  await tx`delete from market.contact_requests where student_id = ${userId}`;
  await tx`update market.contact_requests set recruiter_id = null where recruiter_id = ${userId}`;
  await tx`delete from market.profile_views where student_id = ${userId}`;
  await tx`update market.profile_views set viewer_id = null where viewer_id = ${userId}`;
  await tx`delete from market.company_blocks where student_id = ${userId}`;
  await tx`delete from market.shortlist_items where student_id = ${userId}`;
  await tx`update market.shortlist_items set added_by = null where added_by = ${userId}`;
  await tx`update market.recruiter_shortlists set created_by = null where created_by = ${userId}`;
  await tx`delete from market.saved_searches where user_id = ${userId}`;
  await tx`update market.search_audit set user_id = null where user_id = ${userId}`;
  await tx`update market.org_events set actor_id = null where actor_id = ${userId}`;
  await tx`update market.org_events set student_id = null where student_id = ${userId}`;
  await tx`delete from market.job_invites where student_id = ${userId}`;
  await tx`update market.job_posts set created_by = null where created_by = ${userId}`;
  await tx`update market.api_tokens set created_by = null where created_by = ${userId}`;
  await tx`update market.api_webhooks set created_by = null where created_by = ${userId}`;
  await tx`delete from market.recruiter_prefs where user_id = ${userId}`;
  await tx`delete from market.talent_index where student_id = ${userId}`;
  const uniSeats = await tx<{ university_id: string }[]>`delete from market.university_admins where user_id = ${userId} returning university_id::text`;
  for (const s of uniSeats) events.push(seatChanged(userId, s.university_id, null));
  await tx`delete from market.university_owners where owner_id = ${userId}`;
  await tx`update market.university_admins set invited_by = null where invited_by = ${userId}`;
  await tx`update market.university_admin_invites set invited_by = null where invited_by = ${userId}`;
  const letters = await tx<{ letter_path: string }[]>`delete from market.university_claims where requester_id = ${userId} returning letter_path`;
  for (const l of letters) events.push(fileReleased("university-claims", l.letter_path, userId));
  for (const t of ["university_domain_requests", "final_year_batch_requests"]) await tx.unsafe(`update market.${t} set requested_by = null where requested_by = $1`, [userId]);
  await tx`update market.university_audit_log set actor_id = null where actor_id = ${userId}`;
  await tx`update market.student_record_access_log set viewer_id = null where viewer_id = ${userId}`;
  await tx`delete from market.student_record_access_log where student_id = ${userId}`;
  await tx`delete from market.university_question_answers where user_id = ${userId}`;
  await tx`delete from market.badge_awards where student_id = ${userId}`;
  await tx`update market.badge_awards set awarded_by = null where awarded_by = ${userId}`;
  await tx`delete from market.uni_event_registrations where user_id = ${userId}`;
  await tx`update market.uni_events set created_by = null where created_by = ${userId}`;
  await tx`delete from market.job_fair_queue where student_id = ${userId}`;
  await tx`update market.job_fair_slots set student_id = null, booked_at = null where student_id = ${userId}`;
  await tx`delete from market.competition_team_members where student_id = ${userId}`;
  await tx`delete from market.competition_awards where student_id = ${userId}`;
  await tx`update market.competitions set created_by = null where created_by = ${userId}`;
  await tx`delete from market.competition_judges where teacher_id = ${userId}`;
  await tx`delete from market.openings_seen where user_id = ${userId}`;
  await tx`update market.sales_leads set claimed_by = null where claimed_by = ${userId}`;
  await tx`update market.audit_log set staff_id = null where staff_id = ${userId}`;
  await tx`delete from market.members where user_id = ${userId}`;
  events.push({ type: "user.deletion_confirmed", subjects: [userId], payload: { user_id: userId } });
  await publish(tx, events);
}

export function copiesConsumer(options: { sql: postgres.Sql; logger?: Logger; pollMs?: number }): Consumer {
  return createConsumer({
    sql: options.sql,
    name: COPIES_CONSUMER,
    types: COPY_EVENTS,
    pollMs: options.pollMs,
    logger: options.logger,
    handle: async (tx, event) => {
      const outcome = await applyCopyEvent(tx, event);
      if (outcome !== "applied" && outcome !== "ignored") options.logger?.warn("copies.skipped", { action: `consume.${event.type}`, outcome: "skipped", error_code: outcome });
    },
  });
}
