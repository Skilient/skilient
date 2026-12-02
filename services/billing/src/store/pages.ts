import { finalYear } from "../domain/dates";
import { planRank } from "../domain/pricing";
import type { Subject } from "../domain/entitlements";
import { companyComplete } from "../domain/pricing";
import type { OrgFacts, UniFacts } from "../ports";
import { refused } from "../refusals";
import { company, liveMode, now, stamp, type Db, type Doc } from "./db";
import { betaFreePro, effective, entitled, quotaStatus, value } from "./entitlements";
import { BETA_MESSAGE } from "../domain/registry";
import { current, type Subscription } from "./lifecycle";
import { detailsOf } from "./parties";

/** `subscription_json(s)`: the page's view of a subscription (null for none). */
export async function subscriptionJson(db: Db, s: Subscription | undefined): Promise<Doc | null> {
  if (!s) return null;
  const [p] = await db<{ label: string; tier: string; interval: string }[]>`select label, tier, interval from billing.plans where id = ${s.plan_id}`;
  const [n] = s.next_plan_id ? await db<{ label: string }[]>`select label || case interval when 'year' then ' (yearly)' else ' (monthly)' end as label from billing.plans where id = ${s.next_plan_id}` : [];
  return {
    id: s.id,
    plan_id: s.plan_id,
    plan: p?.label ?? null,
    tier: p?.tier ?? null,
    interval: p?.interval ?? null,
    status: s.status,
    gateway: s.gateway,
    live: s.live,
    payment_method: s.payment_method,
    currency: s.currency,
    current_period_start: stamp(s.current_period_start),
    current_period_end: stamp(s.current_period_end),
    cancel_at_period_end: s.cancel_at_period_end,
    next_period_paid: s.next_period_paid,
    next_plan_id: s.next_plan_id,
    next_plan: n?.label ?? null,
    trial_ends_at: stamp(s.trial_ends_at),
    grace_ends_at: stamp(s.grace_ends_at),
    po_number: s.po_number,
    saved_card: s.saved_method_ref !== null,
  };
}

/** `billing_history(type, id)`: the latest 50 payments and 100 documents. */
export async function history(db: Db, type: Subject, id: string): Promise<Doc> {
  const payments = await db<Doc[]>`
    select id::text, kind, amount::float8 as amount, currency, method, status, refunded_amount::float8 as refunded_amount, live, gateway, invoice_id::text, created_at
      from billing.payments where subject_type = ${type} and subject_id = ${id} order by created_at desc limit 50`;
  const invoices = await db<Doc[]>`
    select id::text, number, kind, purpose, total::float8 as total, currency, status, issued_at, due_at, live, cardinality(draft_reasons) > 0 as draft
      from billing.invoices where subject_type = ${type} and subject_id = ${id} order by issued_at desc limit 100`;
  const t = (r: Doc, ...ks: string[]) => ({ ...r, ...Object.fromEntries(ks.map((k) => [k, stamp(r[k] as Date | null)])) });
  return { payments: payments.map((r) => t(r, "created_at")), invoices: invoices.map((r) => t(r, "issued_at", "due_at")) };
}

/** `public_plans()`: every active plan with its price and grants, for the signed-out marketing pages. */
export async function publicPlans(db: Db): Promise<Doc[]> {
  return await db<Doc[]>`
    select id, audience::text as audience, tier, label, interval, price_pkr::float8 as price_pkr, self_serve, position, grants
      from billing.plans where active order by audience, position, interval`;
}

export async function plansFor(db: Db, type: Subject): Promise<Doc[]> {
  const rows = await db<Doc[]>`
    select id, tier, label, interval, price_pkr::float8 as price_pkr, price_usd::float8 as price_usd, grants, self_serve, position
      from billing.plans where active and audience = ${type} order by position`;
  return rows.map((p) => ({ id: p["id"], tier: p["tier"], label: p["label"], interval: p["interval"], price_pkr: p["price_pkr"], price_usd: p["price_usd"], grants: p["grants"], self_serve: p["self_serve"], rank: planRank(p as never) }));
}

/**
 * `billing_overview(subject)`: everything a billing page shows, in one call. Organisations' members, live and paused
 * posts are market's; web reads them from market's own pages (W13), so they are not repeated here.
 */
