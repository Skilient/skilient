import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { logger } from "@/lib/log";
import { bind } from "@/lib/services/transport";

export type CheckName = "database" | "storage" | "realtime";
export interface CheckResult {
  ok: boolean;
  ms: number;
  error?: string;
}
export type HealthReport = { ok: boolean; checks: Record<CheckName, CheckResult> };

type Check = () => Promise<void>;

/**
 * A failure with a short, safe code for the response (e.g. `http_503`,
 * `env_missing`). The detail, which may be an upstream error message,
 * goes to the server log only.
 */
export class HealthError extends Error {
  constructor(
    readonly code: string,
    readonly detail?: string,
  ) {
    super(code);
  }
}

const TIMEOUT_MS = 3000;
const REALTIME_TIMEOUT_MS = 5000;
const timeouts: Partial<Record<CheckName, number>> = { realtime: REALTIME_TIMEOUT_MS + 500 };

async function timed(name: CheckName, check: Check, timeoutMs = TIMEOUT_MS): Promise<CheckResult> {
  const started = performance.now();
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    await Promise.race([
      check(),
      new Promise<never>((_, reject) => {
        timer = setTimeout(() => reject(new Error("timeout")), timeoutMs);
      }),
    ]);
    return { ok: true, ms: Math.round(performance.now() - started) };
  } catch (err) {
    // Codes only in the response: never echo connection strings or payloads.
    const error =
      err instanceof HealthError ? err.code : err instanceof Error && err.message === "timeout" ? "timeout" : "unavailable";
    logger.warn("health check failed", {
      action: `health.${name}`,
      error_code: error,
      detail: err instanceof HealthError ? err.detail : err instanceof Error ? err.message.slice(0, 200) : undefined,
    });
    return { ok: false, ms: Math.round(performance.now() - started), error };
  } finally {
    clearTimeout(timer);
  }
}

export async function runHealthChecks(checks: Record<CheckName, Check>): Promise<HealthReport> {
  const names = Object.keys(checks) as CheckName[];
  const results = await Promise.all(names.map((n) => timed(n, checks[n], timeouts[n])));
  const report = Object.fromEntries(names.map((n, i) => [n, results[i]])) as Record<CheckName, CheckResult>;
  return { ok: results.every((r) => r.ok), checks: report };
}

const PROBE_PATH = "00000000-0000-0000-0000-000000000000/00000000-0000-0000-0000-000000000000.webp";

/** Live checks against core-a, core-b, media and realtime on the Azure backend (W13). */
export function serviceChecks(env: Record<string, string | undefined> | null = process.env): Record<CheckName, Check> {
  const realtimeUrl = env?.NEXT_PUBLIC_REALTIME_URL ?? env?.REALTIME_URL;
  if (!env?.CORE_A_URL || !env?.CORE_B_URL || !env?.SERVICE_TOKEN_KEY || !realtimeUrl) {
    const missing: Check = async () => {
      throw new HealthError("env_missing");
    };
    return { database: missing, storage: missing, realtime: missing };
  }
  const realtimeBase = realtimeUrl.replace(/\/$/, "");
  return {
    database: async () => {
      await Promise.all([
        bind(IdentityService, {}).currentAgreementVersion({}),
        bind(MarketService, {}).portalsState({}),
      ]);
    },
    storage: async () => {
      await bind(MediaService, {}).downloadLinks({ bucket: "avatars", paths: [PROBE_PATH] });
    },
    realtime: async () => {
      const res = await fetch(`${realtimeBase}/readyz`, { cache: "no-store" });
      if (!res.ok) throw new HealthError(`http_${res.status}`);
    },
  };
}
