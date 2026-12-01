import { enqueue } from "@skilient/platform";
import type { Subject } from "../domain/entitlements";
import { checkGrant } from "../domain/entitlements";
import { companyComplete } from "../domain/pricing";
import { refused, refusedWith } from "../refusals";
import { audit, company, keyOf, liveMode, money, plan, stamp, type Doc, type Tx, type Db } from "./db";
import { effective, periodStart, syncPublished, value } from "./entitlements";
import { issue, voidInvoice } from "./invoices";
import { changed, current, expire, quoteFor, subscription, syncPlanGrants } from "./lifecycle";
import { notice } from "./notices";
import { subscriptionJson, history } from "./pages";
import { record } from "./webhooks";
import { GATEWAY_EVENT } from "../domain/gateways/types";
import { tick } from "./tick";
import { day } from "../domain/dates";

/**
 * The staff billing tools (PRD 4b.11): accounts staff on two-factor (plan prices: super admins), every write audited
 * with its state before and after and a reason, in the write's transaction.
 */
const reasonOk = (r: string) => r.trim().length >= 3;

/** `ops_billing_subject(type, id)` without the name (the handler adds it from the owners' facts). */
export async function subjectView(db: Db, type: Subject, id: string): Promise<Doc> {
  const subs = await db<{ id: string }[]>`select id::text from billing.subscriptions where subject_type = ${type} and subject_id = ${id} order by created_at desc limit 20`;
  const subscriptions: Doc[] = [];
  for (const s of subs) {
    const x = (await subscription(db, s.id))!;
    subscriptions.push({ ...(await subscriptionJson(db, x)), ended_at: stamp(x.ended_at), ended_reason: x.ended_reason, created_at: stamp(x.created_at), simulate_fail_next: x.simulate_fail_next });
  }
  const grants = await db<Doc[]>`
    select id::text, key, value, source::text, source_id::text, starts_at, ends_at, reason, consumed, revoked_at, revoked_reason,
           revoked_at is null and starts_at <= now() and (ends_at is null or ends_at > now()) as active
      from billing.entitlement_grants where subject_type = ${type} and subject_id = ${id} order by created_at desc limit 150`;
  const counters = await db<Doc[]>`select key, period_start, used from billing.usage_counters where subject_type = ${type} and subject_id = ${id} order by period_start desc limit 24`;
  const fees = await db<Doc[]>`
    select id::text, kind, amount::float8 as amount, status, invoice_id::text, due_at, dispute_kind, dispute_reason, created_at
      from billing.hire_fees where ${type} = 'org' and org_id = ${id} order by created_at desc`;
  const addOns = await db<Doc[]>`
    select id::text, kind, quantity, amount::float8 as amount, currency, status, live, created_at
      from billing.add_on_orders where ${type} = 'org' and subject_id = ${id} order by created_at desc`;
  const t = (rows: Doc[], ...ks: string[]) => rows.map((r) => ({ ...r, ...Object.fromEntries(ks.map((k) => [k, stamp(r[k] as Date | null)])) }));
  return {
    type,
    id,
    entitlements: await effective(db, type, id),
    subscriptions,
    grants: t(grants, "starts_at", "ends_at", "revoked_at"),
    counters: t(counters, "period_start"),
    hire_fees: t(fees, "due_at", "created_at"),
    add_ons: t(addOns, "created_at"),
    ...(await history(db, type, id)),
  };
}

