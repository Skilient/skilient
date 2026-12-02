import type { Logger } from "@skilient/platform";
import type postgres from "postgres";
import type { Subject } from "../domain/entitlements";
import { adapterFor, simulatedAllowed, type BillingGateways } from "../domain/gateways/config";
import { WebhookRejected, type VerifiedEvent } from "../domain/gateways/types";
import type { Quote } from "../domain/pricing";
import type { Ports } from "../ports";
import { lifecycle, money, plan, publish, type Doc, type Tx } from "./db";
import { syncPublished } from "./entitlements";
import { documentForPayment, issue } from "./invoices";
import { applySubscriptionPayment, expire, fulfilAddOn, roll, subscription, syncPlanGrants, type Session } from "./lifecycle";
import { notice } from "./notices";
import { billTo, gather, noParties, wantedFor, type Parties } from "./parties";
import { sessionTitle } from "./checkout";

/**
 * Gateway events (PRD 4b.12): stored once (gateway + event id unique: a replay changes nothing), then applied once
 * under the event row's lock and the checkout session's or subscription's row lock, so a duplicate delivered at the
 * same moment applies once and two events for one subscription apply one after the other. A failure is kept on the
 * event and retried by the `billing-events` job, up to five attempts.
 */
export async function record(tx: Tx, gateway: string, e: { eventId: string; type: string; payload: unknown; event: Doc; live: boolean }): Promise<{ duplicate: boolean; id?: string }> {
  const [r] = await tx<{ id: string }[]>`
    insert into billing.webhook_events (gateway, event_id, type, payload, event, live)
    values (${gateway}, ${e.eventId}, ${e.type}, ${JSON.stringify(e.payload ?? {})}::text::jsonb, ${JSON.stringify(e.event ?? {})}::text::jsonb, ${e.live})
    on conflict (gateway, event_id) do nothing
    returning id::text`;
  return r ? { duplicate: false, id: r.id } : { duplicate: true };
}

interface Stored {
  id: string;
  gateway: string;
  event_id: string;
  type: string;
  event: Doc;
  live: boolean;
  processed_at: Date | null;
}

/** The subject an event is about, read before its transaction so its bill-to can be gathered with one call per owner. */
async function subjectOfEvent(db: postgres.Sql, id: string): Promise<{ type: Subject; id: string | null } | null> {
  const [r] = await db<{ type: Subject; id: string }[]>`
    select coalesce(c.subject_type, s.subject_type, p.subject_type)::text as type, coalesce(c.subject_id, s.subject_id, p.subject_id)::text as id
      from billing.webhook_events e
      left join billing.checkout_sessions c on c.id::text = e.event->>'session_id'
      left join billing.subscriptions s on s.id::text = e.event->>'subscription_id'
             or (s.gateway = coalesce(e.event->>'gateway', e.gateway) and s.gateway_subscription_ref = e.event->>'subscription_ref')
      left join billing.payments p on p.gateway = coalesce(e.event->>'gateway', e.gateway) and p.gateway_payment_id = e.event->>'payment_id'
     where e.id = ${id}
     limit 1`;
  return r?.type ? r : null;
}

/** `insert_payment(...)`: a succeeded payment recorded once; null when this gateway payment id is known. */
async function insertPayment(tx: Tx, p: { type: Subject; id: string; kind: string; amount: number; currency: string; gateway: string; paymentId: string; method: string; live: boolean; sub: string | null; session: string | null; mor: string | null }): Promise<string | null> {
  const [r] = await tx<{ id: string }[]>`
    insert into billing.payments (subject_type, subject_id, kind, amount, currency, gateway, gateway_payment_id, method, live, subscription_id, checkout_session_id, mor_invoice_ref)
    values (${p.type}, ${p.id}, ${p.kind}, ${p.amount}, ${p.currency}, ${p.gateway}, ${p.paymentId}, ${p.method}, ${p.live}, ${p.sub}, ${p.session}, ${p.mor})
    on conflict (gateway, gateway_payment_id) do nothing
    returning id::text`;
  return r?.id ?? null;
}

