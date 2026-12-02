import { startCall, type JobHandler, type Logger, type Schedule } from "@skilient/platform";
import type postgres from "postgres";
import { adapterFor, type BillingGateways } from "./domain/gateways/config";
import type { Currency } from "./domain/gateways/types";
import type { Ports } from "./ports";
import { lifecycle } from "./store/db";
import { knownSubjects, syncPublished } from "./store/entitlements";
import { gather } from "./store/parties";
import { sponsoringUniversities, sync } from "./store/sponsorship";
import { tick } from "./store/tick";
import { apply, applyPending, record } from "./store/webhooks";

/**
 * Billing's schedules (pg_cron today; UTC as there) and their handlers, and the gateway jobs (the billing-worker Edge
 * Function on the stack): renewal charges on saved cards and staff refunds, each outcome recorded as a `worker` event
 * and applied by the same code as a webhook. The entitlements backfill is enqueued once at startup so every copy
 * converges after cutover.
 */
export function billingSchedules(): Schedule[] {
  return [
    { name: "billing-tick", cron: "*/5 * * * *" },
    { name: "billing-events", cron: "* * * * *" },
    // 01:15 PKT, after people's graduate rollover (00:10 PKT), so graduates stop qualifying the same night.
    { name: "sponsorship-sync", cron: "15 20 * * *" },
    { name: "billing-purge", cron: "41 3 * * *" },
  ];
}

export interface JobDeps {
  sql: postgres.Sql;
  logger: Logger;
  ports: Ports;
  gateways: () => Promise<BillingGateways>;
}

interface GatewayJob {
  kind: "charge" | "refund";
  subscription_id?: string;
  payment_id?: string;
  gateway: string;
  live?: boolean;
  saved_method_ref?: string | null;
  customer_ref?: string | null;
  subscription_ref?: string | null;
  gateway_payment_id?: string;
  amount: number | string;
  currency: Currency;
  idempotency_key: string;
  simulate_fail?: boolean;
}

/** Records a worker outcome as an event (its own transaction) and applies it now rather than at the next minute. */
async function outcome(d: JobDeps, eventId: string, type: string, payload: unknown, event: Record<string, unknown>, live: boolean): Promise<void> {
  const r = await d.sql.begin((tx) => record(tx, "worker", { eventId, type, payload, event, live }));
  if (r.id) await apply(d.sql, d.ports, r.id, startCall());
}

export function billingJobs(d: JobDeps): Record<string, JobHandler> {
  return {
    "billing-tick": async (tx) => {
      const days = (await lifecycle(tx)).offer_follow_up_days ?? 45;
      const offers = await d.ports.staleOffers(days, startCall()).catch(() => []);
      await tick(tx, offers);
    },
    "billing-events": async () => {
      await applyPending(d.sql, d.ports);
    },
    "billing-purge": async (tx) => {
      await tx`delete from billing.webhook_events where received_at < now() - interval '400 days' and processed_at is not null`;
    },
    "sponsorship-sync": async (tx) => {
      const unis = await sponsoringUniversities(tx);
      if (unis.length === 0) return;
      const p = await gather(d.ports, startCall(), { universities: unis });
      await sync(tx, { claimed: p.subjects.universities, unis: p.unis });
    },
    // Republishes every subject's values from scratch; subjects no longer known (the beta switched off) are told none.
    "entitlements-backfill": async (tx) => {
      const before = await tx<{ id: string; type: "user" | "org" | "university" }[]>`
        select distinct p.subject_id::text as id, k.subject::text as type from billing.published p join billing.entitlement_keys k on k.key = coalesce((select a.key from billing.entitlement_key_aliases a where a.alias = p.name), p.name)`;
      await syncPublished(tx, [...before, ...(await knownSubjects(tx))]);
    },
    // A charge the gateway can't even attempt goes back to the queue (the platform's back-off); after five tries the
    // renewal is treated as failed (billing_job_failed).
    "billing-charge": async (_tx, job) => {
      const j = job.payload as unknown as GatewayJob;
      const adapter = adapterFor(await d.gateways(), j.gateway);
      try {
        if (!adapter) throw new Error(`no adapter for ${j.gateway}`);
        const res = await adapter.chargeSavedMethod({
          subscriptionId: j.subscription_id!,
          savedMethodRef: j.saved_method_ref,
          customerRef: j.customer_ref,
          subscriptionRef: j.subscription_ref,
          amount: Number(j.amount),
          currency: j.currency,
          idempotencyKey: j.idempotency_key,
          simulateFail: j.simulate_fail,
        });
        if (res.status === "deferred") return;
        await outcome(d, `charge:${j.idempotency_key}`, res.status === "succeeded" ? "payment.succeeded" : "payment.failed", res, {
          subscription_id: j.subscription_id,
          gateway: j.gateway,
          payment_id: res.paymentId,
          amount: Number(j.amount),
          currency: j.currency,
          method: "card",
          reason: res.reason,
        }, Boolean(j.live));
      } catch (e) {
        if (job.attempts + 1 < job.max_attempts) throw e;
        await outcome(d, `charge-error:${j.idempotency_key}`, "payment.failed", { error: (e instanceof Error ? e.message : String(e)).slice(0, 300) }, {
          subscription_id: j.subscription_id,
          gateway: j.gateway,
          reason: "gateway_unavailable",
        }, Boolean(j.live));
      }
    },
    "billing-refund": async (_tx, job) => {
      const j = job.payload as unknown as GatewayJob;
      const adapter = adapterFor(await d.gateways(), j.gateway);
      if (!adapter) throw new Error(`no adapter for ${j.gateway}`);
      const res = await adapter.refund({ gatewayPaymentId: j.gateway_payment_id!, amount: Number(j.amount), currency: j.currency, idempotencyKey: j.idempotency_key });
      if (res.status === "failed") throw new Error(res.error ?? "refund failed");
      if (res.status === "succeeded")
        await outcome(d, j.idempotency_key, "payment.refunded", res, { gateway: j.gateway, payment_id: j.gateway_payment_id, amount: Number(j.amount), currency: j.currency }, Boolean(j.live));
    },
  };
}
