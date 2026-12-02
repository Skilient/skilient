import { day } from "../domain/dates";
import type { Subject } from "../domain/entitlements";
import { lifecycle, plan, type Tx } from "./db";
import { knownSubjects, syncPublished } from "./entitlements";
import { expire, queueCharge, roll } from "./lifecycle";
import { notice } from "./notices";

/**
 * `billing_tick()` (every five minutes): trials that ran out, periods that ended (cancelled, prepaid, a licence
 * renewing on its invoice, a card charge queued, or the end), failed renewals retried on days 1, 3 and 6 then ended
 * after the grace period, licences unpaid past their terms, reminders before a prepaid period ends, abandoned
 * checkouts, overdue hiring fees, a follow-up task for each application at "offer" for 45 days (market's StaleOffers,
 * read by the job before this transaction); then whatever grants ended or counter periods rolled is published.
 */
export async function tick(tx: Tx, offers: readonly { application_id: string; org_id: string; job: string; since: string }[] = []): Promise<Record<string, number>> {
  const out: Record<string, number> = {};
  const l = await lifecycle(tx);

  let n = 0;
  for (const r of await tx<{ id: string }[]>`select id::text from billing.subscriptions where status = 'trialing' and trial_ends_at <= now() order by id for update skip locked`) {
    await expire(tx, r.id, "trial_ended");
    n++;
  }
  out["trials_ended"] = n;

  n = 0;
  for (const r of await tx<{ id: string; cancel_at_period_end: boolean; next_period_paid: boolean; gateway: string; renewal_invoice_id: string | null; payment_method: string; saved_method_ref: string | null }[]>`
    select id::text, cancel_at_period_end, next_period_paid, gateway, renewal_invoice_id::text, payment_method, saved_method_ref
      from billing.subscriptions where status = 'active' and current_period_end <= now() and not charge_pending order by id for update skip locked`) {
    if (r.cancel_at_period_end) await expire(tx, r.id, "cancelled");
    else if (r.next_period_paid) await roll(tx, r.id);
    else if (r.gateway === "manual" && r.renewal_invoice_id) {
      const [i] = await tx<{ subtotal: string }[]>`select subtotal::text from billing.invoices where id = ${r.renewal_invoice_id}`;
      await roll(tx, r.id, Number(i!.subtotal));
    } else if (r.payment_method === "card" && r.saved_method_ref) await queueCharge(tx, r.id);
    else await expire(tx, r.id, r.gateway === "manual" ? "licence_ended" : "period_ended");
    n++;
  }
  out["periods_ended"] = n;

  n = 0;
  for (const r of await tx<{ id: string; grace_ends_at: Date | null; next_retry_at: Date | null; due: boolean; retry: boolean }[]>`
    select id::text, grace_ends_at <= now() as due, next_retry_at is not null and next_retry_at <= now() as retry, grace_ends_at, next_retry_at
      from billing.subscriptions where status = 'past_due' and not charge_pending order by id for update skip locked`) {
    if (r.due) {
      await expire(tx, r.id, "payment_failed");
      n++;
    } else if (r.retry) {
      await queueCharge(tx, r.id);
      n++;
    }
  }
  out["past_due"] = n;

  n = 0;
  for (const r of await tx<{ id: string }[]>`
    select s.id::text from billing.subscriptions s
     where s.gateway = 'manual' and s.status = 'active'
       and exists (select 1 from billing.invoices i where i.subject_type = s.subject_type and i.subject_id = s.subject_id and i.purpose = 'licence'
                      and i.status = 'issued' and i.due_at + make_interval(days => ${l.licence_grace_days ?? 14}) <= now())
     order by s.id for update skip locked`) {
    await expire(tx, r.id, "unpaid");
    n++;
  }
  out["licences_unpaid"] = n;

  n = 0;
  for (const r of await tx<{ id: string; subject_type: Subject; subject_id: string; current_period_end: Date; plan_id: string; days: number }[]>`
    select s.id::text, s.subject_type::text, s.subject_id::text, s.current_period_end, s.plan_id, d.days
      from billing.subscriptions s cross join lateral unnest(${l.reminder_days ?? [7, 3, 1]}::int[]) d(days)
     where s.status = 'active' and s.payment_method in ('wallet', 'bank_transfer') and not s.next_period_paid and not s.cancel_at_period_end
       and s.renewal_invoice_id is null and s.current_period_end > now() and s.current_period_end <= now() + make_interval(days => d.days)
     order by s.id, d.days desc`) {
    const ins = await tx`insert into billing.reminders (subscription_id, period_end, kind) values (${r.id}, ${r.current_period_end}, ${`renew_${r.days}`}) on conflict do nothing`;
    if (ins.count) {
      await notice(tx, r.subject_type, r.subject_id, "billing_renewal_reminder", r.id, { days: r.days, plan: (await plan(tx, r.plan_id))?.label ?? null, ends: day(r.current_period_end) });
      n++;
    }
  }
  out["reminders"] = n;

  await tx`
    update billing.add_on_orders o set status = 'cancelled' from billing.checkout_sessions c
     where c.add_on_order_id = o.id and c.status = 'open' and c.expires_at <= now() and o.status = 'pending'`;
  await tx`update billing.checkout_sessions set status = 'expired', completed_at = now() where status = 'open' and expires_at <= now()`;

  for (const r of await tx<{ org_id: string; invoice_id: string; amount: string }[]>`
    update billing.hire_fees set overdue_notified_at = now() where status = 'invoiced' and due_at < now() and overdue_notified_at is null
    returning org_id::text, invoice_id::text, amount::text`)
    await notice(tx, "org", r.org_id, "billing_hire_fee_overdue", r.invoice_id, { amount: Number(r.amount) });

  for (const o of offers)
    await tx`
      insert into billing.tasks (kind, subject_type, subject_id, ref_id, detail)
      values ('offer_follow_up', 'org', ${o.org_id}, ${o.application_id}, ${JSON.stringify({ job: o.job, since: o.since })}::text::jsonb)
      on conflict do nothing`;

  // Grants that ended on their own (trials, add-ons, admin grants, sponsorships), counter periods that rolled, and
  // organisations whose hiring fee just became overdue.
  const overdue = (await tx<{ id: string }[]>`select distinct org_id::text as id from billing.hire_fees where status = 'invoiced' and due_at < now()`).map((r) => ({ type: "org" as const, id: r.id }));
  out["published"] = await syncPublished(tx, [...(await knownSubjects(tx)), ...overdue]);
  return out;
}
