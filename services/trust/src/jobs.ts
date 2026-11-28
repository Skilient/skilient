import { startCall, type JobHandler, type Logger, type Schedule } from "@skilient/platform";
import type { PostHogConfig } from "./domain/posthog";
import type { Ports } from "./ports";
import { conditions, purgeMonitoring, watchdog } from "./store/alerts";
import { drainAnalytics, purgeAnalytics } from "./store/analytics";
import { configValue } from "./store/config";
import type { Tx } from "./store/db";
import { snapshotBacklog } from "./store/metrics";

/** Trust's schedules (pg_cron on the stack; the same minutes, UTC). */
export function trustSchedules(): Schedule[] {
  return [
    { name: "job-watchdog", cron: "*/10 * * * *" },
    { name: "analytics-drain", cron: "* * * * *" },
    { name: "ops-metrics", cron: "23 * * * *" },
    { name: "purge-analytics", cron: "47 3 * * *" },
    { name: "purge-monitoring", cron: "43 3 * * *" },
  ];
}

export interface JobDeps {
  logger: Logger;
  ports: Ports;
  posthog: PostHogConfig | null;
  fetch: typeof fetch;
}

/**
 * The watchdog: conditions, alert state, then notify's QueueOpsAlert for each email (alerts.recipients). The state
 * is committed with the job; a failed notify call fails the job, which retries (and the next run's state check
 * resends what was not acknowledged only after the cooldown).
 */
export async function runWatchdog(tx: Tx, deps: Pick<JobDeps, "ports" | "logger">): Promise<number> {
  const emails = await watchdog(tx, await conditions(tx));
  if (emails.length === 0) return 0;
  const recipients = await configValue<string[]>(tx, "alerts.recipients", []);
  if (recipients.length === 0) {
    deps.logger.warn("alerts.no_recipients", { action: "job.job-watchdog", outcome: "refused", count: emails.length });
    return 0;
  }
  const call = startCall();
  await Promise.all(emails.map((e) => deps.ports.queueOpsAlert({ ...e, recipients }, call)));
  return emails.length;
}

export function trustJobs(deps: JobDeps): Record<string, JobHandler> {
  const run =
    (name: string, job: (tx: Tx) => Promise<number>): JobHandler =>
    async (tx) => {
      const n = await job(tx);
      deps.logger.info("jobs.done", { action: `job.${name}`, outcome: "ok", count: n });
    };
  return {
    "job-watchdog": run("job-watchdog", (tx) => runWatchdog(tx, deps)),
    "analytics-drain": run("analytics-drain", async (tx) => (await drainAnalytics({ tx, cfg: deps.posthog, fetch: deps.fetch, logger: deps.logger })).sent),
    "ops-metrics": run("ops-metrics", (tx) => snapshotBacklog(tx)),
    "purge-analytics": run("purge-analytics", (tx) => purgeAnalytics(tx)),
    "purge-monitoring": run("purge-monitoring", (tx) => purgeMonitoring(tx)),
  };
}
