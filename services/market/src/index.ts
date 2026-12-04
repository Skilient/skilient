import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { createScheduler, createWorker, defineService, type Consumer, type Scheduler, type Secrets, type Worker } from "@skilient/platform";
import type postgres from "postgres";
import { createApi } from "./api";
import type { Outside } from "./api/util";
import { callers } from "./authorize";
import { dohResolver } from "./domain/ssrf";
import { keyFrom } from "./domain/webhooks";
import { marketJobs, marketSchedules } from "./jobs";
import { ports } from "./ports";
import { copiesConsumer } from "./store/consumers";

let sql: postgres.Sql | undefined;
let consumers: Consumer[] = [];
let worker: Worker | undefined;
let scheduler: Scheduler | undefined;

/** Tests set the outside world (fake receivers, a fake GitHub) before the host starts; production leaves it unset. */
export const testing: { outside: Outside | undefined } = { outside: undefined };

async function optionalKey(secrets: Secrets, name: string): Promise<Buffer | null> {
  try {
    return keyFrom(await secrets.get(name));
  } catch {
    return null;
  }
}

/**
 * market (W11): recruiter organisations, talent, jobs, competitions, the recruiter API, the university portal, fairs,
 * Openings, sales leads and the portals flag's effect.
 *
 * Variables: MARKET_JOBS (off: no consumers, schedules or job worker; for tests). Secrets (Key Vault):
 * market-webhook-key (32 bytes, base64url: seals webhook signing secrets) and market-checkin-key (32 bytes,
 * base64url: university event check-in codes). Missing: those methods refuse as not configured and startup logs it.
 */
export default defineService({
  name: "market",
  contract: MarketService,
  callers,
  async create(deps) {
    sql = deps.database();
    const p = ports(deps.clients);
    const keys = { webhook: await optionalKey(deps.secrets, "market-webhook-key"), checkin: await optionalKey(deps.secrets, "market-checkin-key") };
    if (!keys.webhook || !keys.checkin) deps.logger.warn("market.keys_not_configured", { action: "startup", outcome: "refused" });
    if (process.env["MARKET_JOBS"] !== "off") {
      const outside = testing.outside ?? { fetch, resolve: dohResolver(fetch) };
      consumers = [copiesConsumer({ sql, logger: deps.logger })];
      for (const c of consumers) await c.start();
      worker = createWorker({ sql, workerId: deps.instance, handlers: marketJobs({ sql, logger: deps.logger, ports: p, outside, webhookKey: keys.webhook }), logger: deps.logger });
      scheduler = createScheduler({ sql, schedules: marketSchedules(), logger: deps.logger });
      worker.start();
      await scheduler.start();
    }
    const turnstileSecret = await deps.secrets.get("turnstile-secret-key").catch(() => undefined);
    return createApi({ sql, logger: deps.logger, ports: p, keys, turnstileSecret });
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
