import type { Subject } from "../domain/entitlements";
import { checkGateway, planLine, planRank, upgradeCredit, type Quote } from "../domain/pricing";
import { refused, refusedWith } from "../refusals";
import { config, lifecycle, limit, money, plan, stamp, type Doc, type Tx, type Db } from "./db";
import { betaFreePro } from "./entitlements";
import { current, quoteFor } from "./lifecycle";
import { detailsOf } from "./parties";

/**
 * Checkout (PRD 4b.5): the amount and tax come from plans, add-on config and tax rates only; the gateway's signed
 * result arrives as a webhook. The same click twice (same idempotency key) returns the same session.
 */
export interface Opened {
  session_id: string;
  amount: number;
  currency: "PKR" | "USD";
  gateway: string;
  live: boolean;
  status: string;
  quote: Quote;
}

const KEY = /^.{16,80}$/s;

/** `open_session(...)`. */
async function openSession(
  tx: Tx,
  me: string,
  p: { type: Subject; id: string; purpose: "subscription" | "add_on" | "invoice"; plan?: string | null; change?: string | null; addOn?: string | null; invoice?: string | null; quote: Quote; gateway: string; key: string },
): Promise<Opened> {
  if (!KEY.test(p.key)) throw refused("invalid_checkout_key");
  const [c] = await tx<{ id: string; amount: string; currency: "PKR" | "USD"; gateway: string; live: boolean; status: string; quote: Quote }[]>`
    select id::text, amount::text, currency, gateway, live, status, quote from billing.checkout_sessions where created_by = ${me} and idempotency_key = ${p.key}`;
  if (c) return { session_id: c.id, amount: money(c.amount), currency: c.currency, gateway: c.gateway, live: c.live, status: c.status, quote: c.quote };
  await limit(tx, `checkout:${me}`, 30, 3600);
  if (p.quote.total < 1) throw refused("nothing_to_pay");
  const minutes = (await lifecycle(tx)).checkout_minutes ?? 60;
  const live = p.gateway !== "simulated";
  const [s] = await tx<{ id: string }[]>`
    insert into billing.checkout_sessions (subject_type, subject_id, created_by, purpose, plan_id, change, add_on_order_id, invoice_id, quote, amount, currency, gateway, live, idempotency_key, expires_at)
    values (${p.type}, ${p.id}, ${me}, ${p.purpose}, ${p.plan ?? null}, ${p.change ?? null}, ${p.addOn ?? null}, ${p.invoice ?? null}, ${JSON.stringify(p.quote)}::text::jsonb,
            ${p.quote.total}, ${p.quote.currency}, ${p.gateway}, ${live}, ${p.key}, now() + make_interval(mins => ${minutes}))
    returning id::text`;
  return { session_id: s!.id, amount: p.quote.total, currency: p.quote.currency, gateway: p.gateway, live, status: "open", quote: p.quote };
}

/** The checks `create_checkout` made of the subject itself (from people's card and market's facts). */
export interface SubjectState {
  /** user: the student's role; org: whether verified. */
  role?: string;
  verified?: boolean;
}

/** `create_checkout(subject, plan, currency, gateway, key)`. */
export async function createCheckout(tx: Tx, me: string, type: Subject, id: string, state: SubjectState, p: { plan: string; currency: string; gateway: string; key: string }): Promise<Opened> {
  const pl = await plan(tx, p.plan);
  if (!pl || !pl.active || !pl.self_serve || pl.audience !== type) throw refused("that_plan_isn_t_available_here");
  if (type === "user" && state.role !== "student") throw refused("student_pro_is_for_students");
  if (type === "user" && (await betaFreePro(tx))) throw refused("pro_is_free_during_beta");
  if (type === "org" && !state.verified) throw refused("your_organisation_needs_to_be_verified_before_it");
  if (type === "org" && p.currency === "PKR" && !(await detailsOf(tx, id)).province) throw refused("add_your_organisation_s_province_first_it_decide");
  if (!p.currency || !checkGateway(p.gateway, p.currency) || (type !== "org" && p.currency !== "PKR")) throw refused("that_payment_option_isn_t_available");
  const price = p.currency === "USD" ? pl.price_usd : pl.price_pkr;
  if (price === null) throw refusedWith("that_plan_has_no_price", p.currency);
  const s = await current(tx, type, id);
  let change = "new";
  let credit = 0;
  const [n] = await tx<{ now: Date }[]>`select now()`;
  if (s && s.status !== "trialing") {
    const cur = (await plan(tx, s.plan_id))!;
    if (s.plan_id === pl.id) {
      if (s.status === "past_due" || (["wallet", "bank_transfer"].includes(s.payment_method) && !s.next_period_paid && s.current_period_end.getTime() < n!.now.getTime() + 14 * 86400_000)) change = "renew_prepaid";
      else throw refused("you_re_already_on_this_plan");
    } else if (planRank(pl) > planRank(cur)) {
      change = "upgrade";
      if (s.currency === p.currency && Number(s.period_amount) > 0) credit = upgradeCredit(Number(s.period_amount), s.current_period_start, s.current_period_end, n!.now, Number(price));
    } else throw refused("downgrades_take_effect_at_renewal_choose_it_unde");
  }
  const lines = [planLine(pl, Number(price))];
  if (credit > 0) lines.push({ description: "Unused time on your current plan", quantity: 1, unit_amount: -credit, amount: -credit });
  return openSession(tx, me, { type, id, purpose: "subscription", plan: pl.id, change, quote: await quoteFor(tx, type, id, lines, p.currency as "PKR" | "USD"), gateway: p.gateway, key: p.key });
}

