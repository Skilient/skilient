import { enqueue } from "@skilient/platform";
import type { Subject } from "../domain/entitlements";
import { planLine, quote, type Quote } from "../domain/pricing";
import { company, config, plan, publish, taxRateFor, type Db, type Doc, type Tx } from "./db";
import { syncPublished } from "./entitlements";
import { notice } from "./notices";
import { detailsOf } from "./parties";

/**
 * Subscriptions over time (PRD 4b.5): state moves only by verified gateway events, staff tools and the billing tick.
 * Every change re-creates the plan grants and publishes what changed; going over a lower plan's limits (members,
 * live posts, API tokens) is market's to apply from the entitlement.changed it receives (billing-status.md Q5).
 */
export interface Subscription {
  id: string;
  subject_type: Subject;
  subject_id: string;
  plan_id: string;
  status: "trialing" | "active" | "past_due" | "expired" | "cancelled";
  gateway: string;
  live: boolean;
  payment_method: string;
  currency: "PKR" | "USD";
  period_amount: string;
  gateway_customer_ref: string | null;
  gateway_subscription_ref: string | null;
  saved_method_ref: string | null;
  current_period_start: Date;
  current_period_end: Date;
  cancel_at_period_end: boolean;
  next_period_paid: boolean;
  next_plan_id: string | null;
  trial_ends_at: Date | null;
  grace_ends_at: Date | null;
  retry_count: number;
  next_retry_at: Date | null;
  charge_pending: boolean;
  pending_charge: (Quote & Doc) | null;
  simulate_fail_next: boolean;
  po_number: string | null;
  renewal_invoice_id: string | null;
  created_by: string | null;
  created_at: Date;
  ended_at: Date | null;
  ended_reason: string | null;
}

const COLUMNS = `id::text, subject_type::text, subject_id::text, plan_id, status::text, gateway, live, payment_method, currency, period_amount::text,
  gateway_customer_ref, gateway_subscription_ref, saved_method_ref, current_period_start, current_period_end, cancel_at_period_end, next_period_paid,
  next_plan_id, trial_ends_at, grace_ends_at, retry_count, next_retry_at, charge_pending, pending_charge, simulate_fail_next, po_number,
  renewal_invoice_id::text, created_by::text, created_at, ended_at, ended_reason`;

export async function subscription(db: Db, id: string, lock = false): Promise<Subscription | undefined> {
  const [s] = await db.unsafe<Subscription[]>(`select ${COLUMNS} from billing.subscriptions where id = $1${lock ? " for update" : ""}`, [id]);
  return s;
}

/** `current_subscription(type, id)`: the trialing, active or past-due one (at most one). */
export async function current(db: Db, type: Subject, id: string): Promise<Subscription | undefined> {
  const [s] = await db.unsafe<Subscription[]>(`select ${COLUMNS} from billing.subscriptions where subject_type = $1 and subject_id = $2 and status in ('trialing', 'active', 'past_due')`, [type, id]);
  return s;
}

/**
 * `sync_plan_grants(sub)`: the subscription's plan grants for its current state (trial grants until the trial ends,
 * plan grants until the period or the grace period ends); none once it has ended. Publishes what changed.
 */
export async function syncPlanGrants(tx: Tx, id: string): Promise<void> {
  const s = (await subscription(tx, id))!;
  await tx`update billing.entitlement_grants set revoked_at = now(), revoked_reason = 'subscription changed' where source in ('plan', 'trial') and source_id = ${id} and revoked_at is null`;
  if (["trialing", "active", "past_due"].includes(s.status)) {
    const until =
      s.status === "trialing"
        ? s.trial_ends_at
        : s.status === "past_due"
          ? new Date(Math.max(s.grace_ends_at?.getTime() ?? 0, s.current_period_end.getTime()))
          : s.current_period_end;
    await tx`
      insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, source_id, starts_at, ends_at)
      select ${s.subject_type}, ${s.subject_id}, g.key, g.value, ${s.status === "trialing" ? "trial" : "plan"}, ${s.id}, now(), ${until}::timestamptz
        from billing.plans p cross join lateral jsonb_each(p.grants) g
       where p.id = ${s.plan_id} and ${until}::timestamptz > now()`;
  }
  await syncPublished(tx, [{ type: s.subject_type, id: s.subject_id }]);
}

const planLabel = async (db: Db, id: string) => (await plan(db, id))?.label ?? null;

