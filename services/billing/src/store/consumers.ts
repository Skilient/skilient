import { createConsumer, enqueue, startCall, type Consumer, type LoggedEvent, type Logger } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import type { Ports } from "../ports";
import { hireFee } from "./account";
import { publish, type Tx } from "./db";
import { syncPublished } from "./entitlements";
import { billTo, gather, noParties, type Parties } from "./parties";

/**
 * Billing's consumer. Each event type has its owning producer; anything else is logged and dropped. Idempotent (the
 * platform records applied event ids).
 *
 * | Event (v1)      | From     | Effect                                                                                       |
 * | --------------- | -------- | -------------------------------------------------------------------------------------------- |
 * | profile.updated | people   | students' facts (role, status, university, graduation year) for trials, checkout, sponsorship |
 * | config.changed  | trust    | billing.* config                                                                             |
 * | hire.recorded   | market   | the hiring fee invoiced (or waived by the plan); the organisation's name from market's facts   |
 * | user.deleted    | identity | grants, counters, details and saved payment methods go; invoices and payments stay, id cleared |
 *
 * `prepare` makes one market call (BillingSubjects) for the batch's hires, never failing the batch: a decoration
 * that fails leaves the invoice without the organisation's name.
 */
export const COPIES_CONSUMER = "billing.copies";
export const COPY_EVENTS = ["profile.updated", "config.changed", "hire.recorded", "user.deleted"] as const;
const OWNER: Record<(typeof COPY_EVENTS)[number], string> = {
  "profile.updated": "svc_people",
  "config.changed": "svc_trust",
  "hire.recorded": "svc_market",
  "user.deleted": "svc_identity",
};
export const COPIED_KEYS = ["billing.add_ons", "billing.beta", "billing.lifecycle", "billing.hire_fees", "billing.company", "billing.live_mode", "billing.simulated_testers", "events.ticket_fee"];

const id = z.uuid();
const S = {
  profile: z.object({
    user_id: id,
    role: z.string().max(40),
    university_id: id.nullable(),
    graduation_year: z.number().int().nullable().optional(),
    status: z.string().max(40),
    onboarding_complete: z.boolean(),
  }),
  config: z.object({ key: z.string().max(80), version: z.number().int().optional(), value: z.unknown() }),
  hire: z.object({ hire_id: id, org_id: id, kind: z.string().max(20), hired_at: z.string().max(40) }),
};

export type CopyOutcome = "applied" | "ignored" | "wrong_producer" | "invalid_payload" | "unknown_type";
type Event = Pick<LoggedEvent, "type" | "producer" | "payload" | "version" | "subjects">;

/** Applies one event (the consumer's handler; exported for tests and replays). */
export async function applyCopyEvent(tx: Tx, event: Event, parties: Parties = noParties()): Promise<CopyOutcome> {
  if (event.version !== 1) return "invalid_payload";
  const type = event.type as (typeof COPY_EVENTS)[number];
  if (!(type in OWNER)) return "unknown_type";
  if (OWNER[type] !== event.producer) return "wrong_producer";
  const parse = <T>(s: z.ZodType<T>): T | null => {
    const r = s.safeParse(event.payload);
    return r.success ? r.data : null;
  };
  switch (type) {
    case "profile.updated": {
      const p = parse(S.profile);
      if (!p) return "invalid_payload";
      await tx`
        insert into billing.members (user_id, role, status, university_id, graduation_year, onboarding_complete)
        values (${p.user_id}, ${p.role}, ${p.status}, ${p.university_id}, ${p.graduation_year ?? null}, ${p.onboarding_complete})
        on conflict (user_id) do update set role = excluded.role, status = excluded.status, university_id = excluded.university_id,
          graduation_year = excluded.graduation_year, onboarding_complete = excluded.onboarding_complete, updated_at = now()`;
      // A student who joins, leaves or stops being active gains or loses the beta's free Pro.
      const [known] = await tx`select 1 from billing.published where subject_id = ${p.user_id} limit 1`;
      if (p.role === "student" || known) await syncPublished(tx, [{ type: "user", id: p.user_id }]);
      return "applied";
    }
    case "config.changed": {
      const p = parse(S.config);
      if (!p || !COPIED_KEYS.includes(p.key)) return "ignored";
      await tx`
        insert into billing.config (key, value, version) values (${p.key}, ${JSON.stringify(p.value)}::text::jsonb, ${p.version ?? 1})
        on conflict (key) do update set value = excluded.value, version = excluded.version, updated_at = now() where billing.config.version <= excluded.version`;
      // Switching the beta on or off republishes every subject (every student's Pro appears or goes).
      if (p.key === "billing.beta") await enqueue(tx, { kind: "entitlements-backfill", dedupeKey: `entitlements-backfill-beta-${p.version ?? 1}` });
      return "applied";
    }
    case "hire.recorded": {
      const p = parse(S.hire);
      if (!p) return "invalid_payload";
      await hireFee(tx, p, await billTo(tx, parties, "org", p.org_id));
      return "applied";
    }
    case "user.deleted": {
      const user = event.subjects[0] ?? (typeof event.payload["user_id"] === "string" ? event.payload["user_id"] : null);
      if (!user || !id.safeParse(user).success) return "invalid_payload";
      await deleteUser(tx, user);
      return "applied";
    }
  }
}