/** `ops_grant(type, id, key, value, ends, reason)`; `known` says the subject exists (the owners' facts). */
export async function grant(tx: Tx, me: string, p: { type: string; id: string; key: string; value: unknown; endsAt: string | null; reason: string; known: boolean }): Promise<string> {
  const k = await keyOf(tx, p.key);
  if (!k || k.subject !== p.type) throw refused("unknown_entitlement_for_this_kind_of_account");
  const [ok] = await tx<{ ok: boolean }[]>`select ${p.endsAt}::text::timestamptz > now() and ${p.endsAt}::text::timestamptz <= now() + interval '3 years' as ok`;
  if (!p.endsAt || !ok!.ok) throw refused("grants_need_an_expiry_within_three_years");
  if (!p.known) throw refused("not_found");
  const bad = checkGrant(k, p.type as Subject, p.value, "admin");
  if (bad) throw refusedWith(bad[0] as never, ...bad.slice(1));
  if (p.reason.trim().length < 3 || p.reason.trim().length > 500) throw refused("give_a_reason_3_to_500_characters");
  const before = { [k.key]: await value(tx, p.type as Subject, p.id, k.key) };
  const [g] = await tx<Doc[]>`
    insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, ends_at, reason, created_by)
    values (${p.type}, ${p.id}, ${k.key}, ${JSON.stringify(p.value)}::text::jsonb, 'admin', ${p.endsAt}::text::timestamptz, ${p.reason.trim()}, ${me})
    returning id::text, subject_type::text, subject_id::text, key, value, source::text, source_id, starts_at, ends_at, reason, consumed, notice_sent_at, created_by::text, created_at, revoked_at, revoked_reason`;
  await audit(tx, { staffId: me, action: "billing.grant", targetType: p.type, targetId: p.id, reason: p.reason, before, after: { ...g, starts_at: stamp(g!["starts_at"] as Date), ends_at: stamp(g!["ends_at"] as Date), created_at: stamp(g!["created_at"] as Date) } });
  await syncPublished(tx, [{ type: p.type as Subject, id: p.id }]);
  return String(g!["id"]);
}

const grantRow = (g: Doc) => ({ ...g, starts_at: stamp(g["starts_at"] as Date), ends_at: stamp(g["ends_at"] as Date | null), created_at: stamp(g["created_at"] as Date), revoked_at: stamp(g["revoked_at"] as Date | null) });
const GRANT = `id::text, subject_type::text, subject_id::text, key, value, source::text, source_id::text, starts_at, ends_at, reason, consumed, notice_sent_at, created_by::text, created_at, revoked_at, revoked_reason`;

/** `ops_revoke_grant(grant, reason)`. */
export async function revokeGrant(tx: Tx, me: string, grantId: string, reason: string): Promise<void> {
  const [g] = await tx.unsafe<Doc[]>(`select ${GRANT} from billing.entitlement_grants where id = $1 and revoked_at is null for update`, [grantId]);
  if (!g) throw refused("grant_not_found");
  if (!reasonOk(reason)) throw refused("give_a_reason");
  await tx`update billing.entitlement_grants set revoked_at = now(), revoked_reason = ${reason.trim()} where id = ${grantId}`;
  const [after] = await tx.unsafe<Doc[]>(`select ${GRANT} from billing.entitlement_grants where id = $1`, [grantId]);
  await audit(tx, { staffId: me, action: "billing.revoke_grant", targetType: String(g["subject_type"]), targetId: String(g["subject_id"]), reason, before: grantRow(g), after: grantRow(after!) });
  await syncPublished(tx, [{ type: g["subject_type"] as Subject, id: String(g["subject_id"]) }]);
}

/** `ops_quota_override(type, id, key, used, reason)`: what this period's counter shows as used. */
export async function quotaOverride(tx: Tx, me: string, p: { type: string; id: string; key: string; used: number; reason: string }): Promise<void> {
  const k = await keyOf(tx, p.key);
  if (!k || k.kind !== "limit" || k.subject !== p.type || p.used < 0 || p.used > 100000) throw refused("choose_a_metered_entitlement_and_a_count");
  const period = await periodStart(tx, k.subject, p.id, k);
  const [b] = await tx<{ used: number }[]>`select used from billing.usage_counters where subject_type = ${k.subject} and subject_id = ${p.id} and key = ${k.key} and period_start = ${period}::text::timestamptz for update`;
  await tx`
    insert into billing.usage_counters (subject_type, subject_id, key, period_start, used) values (${k.subject}, ${p.id}, ${k.key}, ${period}::text::timestamptz, ${p.used})
    on conflict (subject_type, subject_id, key, period_start) do update set used = excluded.used`;
  await audit(tx, { staffId: me, action: "billing.quota_override", targetType: p.type, targetId: p.id, reason: p.reason, before: { key: k.key, period_start: stamp(period), used: b?.used ?? 0 }, after: { key: k.key, period_start: stamp(period), used: p.used } });
}