/** `expire_subscription(sub, reason)`: ended now; grants go; the notice (trial ended or plan ended). */
export async function expire(tx: Tx, id: string, reason: string): Promise<void> {
  const [s] = await tx<{ id: string; subject_type: Subject; subject_id: string; plan_id: string }[]>`
    update billing.subscriptions set status = 'expired', ended_at = now(), ended_reason = ${reason}, charge_pending = false, next_retry_at = null, updated_at = now()
     where id = ${id} and status in ('trialing', 'active', 'past_due')
    returning id::text, subject_type::text, subject_id::text, plan_id`;
  if (!s) return;
  await syncPlanGrants(tx, s.id);
  await notice(tx, s.subject_type, s.subject_id, reason === "trial_ended" ? "billing_trial_ended" : "billing_subscription_ended", s.id, { plan: await planLabel(tx, s.plan_id), reason });
}

/** `plan_interval(plan)` added in Postgres (a calendar month or year, as the stack's). */
const intervalOf = (p: { interval: string }) => (p.interval === "year" ? "1 year" : "1 month");

/** `roll_period(sub, amount)`: the next period starts; a scheduled plan (a downgrade) takes over. */
export async function roll(tx: Tx, id: string, amount: number | null = null): Promise<void> {
  const s = (await subscription(tx, id, true))!;
  const next = (await plan(tx, s.next_plan_id ?? s.plan_id))!;
  await tx`
    update billing.subscriptions
       set plan_id = ${next.id}, next_plan_id = null, status = 'active',
           current_period_start = current_period_end,
           current_period_end = greatest(current_period_end + ${intervalOf(next)}::interval, now() + interval '1 day'),
           grace_ends_at = null, retry_count = 0, next_retry_at = null, charge_pending = false, pending_charge = null,
           next_period_paid = false, simulate_fail_next = false, period_amount = coalesce(${amount}::numeric, period_amount),
           renewal_invoice_id = null, updated_at = now()
     where id = ${id}`;
  await syncPlanGrants(tx, id);
}

/** A quote for a subject on today's tax rate and company details. */
export async function quoteFor(db: Db, type: Subject, id: string, lines: Quote["lines"], currency: "PKR" | "USD"): Promise<Quote> {
  const province = type === "user" ? null : (await detailsOf(db, id)).province;
  return quote({ subject: type, lines, currency, rate: type === "user" || currency !== "PKR" ? null : await taxRateFor(db, province), company: await company(db) });
}

/** `renewal_quote(sub)`: the next plan's price in the subscription's currency (null without one). */
export async function renewalQuote(db: Db, s: Subscription): Promise<Quote | null> {
  const p = (await plan(db, s.next_plan_id ?? s.plan_id))!;
  const price = s.currency === "USD" ? p.price_usd : p.price_pkr;
  if (price === null) return null;
  return quoteFor(db, s.subject_type, s.subject_id, [planLine(p, Number(price), true)], s.currency);
}

/** `queue_charge(sub)`: the renewal charge for the billing-charge job (one per period and attempt). */
export async function queueCharge(tx: Tx, id: string): Promise<void> {
  const s = (await subscription(tx, id, true))!;
  const q = await renewalQuote(tx, s);
  if (!q) {
    await expire(tx, id, "no_price");
    return;
  }
  await tx`update billing.subscriptions set charge_pending = true, pending_charge = ${JSON.stringify(q)}::text::jsonb, updated_at = now() where id = ${id}`;
  const [k] = await tx<{ key: string }[]>`
    select 'renew:' || ${s.id}::text || ':' || to_char(${s.current_period_end}::timestamptz at time zone 'UTC', 'YYYYMMDDHH24MISSUS') || ':' || ${s.retry_count}::text as key`;
  await enqueue(tx, {
    kind: "billing-charge",
    dedupeKey: k!.key,
    payload: {
      kind: "charge",
      subscription_id: s.id,
      gateway: s.gateway,
      live: s.live,
      saved_method_ref: s.saved_method_ref,
      customer_ref: s.gateway_customer_ref,
      subscription_ref: s.gateway_subscription_ref,
      amount: q.total,
      currency: s.currency,
      idempotency_key: k!.key,
      simulate_fail: s.simulate_fail_next,
    },
  });
}

export interface Session {
  id: string;
  subject_type: Subject;
  subject_id: string;
  created_by: string | null;
  purpose: "subscription" | "add_on" | "invoice";
  plan_id: string | null;
  change: string | null;
  add_on_order_id: string | null;
  invoice_id: string | null;
  quote: Quote;
  amount: string;
  currency: "PKR" | "USD";
  gateway: string;
  live: boolean;
  status: string;
  expires_at: Date;
}

