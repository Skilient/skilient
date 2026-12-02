import { day } from "../domain/dates";
import type { Subject } from "../domain/entitlements";
import { planRank } from "../domain/pricing";
import { refused, refusedWith } from "../refusals";
import { config, lifecycle, limit, liveMode, plan, type Doc, type Tx } from "./db";
import { betaFreePro, entitled } from "./entitlements";
import { issue } from "./invoices";
import { changed, current, expire, quoteFor, syncPlanGrants } from "./lifecycle";
import { notice } from "./notices";

/** `start_trial()`: one 7-day Student Pro trial per active student, no card. */
export async function startTrial(tx: Tx, me: string, card: { role: string; status: string }): Promise<string> {
  const days = (await lifecycle(tx)).trial_days ?? 7;
  if (card.role !== "student" || card.status !== "active") throw refused("the_trial_is_for_students");
  if (await betaFreePro(tx)) throw refused("pro_is_free_during_beta");
  if (await entitled(tx, "user", me, "student.plan")) throw refused("you_already_have_student_pro");
  if (await current(tx, "user", me)) throw refused("you_already_have_a_plan");
  const claimed = await tx`insert into billing.trial_claims (user_id) values (${me}) on conflict do nothing`;
  if (claimed.count === 0) throw refused("you_ve_already_used_your_free_trial");
  const [s] = await tx<{ id: string }[]>`
    insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, current_period_start, current_period_end, trial_ends_at, created_by)
    values ('user', ${me}, 'student_pro_monthly', 'trialing', 'none', false, 'none', now(), now() + make_interval(days => ${days}), now() + make_interval(days => ${days}), ${me})
    returning id::text`;
  await changed(tx, s!.id, "started");
  await syncPlanGrants(tx, s!.id);
  await notice(tx, "user", me, "billing_trial_started", s!.id, { days });
  return s!.id;
}

/** `schedule_plan_change(subject, plan)`: downgrades and interval changes at renewal; "free" cancels at period end. */
export async function schedulePlanChange(tx: Tx, type: Subject, id: string, planId: string): Promise<void> {
  const s = await current(tx, type, id);
  if (!s || s.status === "trialing") throw refused("there_s_no_paid_plan_to_change");
  if (planId === "free") {
    await tx`update billing.subscriptions set cancel_at_period_end = true, next_plan_id = null, updated_at = now() where id = ${s.id}`;
    await changed(tx, s.id, "cancelled");
    await notice(tx, type, id, "billing_plan_changed", s.id, { to: "Free" });
    return;
  }
  const p = await plan(tx, planId);
  if (!p || !p.active || !p.self_serve || p.audience !== type) throw refused("that_plan_isn_t_available_here");
  if (p.id === s.plan_id) {
    await tx`update billing.subscriptions set next_plan_id = null, cancel_at_period_end = false, updated_at = now() where id = ${s.id}`;
    return;
  }
  const cur = (await plan(tx, s.plan_id))!;
  if (planRank(p) > planRank(cur)) throw refused("upgrades_are_paid_now_at_checkout");
  if ((s.currency === "USD" ? p.price_usd : p.price_pkr) === null) throw refusedWith("that_plan_has_no_price", s.currency);
  await tx`update billing.subscriptions set next_plan_id = ${p.id}, cancel_at_period_end = false, updated_at = now() where id = ${s.id}`;
  await notice(tx, type, id, "billing_plan_changed", s.id, { to: p.label });
}

/** `cancel_subscription(subject, resume)`: at period end (a trial ends now), or resumed. */
export async function cancelSubscription(tx: Tx, type: Subject, id: string, resume: boolean): Promise<void> {
  const s = await current(tx, type, id);
  if (!s || s.gateway === "manual" || s.gateway === "comp") throw refused("there_s_no_plan_you_can_cancel_here");
  if (s.status === "trialing") {
    if (resume) return;
    await expire(tx, s.id, "cancelled");
    return;
  }
  await tx`update billing.subscriptions set cancel_at_period_end = ${!resume}, next_plan_id = case when ${resume} then next_plan_id end, updated_at = now() where id = ${s.id}`;
  if (!resume && !s.cancel_at_period_end) await changed(tx, s.id, "cancelled");
}

const PROVINCES = ["Punjab", "Sindh", "KP", "Balochistan", "ICT", "AJK", "GB"];