/** `ops_comp_plan(type, id, plan, months, reason, po)`. */
export async function compPlan(tx: Tx, me: string, p: { type: string; id: string; plan: string; months: number; reason: string; po: string; known: boolean }): Promise<string> {
  const pl = await plan(tx, p.plan);
  if (!pl || !pl.active || pl.audience !== p.type) throw refused("that_plan_isn_t_for_this_kind_of");
  if (!Number.isInteger(p.months) || p.months < 1 || p.months > 36) throw refused("comp_plans_last_1_to_36_months");
  if (!p.known) throw refused("not_found");
  const s = await current(tx, p.type as Subject, p.id);
  if (s && s.status !== "trialing") throw refused("this_account_already_has_a_plan_let_it");
  const before = await subscriptionJson(tx, s);
  if (s) await expire(tx, s.id, "replaced_by_comp");
  const [n] = await tx<{ id: string }[]>`
    insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, current_period_start, current_period_end, po_number, created_by)
    values (${p.type}, ${p.id}, ${pl.id}, 'active', 'comp', true, 'none', now(), now() + make_interval(months => ${p.months}), ${p.po.trim() || null}, ${me})
    returning id::text`;
  await syncPlanGrants(tx, n!.id);
  await audit(tx, { staffId: me, action: "billing.comp_plan", targetType: p.type, targetId: p.id, reason: p.reason, before, after: await subscriptionJson(tx, await subscription(tx, n!.id)) });
  return n!.id;
}

/** `ops_end_subscription(sub, reason)`. */
export async function endSubscription(tx: Tx, me: string, subId: string, reason: string): Promise<void> {
  const s = await subscription(tx, subId);
  if (!s || !["trialing", "active", "past_due"].includes(s.status)) throw refused("no_running_subscription");
  if (!reasonOk(reason)) throw refused("give_a_reason");
  const before = await subscriptionJson(tx, s);
  await expire(tx, s.id, "ended_by_staff");
  await audit(tx, { staffId: me, action: "billing.end_subscription", targetType: s.subject_type, targetId: s.subject_id, reason, before, after: await subscriptionJson(tx, await subscription(tx, s.id)) });
}

/** `ops_issue_licence(university, level, starts, po, reason)`; `claimed` from market, `billTo` gathered before. */
export async function issueLicence(tx: Tx, me: string, p: { university: string; level: string; starts: string | null; po: string; reason: string; claimed: boolean; billTo: Doc }): Promise<string> {
  const pl = await plan(tx, `uni_${p.level}_yearly`);
  if (!pl || pl.audience !== "university") throw refused("choose_basic_growth_or_campus");
  if (!p.claimed) throw refused("the_university_needs_a_verified_owner_first");
  const po = p.po.trim();
  if (po.length < 1 || po.length > 60) throw refused("enter_the_university_s_purchase_order_number");
  const [t] = await tx<{ start: Date; due: Date }[]>`
    select coalesce(${p.starts}::text::date, (now() at time zone 'Asia/Karachi')::date)::timestamp at time zone 'Asia/Karachi' as start,
           now() + make_interval(days => ${((await tx<{ v: number }[]>`select (value->>'licence_terms_days')::int as v from billing.config where key = 'billing.lifecycle'`)[0]?.v) ?? 30}) as due`;
  const s = await current(tx, "university", p.university);
  const from = s ? s.current_period_end : t!.start;
  const live = await liveMode(tx);
  const q = await quoteFor(tx, "university", p.university, [{ description: `${pl.label} licence, one year from ${day(from)}`, quantity: 1, unit_amount: Number(pl.price_pkr), amount: Number(pl.price_pkr) }], "PKR");
  const invoice = await issue(tx, { type: "university", id: p.university, kind: "invoice", purpose: "licence", quote: q, live, status: "issued", dueAt: t!.due, po, by: me, billTo: p.billTo });
  let subId: string;
  const before = await subscriptionJson(tx, s);
  if (s) {
    const [late] = await tx<{ ok: boolean }[]>`select ${s.gateway} <> 'manual' or ${s.current_period_end}::timestamptz > now() + interval '60 days' as ok`;
    if (late!.ok) throw refused("a_licence_can_be_renewed_in_its_last");
    await tx`update billing.subscriptions set next_plan_id = ${pl.id}, renewal_invoice_id = ${invoice}, po_number = ${po}, updated_at = now() where id = ${s.id}`;
    subId = s.id;
  } else {
    const [n] = await tx<{ id: string }[]>`
      insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end, po_number, created_by)
      values ('university', ${p.university}, ${pl.id}, 'active', 'manual', ${live}, 'bank_transfer', 'PKR', ${pl.price_pkr}, least(${t!.start}::timestamptz, now()),
              greatest(${t!.start}::timestamptz, now()) + interval '1 year', ${po}, ${me})
      returning id::text`;
    subId = n!.id;
    await syncPlanGrants(tx, subId);
  }
  await tx`update billing.tasks set done_at = now(), done_by = ${me}, note = 'licence issued' where kind = 'licence_request' and subject_id = ${p.university} and done_at is null`;
  await notice(tx, "university", p.university, "billing_invoice_issued", invoice, { title: `${pl.label} licence`, due: day(t!.due) });
  await audit(tx, { staffId: me, action: "billing.issue_licence", targetType: "university", targetId: p.university, reason: p.reason, before, after: { ...(await subscriptionJson(tx, await subscription(tx, subId))), invoice_id: invoice } });
  return invoice;
}