export async function overview(db: Db, type: Subject, id: string, p: { name: string | null; org?: OrgFacts | null; uniName?: (u: string) => string | null }): Promise<Doc> {
  const s = await current(db, type, id);
  const details = type === "user" ? null : await detailsOf(db, id);
  const [claim] = type === "user" ? await db<{ n: number }[]>`select count(*)::int as n from billing.trial_claims where user_id = ${id}` : [{ n: 1 }];
  const pro = type === "user" ? await entitled(db, "user", id, "student.plan") : false;
  const [sp] =
    type === "user"
      ? await db<{ source_id: string; ends_at: Date | null }[]>`
          select source_id::text, ends_at from billing.entitlement_grants
           where subject_type = 'user' and subject_id = ${id} and key = 'student.plan' and source = 'sponsorship'
             and revoked_at is null and starts_at <= now() and (ends_at is null or ends_at > now()) limit 1`
      : [];
  const hireFees =
    type === "org"
      ? (
          await db<Doc[]>`
            select id::text, kind, amount::float8 as amount, status, invoice_id::text, due_at, created_at, dispute_kind, resolution_reason,
                   status in ('invoiced', 'pending') and created_at > now() - interval '14 days' as can_dispute
              from billing.hire_fees where org_id = ${id} order by created_at desc limit 50`
        ).map((f) => ({ ...f, due_at: stamp(f["due_at"] as Date | null), created_at: stamp(f["created_at"] as Date) }))
      : null;
  // The beta: the message, and every Student Pro feature a student gets free, with what it gives.
  const free = await betaFreePro(db);
  const beta = free
    ? {
        free_pro: true,
        message: BETA_MESSAGE,
        features: (
          await db<{ key: string; label: string; value: unknown }[]>`
            select k.key, k.label, g.value from billing.plans p cross join lateral jsonb_each(p.grants) g join billing.entitlement_keys k on k.key = g.key
             where p.id = 'student_pro_monthly' and g.key <> 'student.plan' order by k.label`
        ).map((f) => ({ key: f.key, label: f.label, value: f.value })),
      }
    : { free_pro: false, message: null, features: [] };
  return {
    subject_type: type,
    subject_id: id,
    name: p.name,
    beta,
    subscription: await subscriptionJson(db, s),
    entitlements: await effective(db, type, id),
    plans: (await plansFor(db, type)).map((pl) => (free && pl["id"] && String(pl["id"]).startsWith("student_pro") ? { ...pl, free_during_beta: true } : pl)),
    trial_available: type === "user" && !free && claim!.n === 0 && !s && !pro,
    sponsored: sp ? { university: p.uniName?.(sp.source_id) ?? null, ends_at: stamp(sp.ends_at) } : null,
    details: details ? { province: details.province, ntn: details.ntn, address: details.address } : null,
    hire_fees: hireFees,
    live_posts: type === "org" ? (p.org?.live_posts ?? 0) : null,
    company_complete: companyComplete(await company(db), true),
    live_mode: await liveMode(db),
    ...(await history(db, type, id)),
  };
}

/** `invoice_document(id)`'s row, in one trip (the handler checks who may read it). */
export async function invoiceRow(db: Db, invoiceId: string): Promise<Doc | null> {
  const [i] = await db<Doc[]>`
    select i.id::text, i.number, i.kind, i.purpose, i.lines, i.subtotal::float8 as subtotal, i.tax_lines, i.tax_total::float8 as tax_total, i.total::float8 as total,
           i.currency, i.status, i.issued_at, i.due_at, i.paid_at, i.voided_at, i.po_number, i.bill_to, i.seller, to_jsonb(i.draft_reasons) as draft_reasons, i.live,
           i.content_hash, (select c.number from billing.invoices c where c.id = i.credits_invoice_id) as credits, i.subject_type::text, i.subject_id::text
      from billing.invoices i where i.id = ${invoiceId}`;
  return i ?? null;
}

/** `invoice_document(id)`: everything the PDF prints, for its readers and accounts staff. */
export function invoiceDocument(i: Doc | null, allowed: boolean): Doc {
  if (!i || !allowed) throw refused("invoice_not_found");
  const out: Doc = { ...i };
  delete out["subject_id"];
  for (const k of ["issued_at", "due_at", "paid_at", "voided_at"]) out[k] = stamp(i[k] as Date | null);
  out["pay_by_bank"] = i["kind"] === "invoice" && i["status"] === "issued" && (i["subject_type"] === "org" || i["subject_type"] === "university");
  return out;
}

/** `org_plan()`: the organisation's plan page. */
export async function orgPlan(db: Db, orgId: string, org: OrgFacts | null): Promise<Doc> {
  const q = (await quotaStatus(db, "org", orgId, "contact.credits"))!;
  const e = (k: string) => entitled(db, "org", orgId, k);
  const verified = org?.status === "verified";
  const has = async (k: string) => verified && (await e(k));
  return {
    plan: await value(db, "org", orgId, "org.plan"),
    seats_limit: Number(await value(db, "org", orgId, "org.seats")),
    seats_used: org?.seats_used ?? 0,
    contact_credits_limit: Number(q["limit"]) + Number(q["extras"]),
    contact_credits_used: q["used"],
    active_posts_limit: Number(await value(db, "org", orgId, "jobs.active_posts")),
    entitlements: {
      "talent.full_profile": await has("talent.full_profile"),
      saved_searches: await has("recruit.saved_searches"),
      analytics: await has("recruit.analytics"),
      "competitions.create": await has("competitions.run"),
      "api.access": await has("api.access"),
      "recruit.shortlists": await has("recruit.shortlists"),
    },
  };
}

/** Hides counts below five (`hide_small`). */
const hideSmall = (n: number) => (n < 5 ? null : n);

/** `uni_sponsorship()`: the university's sponsorship page (counts below five hidden). */
export async function uniSponsorship(db: Db, universityId: string, p: { claimed: boolean; facts: UniFacts | null; requests: unknown[] }): Promise<Doc> {
  const at = await now(db);
  const year = finalYear(at, p.facts?.finalYearBatch ?? null);
  const [c] = await db<{ final_year: number; everyone: number; grants: number }[]>`
    select (select count(*) from billing.members m where m.university_id = ${universityId} and m.role = 'student' and m.status = 'active' and m.graduation_year = ${year})::int as final_year,
           (select count(*) from billing.members m where m.university_id = ${universityId} and m.role = 'student' and m.status = 'active')::int as everyone,
           (select count(distinct g.subject_id) from billing.entitlement_grants g where g.source = 'sponsorship' and g.source_id = ${universityId} and g.key = 'student.plan'
              and g.revoked_at is null and (g.ends_at is null or g.ends_at > now()))::int as grants`;
  const plan = p.claimed ? (((await value(db, "university", universityId, "uni.plan")) as string | null) ?? "free") : "free";
  return {
    plan,
    final_year: year,
    exception: p.facts?.finalYearBatch ?? null,
    eligible_final_year: hideSmall(c!.final_year),
    eligible_all: hideSmall(c!.everyone),
    active_grants: hideSmall(c!.grants),
    sponsored_level: await value(db, "university", universityId, "uni.sponsored_pro"),
    requests: p.requests,
  };
}
