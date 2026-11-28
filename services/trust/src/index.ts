import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { createScheduler, createWorker, defineService, type Consumer, type Scheduler, type Secrets, type Worker } from "@skilient/platform";
import type postgres from "postgres";
import { createApi } from "./api";
import { callers } from "./authorize";
import { posthogConfig } from "./domain/posthog";
import { trustJobs, trustSchedules } from "./jobs";
import { ports } from "./ports";
import { analyticsConsumer, copiesConsumer, disputesConsumer } from "./store/consumers";

let sql: postgres.Sql | undefined;
let consumers: Consumer[] = [];
let worker: Worker | undefined;
let scheduler: Scheduler | undefined;

/** Tests set the outside world (a fake PostHog) before the host starts; production leaves it unset. */
export const testing: { fetch: typeof fetch | undefined } = { fetch: undefined };

async function optional(secrets: Secrets, name: string): Promise<string | null> {
  try {
    return await secrets.get(name);
  } catch {
    return null;
  }
}

/**
 * trust (W10): reports and cases, sanctions (identity applies its half), appeals, the /ops audit log and inbox,
 * view-as, platform config (config.changed), feedback, ops metrics, the alert watchdog (notify's QueueOpsAlert) and
 * analytics forwarding to PostHog EU.
 *
 * Variables: TRUST_JOBS (off: no consumers, schedules or job worker; for tests), POSTHOG_HOST and POSTHOG_API_HOST
 * (EU only; defaults). Secret (Key Vault): trust-posthog (JSON {project_key, project_id, personal_key}). Missing:
 * captures wait in the outbox and startup logs it.
 */
export default defineService({
  name: "trust",
  contract: TrustService,
  callers,
  async create(deps) {
    sql = deps.database();
    const p = ports(deps.clients);
    const posthog = posthogConfig(await optional(deps.secrets, "trust-posthog"), (n) => process.env[n]);
    if (!posthog) deps.logger.warn("trust.analytics_not_configured", { action: "startup", outcome: "refused" });
    if (process.env["TRUST_JOBS"] !== "off") {
      consumers = [copiesConsumer({ sql, logger: deps.logger }), disputesConsumer({ sql, ports: p, logger: deps.logger }), analyticsConsumer({ sql, logger: deps.logger })];
      for (const c of consumers) await c.start();
      worker = createWorker({ sql, workerId: deps.instance, handlers: trustJobs({ logger: deps.logger, ports: p, posthog, fetch: (...a) => (testing.fetch ?? fetch)(...a) }), logger: deps.logger });
      scheduler = createScheduler({ sql, schedules: trustSchedules(), logger: deps.logger });
      worker.start();
      await scheduler.start();
    }
    return createApi({ sql, logger: deps.logger, ports: p });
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