const invoiceBrief = async (db: Db, id: string) => {
  const [i] = await db<Doc[]>`select number, status, total::float8 as total from billing.invoices where id = ${id}`;
  return i ?? null;
};

/** `ops_void_invoice(invoice, reason)`. */
export async function voidByStaff(tx: Tx, me: string, invoiceId: string, reason: string): Promise<void> {
  if (!reasonOk(reason)) throw refused("give_a_reason");
  const before = await invoiceBrief(tx, invoiceId);
  await voidInvoice(tx, invoiceId, reason, me);
  const fees = await tx<{ org_id: string }[]>`
    update billing.hire_fees set status = 'void', resolved_at = now(), resolved_by = ${me}, resolution_reason = ${reason.trim()}
     where invoice_id = ${invoiceId} and status in ('invoiced', 'disputed', 'pending') returning org_id::text`;
  if (fees.length) await syncPublished(tx, fees.map((f) => ({ type: "org" as const, id: f.org_id })));
  await audit(tx, { staffId: me, action: "billing.void_invoice", targetType: "invoice", targetId: invoiceId, reason, before, after: await invoiceBrief(tx, invoiceId) });
}

/** `ops_mark_invoice_paid(invoice, reference, reason)`: a bank transfer arrived. */
export async function markPaid(tx: Tx, me: string, invoiceId: string, reference: string, reason: string): Promise<void> {
  const [i] = await tx<{ id: string; status: string; subject_type: Subject; subject_id: string; purpose: string; total: string; currency: string; live: boolean; number: string }[]>`
    select id::text, status, subject_type::text, subject_id::text, purpose, total::text, currency, live, number from billing.invoices where id = ${invoiceId} and kind = 'invoice' for update`;
  if (!i) throw refused("invoice_not_found");
  if (i.status !== "issued") throw refusedWith("this_invoice_is_already", i.status);
  const ref = reference.trim();
  if (ref.length < 3 || ref.length > 100) throw refused("enter_the_bank_reference");
  const kind = i.purpose === "hire_fee" ? "hire_fee" : i.purpose === "licence" ? "licence" : "invoice";
  const [pay] = await tx<{ id: string }[]>`
    insert into billing.payments (subject_type, subject_id, kind, amount, currency, gateway, gateway_payment_id, method, live)
    values (${i.subject_type}, ${i.subject_id}, ${kind}, ${i.total}, ${i.currency}, 'manual', ${`bank:${ref}`}, 'bank_transfer', ${i.live})
    on conflict (gateway, gateway_payment_id) do nothing returning id::text`;
  if (!pay) throw refused("that_bank_reference_is_already_recorded");
  await tx`update billing.payments set invoice_id = ${i.id} where id = ${pay.id}`;
  await tx`update billing.invoices set status = 'paid', paid_at = now(), payment_id = ${pay.id} where id = ${i.id}`;
  await tx`update billing.hire_fees set status = 'paid', resolved_at = now() where invoice_id = ${i.id} and status in ('invoiced', 'disputed', 'pending')`;
  if (i.subject_type === "org") await syncPublished(tx, [{ type: "org", id: i.subject_id }]);
  await audit(tx, { staffId: me, action: "billing.mark_paid", targetType: "invoice", targetId: i.id, reason, before: { number: i.number, status: i.status }, after: { number: i.number, status: "paid", reference: ref, payment_id: pay.id } });
}

