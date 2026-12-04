import type postgres from "postgres";
import { importServiceTables, importTableRows, type ImportRow, type TableImportSpec } from "@skilient/platform/import";
import { knownSubjects, syncPublished } from "./entitlements";

/**
 * Billing's side of the W14 cutover import (docs/azure/billing-status.md).
 * Imports plans (prices as changed), entitlement keys/aliases, tax rates, billing details (from orgs & unis),
 * grants, usage counters, trial claims, checkout sessions, subscriptions, payments, gateway webhook events,
 * every invoice and invoice_counters unchanged (gapless series preserved), add-on orders, hiring fees, tasks,
 * reminders, and student member copies. Then runs `entitlements-backfill` once so downstream entitlement copies
 * hold every active grant.
 */
// `entitlement_keys` and `entitlement_key_aliases` are migration-seeded (SELECT-only for `svc_billing`);
// `plans` is migration-seeded (SELECT, UPDATE for `svc_billing`), so plan price changes are applied via UPDATE below.
// `payments` and `invoices` have a mutual FK (`payments.invoice_id` <-> `invoices.payment_id`), so `invoices`
// are inserted first with `payment_id = null`, then `payments`, then `invoices.payment_id` is restored.
const PRE_INVOICE_SPECS: readonly TableImportSpec[] = [
  { table: "tax_rates", conflict: ["id"], mode: "ignore" },
  { table: "details", conflict: ["subject_id"], mode: "upsert" },
  { table: "entitlement_grants", conflict: ["id"] },
  { table: "usage_counters", conflict: ["subject_type", "subject_id", "key", "period_start"], mode: "upsert" },
  { table: "trial_claims", conflict: ["user_id"] },
  { table: "webhook_events", conflict: ["id"] },
  { table: "invoice_counters", conflict: ["series", "year"], mode: "upsert" },
  { table: "add_on_orders", conflict: ["id"] },
];

const POST_PAYMENT_SPECS: readonly TableImportSpec[] = [
  { table: "hire_fees", conflict: ["id"] },
  { table: "tasks", conflict: ["id"] },
  { table: "reminders", conflict: ["subscription_id", "period_end", "kind"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "members", conflict: ["user_id"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  const counts = await importServiceTables(sql, "billing", PRE_INVOICE_SPECS, data);

  // Import invoices -> subscriptions -> checkout_sessions -> payments -> restore invoices.payment_id
  // in exact FK dependency order, breaking the mutual invoices.payment_id <-> payments.invoice_id cycle.
  const invoiceRows = data.invoices ?? [];
  const subscriptionRows = data.subscriptions ?? [];
  const checkoutRows = data.checkout_sessions ?? [];
  const paymentRows = data.payments ?? [];
  await sql.begin(async (tx) => {
    const invoicesWithoutPayment = invoiceRows.map((inv) => ({ ...inv, payment_id: null }));
    counts.invoices = await importTableRows(tx, "billing", "invoices", invoicesWithoutPayment, {
      conflict: ["id"],
      selfRef: { id: "id", parent: "credits_invoice_id" },
    });
    counts.subscriptions = await importTableRows(tx, "billing", "subscriptions", subscriptionRows, { conflict: ["id"] });
    counts.checkout_sessions = await importTableRows(tx, "billing", "checkout_sessions", checkoutRows, { conflict: ["id"] });
    counts.payments = await importTableRows(tx, "billing", "payments", paymentRows, { conflict: ["id"] });
    for (const inv of invoiceRows) {
      if (inv.payment_id != null) {
        await tx`update billing.invoices set payment_id = ${String(inv.payment_id)} where id = ${String(inv.id)} and payment_id is null`;
      }
    }
  });

  const post = await importServiceTables(sql, "billing", POST_PAYMENT_SPECS, data);
  Object.assign(counts, post);

  let plansUpdated = 0;
  if (data.plans && data.plans.length > 0) {
    await sql.begin(async (tx) => {
      for (const p of data.plans!) {
        const res = await tx`
          update billing.plans
             set price_pkr = ${p.price_pkr as number},
                 price_usd = ${p.price_usd as number},
                 active = ${Boolean(p.active ?? true)},
                 grants = ${tx.json((p.grants ?? {}) as postgres.JSONValue)}
           where id = ${String(p.id)}`;
        plansUpdated += res.count;
      }
    });
  }
  counts.plans = plansUpdated;
  return counts;
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "billing", COPY_SPECS, data);
}

export interface BackfillResult {
  subjects: number;
  published: { subject_id: string; key: string; value: unknown }[];
}

/**
 * Runs billing's `entitlements-backfill` once after cutover import so `billing.published` and
 * `entitlement.changed` events reflect every active grant (including beta free-Pro when enabled).
 * Returns the published snapshot so cutover can also populate downstream copies synchronously.
 */
export async function runEntitlementsBackfill(sql: postgres.Sql): Promise<BackfillResult> {
  return sql.begin(async (tx) => {
    const before = await tx<{ id: string; type: "user" | "org" | "university" }[]>`
      select distinct p.subject_id::text as id, k.subject::text as type
        from billing.published p
        join billing.entitlement_keys k
          on k.key = coalesce((select a.key from billing.entitlement_key_aliases a where a.alias = p.name), p.name)`;
    const targets = [...before, ...(await knownSubjects(tx))];
    await syncPublished(tx, targets);
    const published = await tx<{ subject_id: string; key: string; value: unknown }[]>`
      select subject_id::text, name as key, value from billing.published order by subject_id, name`;
    return { subjects: targets.length, published };
  });
}
