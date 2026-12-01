import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { createScheduler, createWorker, defineService, enqueue, type Consumer, type Scheduler, type Secrets, type Worker } from "@skilient/platform";
import type postgres from "postgres";
import { createApi } from "./api";
import { callers } from "./authorize";
import { billingGateways, type BillingGateways } from "./domain/gateways/config";
import { billingJobs, billingSchedules } from "./jobs";
import { ports } from "./ports";
import { copiesConsumer } from "./store/consumers";

let sql: postgres.Sql | undefined;
let consumers: Consumer[] = [];
let worker: Worker | undefined;
let scheduler: Scheduler | undefined;

/** Tests set a fetch for the real adapters (they never reach a gateway); production leaves it unset. */
export const testing: { fetch: typeof fetch | undefined } = { fetch: undefined };

/** The stack's Edge Function secret names, and the Key Vault secret each now lives in. */
export const SECRET_NAMES: Record<string, string> = {
  SIMULATED_GATEWAY_SECRET: "billing-simulated-secret",
  SAFEPAY_API_KEY: "billing-safepay-api-key",
  SAFEPAY_SECRET_KEY: "billing-safepay-secret-key",
  SAFEPAY_WEBHOOK_SECRET: "billing-safepay-webhook-secret",
  PADDLE_API_KEY: "billing-paddle-api-key",
  PADDLE_WEBHOOK_SECRET: "billing-paddle-webhook-secret",
};
/** Which gateway takes which currency and the adapters' modes: plain variables, not secrets. */
const VARIABLES = ["BILLING_GATEWAY_LOCAL", "BILLING_GATEWAY_MOR", "BILLING_ALLOW_SIMULATED", "SAFEPAY_ENVIRONMENT", "PADDLE_ENVIRONMENT"];

async function optional(secrets: Secrets, name: string): Promise<string | undefined> {
  try {
    return await secrets.get(name);
  } catch {
    return undefined;
  }
}

/**
 * billing (W12): entitlements, plans, usage, checkout, subscriptions, payments, gateway events, invoices, hiring fees,
 * sponsorship and the staff billing tools.
 *
 * Variables: BILLING_JOBS (off: no consumers, schedules or job worker; for tests), BILLING_GATEWAY_LOCAL (simulated |
 * safepay), BILLING_GATEWAY_MOR (simulated | paddle), BILLING_ALLOW_SIMULATED (1: the simulated gateway alongside a real
 * one in production), SAFEPAY_ENVIRONMENT and PADDLE_ENVIRONMENT (production | sandbox), APP_URL. Secrets (Key Vault):
 * billing-simulated-secret (32 characters or more) and the real gateways' keys (SECRET_NAMES); a gateway without its
 * secrets stays disabled. Nothing goes live: the real adapters' CONFIRM markers stay until a sandbox confirms them.
 */
export default defineService({
  name: "billing",
  contract: BillingService,
  callers,
  async create(deps) {
    sql = deps.database();
    const p = ports(deps.clients);
    const values = new Map<string, string>();
    const env = (name: string) => values.get(name);
    const load = async (): Promise<BillingGateways> => {
      for (const v of VARIABLES) {
        const x = process.env[v];
        if (x) values.set(v, x);
        else values.delete(v);
      }
      for (const [name, secret] of Object.entries(SECRET_NAMES)) {
        const x = await optional(deps.secrets, secret);
        if (x) values.set(name, x);
        else values.delete(name);
      }
      return billingGateways(env, { appUrl: process.env["APP_URL"] ?? "http://localhost:3000", production: Boolean(process.env["KEY_VAULT_URL"]), ...(testing.fetch ? { fetch: testing.fetch } : {}) });
    };
    let cached: { at: number; g: BillingGateways } | undefined;
    const gateways = async () => {
      if (!cached || Date.now() - cached.at > 60_000) cached = { at: Date.now(), g: await load() };
      return cached.g;
    };
    if (!(await gateways()).simulated.configured) deps.logger.warn("billing.simulated_not_configured", { action: "startup", outcome: "refused" });
    if (process.env["BILLING_JOBS"] !== "off") {
      consumers = [copiesConsumer({ sql, logger: deps.logger, ports: p })];
      for (const c of consumers) await c.start();
      worker = createWorker({ sql, workerId: deps.instance, handlers: billingJobs({ sql, logger: deps.logger, ports: p, gateways }), logger: deps.logger });
      scheduler = createScheduler({ sql, schedules: billingSchedules(), logger: deps.logger });
      // Copies converge after cutover: one backfill of every subject's published values (once per deployment of this code).
      await enqueue(sql, { kind: "entitlements-backfill", dedupeKey: "entitlements-backfill-v1" });
      worker.start();
      await scheduler.start();
    }
    return createApi({
      sql,
      logger: deps.logger,
      ports: p,
      gateways,
      production: Boolean(process.env["KEY_VAULT_URL"]),
      simulatedSecret: () => env("SIMULATED_GATEWAY_SECRET") ?? null,
      env,
    });
  },
  async ready() {
    if (!sql) return false;
    await sql`select 1`;
    return true;
  },
  async close() {
    scheduler?.stop();
    await worker?.stop();
    for (const c of consumers) await c.stop();
    consumers = [];
    worker = undefined;
    scheduler = undefined;
  },
});