/** `ops_refund(payment, amount, reason)`: through the gateway (the billing-refund job), or recorded for a bank transfer. */
export async function refund(tx: Tx, me: string, paymentId: string, amount: number | null, reason: string): Promise<void> {
  const [p] = await tx<{ id: string; amount: string; refunded_amount: string; status: string; currency: string; gateway: string; gateway_payment_id: string; live: boolean }[]>`
    select id::text, amount::text, refunded_amount::text, status, currency, gateway, gateway_payment_id, live from billing.payments where id = ${paymentId}`;
  if (!p) throw refused("payment_not_found");
  const left = money(p.amount) - money(p.refunded_amount);
  const back = amount ?? left;
  if (back <= 0 || back > left) throw refusedWith("refund_between_1_and", left.toFixed(2), p.currency);
  const key = `refund:${p.id}:${(money(p.refunded_amount) + back).toFixed(2)}`;
  if (p.gateway === "manual") {
    await record(tx, "worker", { eventId: `manual-${key}`, type: GATEWAY_EVENT.refunded, payload: { by: me }, event: { gateway: "manual", payment_id: p.gateway_payment_id, amount: back, currency: p.currency }, live: p.live });
    await enqueue(tx, { kind: "billing-events", dedupeKey: `apply:manual-${key}` });
  } else
    await enqueue(tx, {
      kind: "billing-refund",
      dedupeKey: key,
      payload: { kind: "refund", payment_id: p.id, gateway: p.gateway, gateway_payment_id: p.gateway_payment_id, amount: back, currency: p.currency, live: p.live, idempotency_key: key },
    });
  await audit(tx, { staffId: me, action: "billing.refund", targetType: "payment", targetId: p.id, reason, before: { amount: money(p.amount), refunded: money(p.refunded_amount), status: p.status }, after: { amount: money(p.amount), refund_requested: back } });
}

/** `ops_resolve_hire_fee(fee, outcome, reason)`. */
export async function resolveHireFee(tx: Tx, me: string, feeId: string, outcome: string, reason: string): Promise<void> {
  const [f] = await tx<{ id: string; status: string; dispute_kind: string | null; invoice_id: string | null }[]>`
    select id::text, status, dispute_kind, invoice_id::text from billing.hire_fees where id = ${feeId} for update`;
  if (!f) throw refused("fee_not_found");
  if (!["paid", "void", "waived"].includes(outcome) || !["disputed", "invoiced", "pending"].includes(f.status)) throw refused("resolve_an_open_fee_to_paid_void_or");
  if (!reasonOk(reason)) throw refused("give_a_reason");
  if (outcome === "paid") {
    await tx`
      update billing.hire_fees set status = 'invoiced', due_at = greatest(due_at, now() + interval '30 days'), resolved_at = now(), resolved_by = ${me},
             resolution_reason = ${reason.trim()}, overdue_notified_at = null where id = ${f.id}`;
    await tx`update billing.invoices set due_at = greatest(due_at, now() + interval '30 days') where id = ${f.invoice_id} and status = 'issued'`;
  } else {
    if (f.invoice_id) {
      const [open] = await tx`select 1 from billing.invoices where id = ${f.invoice_id} and status = 'issued'`;
      if (open) await voidInvoice(tx, f.invoice_id, reason, me);
    }
    await tx`update billing.hire_fees set status = ${outcome}, resolved_at = now(), resolved_by = ${me}, resolution_reason = ${reason.trim()} where id = ${f.id}`;
  }
  const [after] = await tx<Doc[]>`select status, resolution_reason as resolution, org_id::text from billing.hire_fees where id = ${f.id}`;
  await syncPublished(tx, [{ type: "org", id: String(after!["org_id"]) }]);
  delete after!["org_id"];
  await audit(tx, { staffId: me, action: "billing.resolve_hire_fee", targetType: "hire_fee", targetId: f.id, reason, before: { status: f.status, dispute_kind: f.dispute_kind }, after });
}