/** `create_add_on_checkout(kind, quantity, job, currency, gateway, key)`; `liveJobs` are market's live posts of the organisation. */
export async function createAddOnCheckout(
  tx: Tx,
  me: string,
  orgId: string,
  verified: boolean,
  liveJobs: readonly string[],
  p: { kind: string; quantity: number; job: string | null; currency: string; gateway: string; key: string },
): Promise<Opened> {
  const cfg = (await config<Record<string, { pkr: number; usd: number; min?: number; max?: number; days: number }>>(tx, "billing.add_ons"))[p.kind];
  if (!cfg) throw refused("unknown_add_on");
  if (!verified) throw refused("your_organisation_needs_to_be_verified_first");
  if (!p.currency || !checkGateway(p.gateway, p.currency)) throw refused("that_payment_option_isn_t_available");
  if (p.currency === "PKR" && !(await detailsOf(tx, orgId)).province) throw refused("add_your_organisation_s_province_first_it_decide");
  const unit = Number(p.currency === "USD" ? cfg.usd : cfg.pkr);
  let qty = p.quantity || 1;
  if (p.kind === "contact_credits") {
    if (qty < (cfg.min ?? 1) || qty > (cfg.max ?? 100)) throw refusedWith("buy_between_and_credits", cfg.min ?? 1, cfg.max ?? 100);
  } else {
    qty = 1;
    if (!p.job || !liveJobs.includes(p.job)) throw refused("only_a_live_post_of_yours_can_be");
    const [s] = await tx`select 1 from billing.add_on_orders where job_id = ${p.job} and status = 'fulfilled' and sponsored_until > now()`;
    if (s) throw refused("that_post_is_already_sponsored");
  }
  const description = p.kind === "contact_credits" ? `Contact credits (valid ${cfg.days} days)` : `Sponsored job post (${cfg.days} days)`;
  const amount = Math.round(unit * qty * 100) / 100;
  const [o] = await tx<{ id: string }[]>`
    insert into billing.add_on_orders (subject_type, subject_id, kind, quantity, job_id, amount, currency, live, created_by)
    values ('org', ${orgId}, ${p.kind}, ${qty}, ${p.kind === "sponsored_post" ? p.job : null}, ${amount}, ${p.currency}, ${p.gateway !== "simulated"}, ${me})
    returning id::text`;
  const q = await quoteFor(tx, "org", orgId, [{ description, quantity: qty, unit_amount: unit, amount }], p.currency as "PKR" | "USD");
  return openSession(tx, me, { type: "org", id: orgId, purpose: "add_on", addOn: o!.id, quote: q, gateway: p.gateway, key: p.key });
}

/** `create_invoice_checkout(subject, invoice, gateway, key)`. */
export async function createInvoiceCheckout(tx: Tx, me: string, type: Subject, id: string, p: { invoice: string; gateway: string; key: string }): Promise<Opened> {
  const [i] = await tx<{ id: string; status: string; currency: "PKR" | "USD"; live: boolean; lines: Quote["lines"]; subtotal: string; tax_lines: Quote["tax_lines"]; tax_total: string; total: string; draft_reasons: string[] }[]>`
    select id::text, status, currency, live, lines, subtotal::text, tax_lines, tax_total::text, total::text, draft_reasons
      from billing.invoices where id = ${p.invoice} and subject_type = ${type} and subject_id = ${id} and kind = 'invoice'`;
  if (!i) throw refused("invoice_not_found");
  if (i.status !== "issued") throw refusedWith("this_invoice_is_already", i.status);
  if (!checkGateway(p.gateway, i.currency) || (i.live && p.gateway === "simulated")) throw refused("that_payment_option_isn_t_available_for_this");
  const q: Quote = { lines: i.lines, subtotal: money(i.subtotal), tax_lines: i.tax_lines, tax_total: money(i.tax_total), total: money(i.total), currency: i.currency, draft_reasons: i.draft_reasons, document: "invoice" };
  return openSession(tx, me, { type, id, purpose: "invoice", invoice: i.id, quote: q, gateway: p.gateway, key: p.key });
}