/** `apply_subscription_payment(session, event, gateway, payment)`: a new plan, an upgrade, a prepaid period, or a trial converting. */
export async function applySubscriptionPayment(tx: Tx, c: Session, e: Record<string, unknown>, gateway: string, paymentId: string): Promise<string> {
  const s = await current(tx, c.subject_type, c.subject_id);
  const p = (await plan(tx, c.plan_id!))!;
  const method = e["method"] === "card" && typeof e["saved_method_ref"] === "string" && e["saved_method_ref"] !== "" ? "card" : "wallet";
  const amount = Number(c.quote.subtotal);
  const full = Number(c.quote.lines[0]?.amount ?? 0);
  const ref = (k: string) => (typeof e[k] === "string" && e[k] !== "" ? (e[k] as string) : null);
  let subId: string | null = null;
  let existing = s;
  if (s && s.status !== "trialing" && s.plan_id === c.plan_id) {
    if (s.status === "past_due") await roll(tx, s.id, amount);
    else await tx`update billing.subscriptions set next_period_paid = true, updated_at = now() where id = ${s.id}`;
    subId = s.id;
  } else if (s && s.status !== "trialing") {
    await tx`update billing.subscriptions set status = 'cancelled', ended_at = now(), ended_reason = 'upgraded', charge_pending = false, updated_at = now() where id = ${s.id}`;
    await syncPlanGrants(tx, s.id);
    existing = undefined;
  }
  if (!subId && existing && existing.status === "trialing") {
    await tx`
      update billing.subscriptions
         set plan_id = ${p.id}, status = 'active', gateway = ${gateway}, live = ${c.live}, payment_method = ${method}, currency = ${c.currency},
             period_amount = ${full}, saved_method_ref = ${ref("saved_method_ref")}, gateway_customer_ref = ${ref("customer_ref")},
             gateway_subscription_ref = ${ref("subscription_ref")}, current_period_start = now(), current_period_end = now() + ${intervalOf(p)}::interval, updated_at = now()
       where id = ${existing.id}`;
    subId = existing.id;
  } else if (!subId) {
    const [n] = await tx<{ id: string }[]>`
      insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, saved_method_ref,
                                         gateway_customer_ref, gateway_subscription_ref, current_period_start, current_period_end, created_by)
      values (${c.subject_type}, ${c.subject_id}, ${p.id}, 'active', ${gateway}, ${c.live}, ${method}, ${c.currency}, ${full}, ${ref("saved_method_ref")},
              ${ref("customer_ref")}, ${ref("subscription_ref")}, now(), now() + ${intervalOf(p)}::interval, ${c.created_by})
      returning id::text`;
    subId = n!.id;
    await changed(tx, subId, "started");
  }
  await tx`update billing.payments set subscription_id = ${subId} where id = ${paymentId}`;
  await syncPlanGrants(tx, subId);
  return subId;
}

/** subscription.changed for trust's analytics (subscription_started, subscription_cancelled): ids and enums only. */
export async function changed(tx: Tx, subId: string, change: "started" | "cancelled"): Promise<void> {
  const s = (await subscription(tx, subId))!;
  const actor = s.created_by ?? (s.subject_type === "user" ? s.subject_id : null);
  await publish(tx, [
    {
      type: "subscription.changed",
      subjects: actor ? [actor] : [],
      payload: { subscription_id: s.id, actor_id: actor, change, subject_type: s.subject_type, plan_id: s.plan_id, status: s.status, gateway: s.gateway, live: s.live },
    },
  ]);
}

/** `fulfil_add_on(order)`: contact credits as a 90-day top-up; a sponsored post's end date recorded on the order. */
export async function fulfilAddOn(tx: Tx, orderId: string): Promise<void> {
  const [o] = await tx<{ id: string; subject_id: string; kind: string; quantity: number; status: string; job_id: string | null }[]>`
    select id::text, subject_id::text, kind, quantity, status, job_id::text from billing.add_on_orders where id = ${orderId} for update`;
  if (!o || o.status !== "pending") return;
  const cfg = (await config<Record<string, { days: number }>>(tx, "billing.add_ons"))[o.kind]!;
  let grant: string | null = null;
  if (o.kind === "contact_credits") {
    const [g] = await tx<{ id: string }[]>`
      insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, source_id, ends_at)
      values ('org', ${o.subject_id}, 'contact.credits', ${String(o.quantity)}::text::jsonb, 'add_on', ${o.id}, now() + make_interval(days => ${cfg.days}))
      returning id::text`;
    grant = g!.id;
  } else {
    const [u] = await tx<{ until: string }[]>`
      update billing.add_on_orders set sponsored_until = now() + make_interval(days => ${cfg.days}) where id = ${o.id} returning sponsored_until::text as until`;
    await publish(tx, [{ type: "job.sponsored", subjects: [o.job_id!], payload: { job_id: o.job_id, org_id: o.subject_id, until: u!.until } }]);
  }
  await tx`update billing.add_on_orders set status = 'fulfilled', fulfilled_at = now(), grant_id = ${grant} where id = ${o.id}`;
  await syncPublished(tx, [{ type: "org", id: o.subject_id }]);
}