const taxRow = (t: Doc | undefined) => (t ? { ...t, created_at: stamp(t["created_at"] as Date) } : null);

/** `ops_set_tax_rate(province, label, rate, from, reason)`. */
export async function setTaxRate(tx: Tx, me: string, p: { province: string; label: string; rate: number; from: string; reason: string }): Promise<string> {
  const [ok] = await tx<{ ok: boolean }[]>`select ${p.from}::text::date >= current_date - 31 as ok`;
  if (p.rate < 0 || p.rate > 0.5 || !p.from || !ok!.ok) throw refused("enter_a_rate_between_0_and_0_5");
  const [before] = await tx<Doc[]>`
    select id::text, province, label, rate::float8 as rate, effective_from::text, reason, entered_by::text, created_at from billing.tax_rates
     where province = ${p.province} and effective_from <= ${p.from}::text::date order by effective_from desc limit 1`;
  const [t] = await tx<Doc[]>`
    insert into billing.tax_rates (province, label, rate, effective_from, reason, entered_by) values (${p.province}, ${p.label.trim()}, ${p.rate}, ${p.from}::text::date, ${p.reason.trim()}, ${me})
    returning id::text, province, label, rate::float8 as rate, effective_from::text, reason, entered_by::text, created_at`;
  await audit(tx, { staffId: me, action: "billing.tax_rate", targetType: "tax_rate", targetId: p.province, reason: p.reason, before: taxRow(before), after: taxRow(t) });
  return String(t!["id"]);
}

/** `ops_simulate(sub, action, reason)`: test tools on a test subscription, then the tick. */
export async function simulate(tx: Tx, me: string, subId: string, action: string, reason: string): Promise<Doc> {
  const s = await subscription(tx, subId, true);
  if (!s) throw refused("subscription_not_found");
  if (s.live || !["simulated", "none", "manual", "comp"].includes(s.gateway)) throw refused("test_tools_only_work_on_test_subscriptions");
  if (action === "fail_next") await tx`update billing.subscriptions set simulate_fail_next = true where id = ${s.id}`;
  else if (action === "renew_now") {
    if (s.status !== "active" && s.status !== "trialing") throw refused("only_a_running_subscription_can_renew");
    await tx`
      update billing.subscriptions set current_period_start = least(current_period_start, now() - interval '1 day'), current_period_end = now(),
             trial_ends_at = case when status = 'trialing' then now() end where id = ${s.id}`;
  } else if (action === "end_grace") {
    if (s.status !== "past_due") throw refused("only_a_past_due_subscription_has_a_grace");
    await tx`update billing.subscriptions set grace_ends_at = now() where id = ${s.id}`;
  } else if (action === "retry_now") {
    if (s.status !== "past_due") throw refused("only_a_past_due_subscription_retries");
    await tx`update billing.subscriptions set next_retry_at = now() where id = ${s.id}`;
  } else throw refused("unknown_test_action");
  const out = await tick(tx);
  delete out["published"];
  await audit(tx, { staffId: me, action: "billing.simulate", targetType: "subscription", targetId: s.id, reason, before: await subscriptionJson(tx, s), after: { ...(await subscriptionJson(tx, await subscription(tx, s.id))), action } });
  return out;
}