const str = (v: unknown) => (typeof v === "string" && v !== "" ? v : null);

class Fail extends Error {}

/** `billing_apply_event(id)` inside one transaction. Returns the outcome. */
export async function applyIn(tx: Tx, id: string, parties: Parties): Promise<string> {
  const [ev] = await tx<Stored[]>`select id::text, gateway, event_id, type, event, live, processed_at from billing.webhook_events where id = ${id} for update`;
  if (!ev) return "missing";
  if (ev.processed_at) return "duplicate";
  const e = ev.event;
  const gateway = str(e["gateway"]) ?? ev.gateway;
  const amount = e["amount"] == null ? null : Number(e["amount"]);
  let outcome = "ignored";
  const done = async (o: string, error: string | null = null) => {
    await tx`update billing.webhook_events set processed_at = now(), outcome = ${o}, error = ${error} where id = ${ev.id}`;
    return o;
  };
  const bill = (type: Subject, sid: string) => billTo(tx, parties, type, sid);

  let c: Session | undefined;
  if (str(e["session_id"])) {
    [c] = await tx<Session[]>`
      select id::text, subject_type::text, subject_id::text, created_by::text, purpose, plan_id, change, add_on_order_id::text, invoice_id::text, quote, amount::text, currency, gateway, live, status, expires_at
        from billing.checkout_sessions where id::text = ${e["session_id"] as string} for update`;
    if (!c) throw new Fail(`event ${ev.event_id} names an unknown checkout session`);
    if (c.gateway !== gateway || (c.gateway === "simulated" && ev.live)) return done("session_mismatch", "the event's gateway or mode does not match its checkout session");
    if (c.live !== ev.live) {
      await tx`update billing.checkout_sessions set live = ${ev.live} where id = ${c.id}`;
      c.live = ev.live;
    }
  }
  let sId: string | null = null;
  if (str(e["subscription_id"])) {
    const [s] = await tx<{ id: string }[]>`select id::text from billing.subscriptions where id::text = ${e["subscription_id"] as string} for update`;
    sId = s?.id ?? null;
  } else if (!c && str(e["subscription_ref"])) {
    const [s] = await tx<{ id: string }[]>`
      select id::text from billing.subscriptions where gateway = ${gateway} and gateway_subscription_ref = ${e["subscription_ref"] as string} order by created_at desc limit 1 for update`;
    sId = s?.id ?? null;
  }
  const s = sId ? await subscription(tx, sId) : undefined;

  if (ev.type === "payment.succeeded" && c) {
    if (amount !== money(c.amount) || e["currency"] !== c.currency) {
      await tx`
        insert into billing.tasks (kind, subject_type, subject_id, ref_id, detail)
        values ('amount_mismatch', ${c.subject_type}, ${c.subject_id}, ${c.id}, ${JSON.stringify({ event: ev.event_id, paid: amount, expected: money(c.amount) })}::text::jsonb)
        on conflict do nothing`;
      return done("amount_mismatch", `paid ${amount} ${String(e["currency"])} for a session of ${money(c.amount).toFixed(2)} ${c.currency}`);
    }
    const [inv] = c.invoice_id ? await tx<{ purpose: string; live: boolean }[]>`select purpose, live from billing.invoices where id = ${c.invoice_id}` : [];
    const kind = c.purpose === "subscription" ? "subscription" : c.purpose === "add_on" ? "add_on" : inv?.purpose === "hire_fee" ? "hire_fee" : inv?.purpose === "licence" ? "licence" : "invoice";
    const method = ["card", "wallet", "bank_transfer"].includes(String(e["method"])) ? String(e["method"]) : "card";
    const pay = await insertPayment(tx, { type: c.subject_type, id: c.subject_id, kind, amount: amount!, currency: c.currency, gateway, paymentId: String(e["payment_id"]), method, live: c.live, sub: null, session: c.id, mor: str(e["mor_invoice_ref"]) });
    if (!pay) outcome = "payment_already_recorded";
    else {
      await tx`update billing.checkout_sessions set status = 'paid', completed_at = now() where id = ${c.id}`;
      let doc: string | null;
      const b = await bill(c.subject_type, c.subject_id);
      if (c.purpose === "subscription") {
        const sub = await applySubscriptionPayment(tx, c, e, gateway, pay);
        await tx`update billing.checkout_sessions set subscription_id = ${sub} where id = ${c.id}`;
        doc = await documentForPayment(tx, pay, c.quote, "subscription", b);
      } else if (c.purpose === "add_on") {
        await fulfilAddOn(tx, c.add_on_order_id!);
        doc = await documentForPayment(tx, pay, c.quote, "add_on", b);
      } else {
        if (inv && inv.live !== c.live) throw new Fail("a test payment can't settle a live invoice");
        await tx`update billing.invoices set status = 'paid', paid_at = now() where id = ${c.invoice_id} and status = 'issued'`;
        await tx`update billing.payments set invoice_id = ${c.invoice_id} where id = ${pay}`;
        await tx`update billing.hire_fees set status = 'paid', resolved_at = now() where invoice_id = ${c.invoice_id} and status in ('invoiced', 'pending')`;
        if (c.subject_type === "org") await syncPublished(tx, [{ type: "org", id: c.subject_id }]);
        doc = c.invoice_id;
      }
      await notice(tx, c.subject_type, c.subject_id, "billing_payment_succeeded", doc ?? pay, { amount, currency: c.currency, title: await sessionTitle(tx, c.id), live: c.live });
      outcome = "paid";
    }
  } else if (ev.type === "payment.succeeded" && s) {
    const q = (s.pending_charge ?? {}) as Partial<Quote>;
    const pay = await insertPayment(tx, { type: s.subject_type, id: s.subject_id, kind: "subscription", amount: amount!, currency: str(e["currency"]) ?? s.currency, gateway, paymentId: String(e["payment_id"]), method: "card", live: s.live, sub: s.id, session: null, mor: str(e["mor_invoice_ref"]) });
    if (!pay) outcome = "payment_already_recorded";
    else if (s.status === "active" || s.status === "past_due") {
      const label = (await plan(tx, s.next_plan_id ?? s.plan_id))?.label ?? "";
      await roll(tx, s.id, q.subtotal != null ? Number(q.subtotal) : amount);
      if (q.lines) await documentForPayment(tx, pay, q as Quote, "subscription", await bill(s.subject_type, s.subject_id));
      await notice(tx, s.subject_type, s.subject_id, "billing_payment_succeeded", pay, { amount, currency: s.currency, title: `${label} renewal`, live: s.live });
      outcome = "renewed";
    } else outcome = "renewal_after_end";
  } else if (ev.type === "payment.failed" && c) {
    const reason = String(e["reason"] ?? "declined").slice(0, 200);
    await tx`update billing.checkout_sessions set status = 'failed', failure_reason = ${reason}, completed_at = now() where id = ${c.id} and status = 'open'`;
    if (c.add_on_order_id) await tx`update billing.add_on_orders set status = 'cancelled' where id = ${c.add_on_order_id} and status = 'pending'`;
    await notice(tx, c.subject_type, c.subject_id, "billing_payment_failed", c.id, { title: await sessionTitle(tx, c.id), reason: String(e["reason"] ?? "declined"), renewal: false });
    outcome = "checkout_failed";
  } else if (ev.type === "payment.failed" && s) {
    if (s.status === "active" || s.status === "past_due") {
      const l = await lifecycle(tx);
      const retry = l.retry_days ?? [1, 3, 6];
      const n = s.retry_count + 1;
      await tx`
        update billing.subscriptions
           set status = 'past_due', charge_pending = false,
               grace_ends_at = coalesce(grace_ends_at, current_period_end + make_interval(days => ${l.grace_days ?? 7})),
               retry_count = ${n},
               next_retry_at = case when ${n} <= ${retry.length} then current_period_end + make_interval(days => ${retry[s.retry_count] ?? 0}) end,
               updated_at = now()
         where id = ${s.id}`;
      await syncPlanGrants(tx, s.id);
      await notice(tx, s.subject_type, s.subject_id, "billing_payment_failed", s.id, { title: `${(await plan(tx, s.plan_id))?.label ?? ""} renewal`, reason: String(e["reason"] ?? "declined"), renewal: true });
      outcome = "past_due";
    }
  } else if (ev.type === "payment.refunded") {
    const [pay] = await tx<{ id: string; subject_type: Subject; subject_id: string | null; amount: string; refunded_amount: string; currency: "PKR" | "USD"; invoice_id: string | null; live: boolean; subscription_id: string | null; checkout_session_id: string | null }[]>`
      select id::text, subject_type::text, subject_id::text, amount::text, refunded_amount::text, currency, invoice_id::text, live, subscription_id::text, checkout_session_id::text
        from billing.payments where gateway = ${gateway} and gateway_payment_id = ${String(e["payment_id"] ?? "")} for update`;
    if (!pay) throw new Fail(`refund ${ev.event_id} names an unknown payment`);
    const left = money(pay.amount) - money(pay.refunded_amount);
    const back = Math.min(amount ?? money(pay.amount), left);
    if (back > 0) {
      await tx`
        update billing.payments set refunded_amount = refunded_amount + ${back},
               status = case when refunded_amount + ${back} >= amount then 'refunded' else 'partially_refunded' end
         where id = ${pay.id}`;
      if (pay.currency === "PKR" && pay.invoice_id && pay.subject_id) {
        const [i] = await tx<{ number: string; bill_to: Doc }[]>`select number, bill_to from billing.invoices where id = ${pay.invoice_id}`;
        await issue(tx, {
          type: pay.subject_type,
          id: pay.subject_id,
          kind: "credit_note",
          purpose: "refund",
          quote: { lines: [{ description: `Refund of ${i!.number}`, quantity: 1, unit_amount: -back, amount: -back }], subtotal: -back, tax_lines: [], tax_total: 0, total: -back, currency: pay.currency, draft_reasons: [] },
          live: pay.live,
          status: "issued",
          paymentId: pay.id,
          credits: pay.invoice_id,
          billTo: await bill(pay.subject_type, pay.subject_id),
        });
      }
      if (money(pay.refunded_amount) + back >= money(pay.amount)) {
        if (pay.subscription_id) await expire(tx, pay.subscription_id, "refunded");
        if (pay.checkout_session_id) {
          const [o] = await tx<{ id: string; grant_id: string | null; subject_id: string }[]>`
            select o.id::text, o.grant_id::text, o.subject_id::text from billing.add_on_orders o join billing.checkout_sessions cs on cs.add_on_order_id = o.id where cs.id = ${pay.checkout_session_id}`;
          if (o) {
            if (o.grant_id) await tx`update billing.entitlement_grants set revoked_at = now(), revoked_reason = 'refunded' where id = ${o.grant_id} and revoked_at is null`;
            const [j] = await tx<{ job_id: string | null }[]>`
              update billing.add_on_orders set status = 'refunded', sponsored_until = case when kind = 'sponsored_post' then null else sponsored_until end
               where id = ${o.id} returning case when kind = 'sponsored_post' then job_id::text end as job_id`;
            if (j?.job_id) await publish(tx, [{ type: "job.sponsored", subjects: [j.job_id], payload: { job_id: j.job_id, org_id: o.subject_id, until: null } }]);
            await syncPublished(tx, [{ type: "org", id: o.subject_id }]);
          }
        }
      }
      if (pay.subject_id) await notice(tx, pay.subject_type, pay.subject_id, "billing_refund", pay.id, { amount: back, currency: pay.currency });
      outcome = "refunded";
    } else outcome = "nothing_to_refund";
  } else if (ev.type === "checkout.cancelled" && c) {
    await tx`update billing.checkout_sessions set status = 'cancelled', completed_at = now() where id = ${c.id} and status = 'open'`;
    if (c.add_on_order_id) await tx`update billing.add_on_orders set status = 'cancelled' where id = ${c.add_on_order_id} and status = 'pending'`;
    outcome = "checkout_cancelled";
  }
  return done(outcome);
}