/**
 * A deleted account (billing_forget_subject): its grants, counters, trial claim, copy, details and publish state go;
 * a running plan ends and its saved payment method is forgotten; invoices and payments stay as tax and accounting
 * records with the account's id cleared. Then user.deletion_confirmed.
 */
export async function deleteUser(tx: Tx, user: string): Promise<void> {
  await tx`delete from billing.entitlement_grants where subject_type = 'user' and subject_id = ${user}`;
  await tx`delete from billing.usage_counters where subject_type = 'user' and subject_id = ${user}`;
  await tx`delete from billing.trial_claims where user_id = ${user}`;
  await tx`delete from billing.members where user_id = ${user}`;
  await tx`delete from billing.published where subject_id = ${user}`;
  await tx`
    update billing.subscriptions set status = case when status in ('trialing', 'active', 'past_due') then 'expired' else status end,
           ended_at = coalesce(ended_at, now()), ended_reason = coalesce(ended_reason, 'account_deleted'),
           saved_method_ref = null, gateway_customer_ref = null, gateway_subscription_ref = null, charge_pending = false, pending_charge = null, updated_at = now()
     where subject_type = 'user' and subject_id = ${user}`;
  await tx`update billing.checkout_sessions set created_by = null where created_by = ${user}`;
  await tx`update billing.ticket_checkouts set buyer_user_id = null where buyer_user_id = ${user}`;
  await tx`update billing.invoices set subject_id = null where subject_type = 'user' and subject_id = ${user}`;
  await tx`update billing.payments set subject_id = null where subject_type = 'user' and subject_id = ${user}`;
  await syncPublished(tx, []);
  await publish(tx, [{ type: "user.deletion_confirmed", subjects: [user], payload: { user_id: user } }]);
}

/** The consumer; `prepare` gathers the organisations the batch's hires invoice (one market call). */
export function copiesConsumer(p: { sql: postgres.Sql; logger: Logger; ports: Ports }): Consumer {
  return createConsumer<Parties>({
    sql: p.sql,
    name: COPIES_CONSUMER,
    types: COPY_EVENTS,
    logger: p.logger,
    async prepare(events) {
      const orgs = events.filter((e) => e.type === "hire.recorded" && e.producer === "svc_market").map((e) => String(e.payload["org_id"] ?? "")).filter((x) => id.safeParse(x).success);
      if (orgs.length === 0) return noParties();
      return gather(p.ports, startCall(), { orgs });
    },
    async handle(tx, event, parties) {
      const outcome = await applyCopyEvent(tx, event, parties ?? noParties());
      if (outcome !== "applied" && outcome !== "ignored") p.logger.warn("billing.copy_event", { action: event.type, outcome });
    },
  });
}