/** `ops_billing_tasks()` without names (the handler fills them): open tasks, disputed hiring fees, failed events. */
export async function tasks(db: Db): Promise<Doc[]> {
  const t = await db<Doc[]>`
    select id::text, kind, subject_type::text, subject_id::text, detail, created_at from billing.tasks where done_at is null order by created_at`;
  const f = await db<Doc[]>`
    select id::text, 'hire_fee_dispute' as kind, 'org' as subject_type, org_id::text as subject_id,
           jsonb_build_object('dispute_kind', dispute_kind, 'reason', dispute_reason, 'amount', amount) as detail, disputed_at as created_at
      from billing.hire_fees where status = 'disputed' order by disputed_at`;
  const e = await db<Doc[]>`
    select id::text, 'event_failed' as kind, null as subject_type, null as subject_id, gateway || ' ' || type as name,
           jsonb_build_object('error', error, 'attempts', attempts, 'event_id', event_id) as detail, received_at as created_at
      from billing.webhook_events where processed_at is null and attempts > 0 order by received_at`;
  return [...t, ...f, ...e].map((r) => ({ ...r, created_at: stamp(r["created_at"] as Date) }));
}

/** `ops_close_task(task, note)`. */
export async function closeTask(tx: Tx, me: string, taskId: string, note: string): Promise<void> {
  const [t] = await tx<Doc[]>`select id::text, kind, subject_type::text, subject_id::text, ref_id::text, detail, created_at, done_at, done_by::text, note from billing.tasks where id = ${taskId} and done_at is null for update`;
  if (!t) throw refused("task_not_found");
  await tx`update billing.tasks set done_at = now(), done_by = ${me}, note = ${note.trim()} where id = ${taskId}`;
  const [a] = await tx<Doc[]>`select id::text, kind, subject_type::text, subject_id::text, ref_id::text, detail, created_at, done_at, done_by::text, note from billing.tasks where id = ${taskId}`;
  const row = (x: Doc) => ({ ...x, created_at: stamp(x["created_at"] as Date), done_at: stamp(x["done_at"] as Date | null) });
  await audit(tx, { staffId: me, action: "billing.close_task", targetType: "billing_task", targetId: taskId, reason: note, before: row(t), after: row(a!) });
}

/** `ops_revenue()`: live money only; test payments and comp plans never count. */
export async function revenue(db: Db): Promise<Doc> {
  const [r] = await db<{ v: Doc }[]>`
    select jsonb_build_object(
      'mrr', coalesce((select jsonb_object_agg(x.currency, x.mrr) from (
                select s.currency, round(sum(case p.interval when 'year' then s.period_amount / 12 else s.period_amount end), 2) as mrr
                  from billing.subscriptions s join billing.plans p on p.id = s.plan_id
                 where s.live and s.status in ('active', 'past_due') and s.gateway not in ('comp', 'none') group by s.currency) x), '{}'::jsonb),
      'active_by_plan', coalesce((select jsonb_agg(jsonb_build_object('plan', p.label, 'interval', p.interval, 'audience', p.audience, 'count', x.n) order by p.audience, p.position)
                                    from (select s.plan_id, count(*) as n from billing.subscriptions s where s.live and s.status in ('active', 'past_due') and s.gateway not in ('comp', 'none') group by s.plan_id) x
                                    join billing.plans p on p.id = x.plan_id), '[]'::jsonb),
      'comp_count', (select count(*) from billing.subscriptions s where s.status = 'active' and s.gateway = 'comp'),
      'last_30_days', coalesce((select jsonb_object_agg(x.kind || ':' || x.currency, x.total) from (
                select pay.kind, pay.currency, sum(pay.amount - pay.refunded_amount) as total from billing.payments pay
                 where pay.live and pay.created_at >= now() - interval '30 days' group by pay.kind, pay.currency) x), '{}'::jsonb),
      'churn_30_days', jsonb_build_object(
        'ended', (select count(*) from billing.subscriptions s where s.live and s.ended_at >= now() - interval '30 days' and s.gateway not in ('comp', 'none') and coalesce(s.ended_reason, '') not in ('upgraded')),
        'active_at_start', (select count(*) from billing.subscriptions s where s.live and s.gateway not in ('comp', 'none') and s.created_at < now() - interval '30 days'
                              and (s.ended_at is null or s.ended_at >= now() - interval '30 days'))),
      'hire_fees_open', (select coalesce(sum(f.amount), 0) from billing.hire_fees f join billing.invoices i on i.id = f.invoice_id where i.live and f.status in ('invoiced', 'disputed')),
      'test_payments_30_days', (select count(*) from billing.payments pay where not pay.live and pay.created_at >= now() - interval '30 days')) as v`;
  return r!.v;
}