/** Applies one stored event in its own transaction; a failure is kept on the event (attempts, error) for the retry job. */
export async function apply(sql: postgres.Sql, ports: Ports | null, id: string, call: unknown = undefined): Promise<string> {
  const subject = await subjectOfEvent(sql, id);
  const parties = ports && subject?.id ? await gather(ports, call, wantedFor([subject])) : noParties();
  try {
    return await sql.begin((tx) => applyIn(tx, id, parties));
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    await sql`update billing.webhook_events set attempts = attempts + 1, error = ${message.slice(0, 500)} where id = ${id}`;
    return "error";
  }
}

/** `billing_process_events(max)`: stored events not yet applied (fewer than five attempts), oldest first. */
export async function applyPending(sql: postgres.Sql, ports: Ports | null, max = 50): Promise<number> {
  const rows = await sql<{ id: string }[]>`
    select id::text from billing.webhook_events where processed_at is null and attempts < 5 order by received_at, id limit ${max}`;
  let n = 0;
  for (const r of rows) if ((await apply(sql, ports, r.id)) !== "error") n++;
  return n;
}

export interface Received {
  status: number;
  outcome: "ok" | "refused" | "error";
  errorCode: string;
  stored: number;
  duplicates: number;
  ids: string[];
}

/**
 * `handleBillingWebhook` (web's lib/billing/webhook.ts on the stack): verify the signature and timestamp with the
 * gateway's adapter, store each event once. The caller applies what was stored after the commit.
 */