/** `save_billing_details(subject, p)`: province (organisations), NTN and address on invoices. */
export async function saveDetails(tx: Tx, type: Subject, id: string, p: Record<string, unknown>): Promise<void> {
  const t = (k: string) => (typeof p[k] === "string" && (p[k] as string).trim() !== "" ? (p[k] as string).trim() : null);
  const province = t("province");
  if (province && !PROVINCES.includes(province)) throw refused("choose_a_province");
  if (type === "user") throw refused("students_have_no_invoice_details");
  await tx`
    insert into billing.details (subject_type, subject_id, province, ntn, address)
    values (${type}, ${id}, ${type === "org" ? province : null}, ${t("ntn")}, ${t("address")})
    on conflict (subject_id) do update set province = case when ${type} = 'org' then coalesce(${province}, billing.details.province) else billing.details.province end,
                                           ntn = excluded.ntn, address = excluded.address, updated_at = now()`;
}

/** `request_licence(level, note)`: a task for accounts staff. */
export async function requestLicence(tx: Tx, me: string, universityId: string, level: string, note: string): Promise<void> {
  if (!["basic", "growth", "campus"].includes(level)) throw refused("choose_basic_growth_or_campus");
  if (note.length > 1000) throw refused("keep_the_note_under_1_000_characters");
  await limit(tx, `licence_request:${universityId}`, 3, 86400);
  await tx`
    insert into billing.tasks (kind, subject_type, subject_id, ref_id, detail)
    values ('licence_request', 'university', ${universityId}, gen_random_uuid(), ${JSON.stringify({ level, note: note.trim() || null, by: me })}::text::jsonb)`;
}

/** `dispute_hire_fee(fee, kind, reason)`: within 14 days of the hire. */
export async function disputeHireFee(tx: Tx, orgId: string, feeId: string, kind: string, reason: string): Promise<void> {
  const [f] = await tx<{ id: string; status: string; late: boolean }[]>`
    select id::text, status, created_at < now() - make_interval(days => ${(await lifecycle(tx)).hire_fee_dispute_days ?? 14}) as late
      from billing.hire_fees where id = ${feeId} and org_id = ${orgId} for update`;
  if (!f) throw refused("fee_not_found");
  if (f.status !== "invoiced" && f.status !== "pending") throw refused("this_fee_can_t_be_disputed_now");
  if (f.late) throw refused("disputes_are_open_for_14_days_after_the");
  const r = reason.trim();
  if (!["candidate_withdrew", "marked_in_error"].includes(kind) || r.length < 10 || r.length > 1000) throw refused("say_what_happened_10_to_1_000_characters");
  await tx`update billing.hire_fees set status = 'disputed', dispute_kind = ${kind}, dispute_reason = ${r}, disputed_at = now() where id = ${f.id}`;
}

/**
 * `on_hire_recorded` (market's hire.recorded): the flat fee invoiced, due in 30 days, unless the organisation's plan
 * waives it. Market keeps the hire's own fee status from its side (billing-status.md Q7).
 */
export async function hireFee(tx: Tx, h: { hire_id: string; org_id: string; kind: string; hired_at: string }, billTo: Doc): Promise<string> {
  const [seen] = await tx`select 1 from billing.hire_fees where hire_id = ${h.hire_id}`;
  if (seen) return "duplicate";
  const kind = h.kind === "intern" ? "intern" : "full_time";
  const amount = Number((await config<Record<string, number>>(tx, "billing.hire_fees"))[kind] ?? 0);
  if ((await entitled(tx, "org", h.org_id, "hire_fee.waived")) || amount <= 0) {
    await tx`insert into billing.hire_fees (hire_id, org_id, kind, amount, status, resolution_reason) values (${h.hire_id}, ${h.org_id}, ${kind}, ${amount}, 'waived', 'waived by the plan')`;
    return "waived";
  }
  const days = (await lifecycle(tx)).hire_fee_due_days ?? 30;
  const [d] = await tx<{ due: Date }[]>`select now() + make_interval(days => ${days}) as due`;
  const line = { description: `Hiring fee: ${kind === "intern" ? "internship" : "full-time"} hire on ${day(new Date(h.hired_at))}`, quantity: 1, unit_amount: amount, amount };
  const invoice = await issue(tx, { type: "org", id: h.org_id, kind: "invoice", purpose: "hire_fee", quote: await quoteFor(tx, "org", h.org_id, [line], "PKR"), live: await liveMode(tx), status: "issued", dueAt: d!.due, billTo });
  await tx`insert into billing.hire_fees (hire_id, org_id, kind, amount, status, invoice_id, due_at) values (${h.hire_id}, ${h.org_id}, ${kind}, ${amount}, 'invoiced', ${invoice}, ${d!.due})`;
  await notice(tx, "org", h.org_id, "billing_hire_fee", invoice, { amount, kind, due: day(d!.due) });
  return "invoiced";
}