/** `checkout_session_title(session)`. */
export async function sessionTitle(db: Db, sessionId: string): Promise<string | null> {
  const [r] = await db<{ title: string | null }[]>`
    select case c.purpose
             when 'subscription' then (select p.label from billing.plans p where p.id = c.plan_id)
             when 'add_on' then (select case o.kind when 'contact_credits' then o.quantity || ' contact credits' else 'Sponsored job post' end from billing.add_on_orders o where o.id = c.add_on_order_id)
             else (select 'Invoice ' || i.number from billing.invoices i where i.id = c.invoice_id) end as title
      from billing.checkout_sessions c where c.id = ${sessionId}`;
  return r?.title ?? null;
}

/** `checkout_session(id)`'s row, in one trip (the handler checks who may see it). */
export async function checkoutSessionRow(db: Db, sessionId: string): Promise<Doc | null> {
  const [c] = await db<Doc[]>`
    select c.id::text, c.subject_type::text, c.subject_id::text, c.created_by::text, c.purpose, c.change,
           case when c.status = 'open' and c.expires_at <= now() then 'expired' else c.status end as status,
           c.amount::float8 as amount, c.currency, c.gateway, c.live, c.quote, c.failure_reason, c.expires_at, c.completed_at,
           case c.purpose
             when 'subscription' then (select p.label || case p.interval when 'year' then ' · yearly' else ' · monthly' end from billing.plans p where p.id = c.plan_id)
             when 'add_on' then (select case o.kind when 'contact_credits' then o.quantity || ' contact credits' else 'Sponsored job post' end from billing.add_on_orders o where o.id = c.add_on_order_id)
             else (select 'Invoice ' || i.number from billing.invoices i where i.id = c.invoice_id) end as title
      from billing.checkout_sessions c where c.id = ${sessionId}`;
  return c ?? null;
}

/**
 * `checkout_session(id)`: what the checkout and return pages show. Only the person who started it or the subject's
 * readers; organisation and university billing needs two-factor here too.
 */
export function checkoutSession(c: Doc | null, me: string | null, aal: string | null, readers: (type: Subject, id: string) => boolean): Doc {
  if (!c || !me || !(c["created_by"] === me || readers(c["subject_type"] as Subject, String(c["subject_id"])))) throw refused("checkout_not_found");
  if (c["subject_type"] !== "user" && aal !== "aal2") throw refused("turn_on_two_factor_sign_in_to_pay");
  const t = c["subject_type"] as Subject;
  return {
    id: c["id"],
    subject_type: t,
    purpose: c["purpose"],
    change: c["change"],
    status: c["status"],
    amount: c["amount"],
    currency: c["currency"],
    gateway: c["gateway"],
    live: c["live"],
    quote: c["quote"],
    failure_reason: c["failure_reason"],
    expires_at: stamp(c["expires_at"] as Date),
    completed_at: stamp(c["completed_at"] as Date | null),
    title: c["title"],
    recurring_allowed: c["purpose"] === "subscription",
    return_to: t === "user" ? "/settings/billing" : t === "org" ? "/org/billing" : "/uni/billing",
  };
}

/** `cancel_checkout(id)`: only the person who started it; the add-on order goes with it. */
export async function cancelCheckout(tx: Tx, me: string, sessionId: string): Promise<void> {
  const r = await tx`update billing.checkout_sessions set status = 'cancelled', completed_at = now() where id = ${sessionId} and created_by = ${me} and status = 'open' returning add_on_order_id`;
  if (r.count && r[0]!["add_on_order_id"]) await tx`update billing.add_on_orders set status = 'cancelled' where id = ${r[0]!["add_on_order_id"] as string} and status = 'pending'`;
}

/** The subject and the session's owner, for gathering parties before a payment is applied. */
export async function sessionSubject(db: Db, sessionId: string): Promise<{ type: Subject; id: string } | null> {
  const [c] = await db<{ type: Subject; id: string }[]>`select subject_type::text as type, subject_id::text as id from billing.checkout_sessions where id = ${sessionId}`;
  return c ?? null;
}