export async function receive(sql: postgres.Sql, gateways: BillingGateways, gatewayId: string, rawBody: string, headers: Headers, nowMs?: number): Promise<Received> {
  const out = (status: number, outcome: Received["outcome"], errorCode = "", stored = 0, duplicates = 0, ids: string[] = []): Received => ({ status, outcome, errorCode, stored, duplicates, ids });
  const adapter = adapterFor(gateways, gatewayId);
  if (!adapter) return out(404, "refused", "unknown_gateway");
  if (adapter.id === "simulated" ? !simulatedAllowed(gateways) : !adapter.configured) return out(404, "refused", "gateway_disabled");
  let events: VerifiedEvent[];
  try {
    events = await adapter.verifyWebhook(rawBody, headers, nowMs);
  } catch (e) {
    if (e instanceof WebhookRejected) return out(e.reason === "malformed" ? 400 : 401, "refused", e.reason);
    return out(500, "error", "verify_failed");
  }
  let stored = 0;
  let duplicates = 0;
  const ids: string[] = [];
  try {
    await sql.begin(async (tx) => {
      for (const e of events) {
        const r = await record(tx, adapter.id, { eventId: e.eventId, type: e.type, payload: e.payload, event: e.event as Doc, live: e.live });
        if (r.duplicate) duplicates++;
        else {
          stored++;
          ids.push(r.id!);
        }
      }
    });
  } catch {
    // The gateway retries on a 5xx; the event id makes the retry safe.
    return out(500, "error", "store_failed");
  }
  return out(200, "ok", "", stored, duplicates, ids);
}

export const quietLogger = { info() {}, warn() {}, error() {}, debug() {} } as unknown as Logger;