/** `ops_gateway_activity()`: events per gateway, waiting work, tax rates; readiness is added by the handler. */
export async function gatewayActivity(db: Db): Promise<Doc> {
  const [r] = await db<{ v: Doc }[]>`
    select coalesce((select jsonb_object_agg(x.gateway, jsonb_build_object('last_received_at', x.last_at, 'last_live', x.last_live, 'events_24h', x.n24, 'failed', x.failed))
                       from (select e.gateway, max(e.received_at) as last_at, (array_agg(e.live order by e.received_at desc))[1] as last_live,
                                    count(*) filter (where e.received_at > now() - interval '24 hours') as n24,
                                    count(*) filter (where e.processed_at is null and e.attempts > 0) as failed
                               from billing.webhook_events e group by e.gateway) x), '{}'::jsonb)
           || jsonb_build_object(
                'queue', jsonb_build_object('events', (select count(*) from billing.webhook_events where processed_at is null),
                                            'jobs', (select count(*) from platform.jobs j where j.kind in ('billing-charge', 'billing-refund') and j.status in ('queued', 'running'))),
                'tax_rates', coalesce((select jsonb_agg(jsonb_build_object('province', t.province, 'label', t.label, 'rate', t.rate, 'effective_from', t.effective_from) order by t.province, t.effective_from desc)
                                         from billing.tax_rates t), '[]'::jsonb)) as v`;
  return { ...r!.v, company_complete: companyComplete(await company(db), true), live_mode: await liveMode(db) };
}

/** `ops_plans()`: plans and prices with the number of price changes (the audit log). */
export async function plans(db: Db): Promise<Doc[]> {
  return [
    ...(await db<Doc[]>`
      select p.id, p.label, p.audience::text as audience, p.tier, p.interval, p.price_pkr::float8 as price_pkr, p.price_usd::float8 as price_usd, p.self_serve, p.active,
             (select count(*) from billing.audit_log l where l.target_type = 'plan' and l.target_id = p.id)::int as changes
        from billing.plans p order by p.audience, p.position, p.id`),
  ];
}

/** `ops_set_plan_price(plan, pkr, usd, reason)` (super admin): new subscriptions and renewals use it. */
export async function setPlanPrice(tx: Tx, me: string, p: { plan: string; pkr: number | null; usd: number | null; reason: string }): Promise<void> {
  const reason = p.reason.trim();
  if (reason.length < 3 || reason.length > 500) throw refused("give_a_reason_3_to_500_characters");
  const [pl] = await tx<{ price_pkr: number | null; price_usd: number | null }[]>`select price_pkr::float8 as price_pkr, price_usd::float8 as price_usd from billing.plans where id = ${p.plan} for update`;
  if (!pl) throw refused("unknown_plan");
  if ((pl.price_pkr === null) !== (p.pkr === null) || (pl.price_usd === null) !== (p.usd === null)) throw refused("a_plan_keeps_the_currencies_it_has_staff");
  if ((p.pkr ?? 1) <= 0 || (p.usd ?? 1) <= 0) throw refused("prices_must_be_above_zero");
  if (pl.price_pkr === p.pkr && pl.price_usd === p.usd) throw refused("nothing_changed");
  await tx`update billing.plans set price_pkr = ${p.pkr}, price_usd = ${p.usd} where id = ${p.plan}`;
  await audit(tx, { staffId: me, action: "plan.price", targetType: "plan", targetId: p.plan, reason, before: { price_pkr: pl.price_pkr, price_usd: pl.price_usd }, after: { price_pkr: p.pkr, price_usd: p.usd } }, false);
}

/** `ops_plan_history(plan)` with `$name:` placeholders for the staff. */
export async function planHistory(db: Db, planId: string): Promise<Doc[]> {
  return (
    await db<Doc[]>`select before, after, reason, staff_id::text, created_at from billing.audit_log where target_type = 'plan' and target_id = ${planId} order by created_at desc`
  ).map((l) => ({ before: l["before"], after: l["after"], reason: l["reason"], staff_name: l["staff_id"] ? `$name:${String(l["staff_id"])}` : null, at: stamp(l["created_at"] as Date) }));
}

export { changed };
