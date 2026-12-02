import type { DescService } from "@bufbuild/protobuf";
import { Code, ConnectError, type CallOptions, type Client } from "@connectrpc/connect";
import { createClientFactory, startCall, type ClientFactory } from "@skilient/platform/client";
import { serviceKeysFrom } from "@skilient/platform/service-token";
import { resolveServiceUrl, serviceNameOf } from "./placement";

/**
 * Web's typed calls (docs/azure/prd.md, "Typed calls"): ConnectRPC over HTTP/2 to `CORE_A_URL`/`CORE_B_URL`
 * with platform's call rules (2 s deadline, one retry on reads, circuit breaker, a fresh idempotency key on
 * every write), signed as caller "web" with `SERVICE_TOKEN_KEY`, and the user's access token when signed in.
 * Safe for proxy.ts (no next/headers); pages and actions use lib/services/server.ts.
 */
let factory: ClientFactory | null = null;

function clients(): ClientFactory {
  if (factory) return factory;
  const key = process.env.SERVICE_TOKEN_KEY;
  if (!key) throw new ServiceError("web", "services_not_configured", Code.Unavailable, []);
  factory = createClientFactory({
    caller: "web",
    keys: serviceKeysFrom(key, process.env.SERVICE_TOKEN_KEY_PREVIOUS || undefined),
    serviceName: serviceNameOf,
    resolveUrl: (name) => resolveServiceUrl(name),
  });
  return factory;
}

/** A refusal or failure from one service, with the service's reason code (x-refusal) and its values. */
export class ServiceError extends Error {
  constructor(
    readonly service: string,
    /** The refusal reason, or "" for a failure that is not a refusal. */
    readonly reason: string,
    readonly code: Code,
    readonly values: readonly (string | number)[],
  ) {
    super(reason || Code[code]);
    this.name = "ServiceError";
  }
  /** True for a typed refusal (a reason the user can be shown), false for an outage or a bug. */
  get refused(): boolean {
    return this.reason !== "" && this.code !== Code.Unavailable && this.code !== Code.DeadlineExceeded && this.code !== Code.Internal;
  }
}

export function toServiceError(service: string, error: unknown): ServiceError {
  if (error instanceof ServiceError) return error;
  const e = ConnectError.from(error);
  const reason = e.metadata.get("x-refusal") ?? "";
  let values: (string | number)[] = [];
  const raw = e.metadata.get("x-refusal-values");
  if (raw) {
    try {
      const parsed = JSON.parse(raw) as unknown;
      if (Array.isArray(parsed)) values = parsed.filter((v): v is string | number => typeof v === "string" || typeof v === "number");
    } catch {
      // values are optional
    }
  }
  return new ServiceError(service, reason, e.code, values);
}

export interface CallIdentity {
  requestId?: string;
  /** The user's access token; absent for a signed-out visitor. */
  userToken?: string | null;
}

/**
 * A client whose methods carry this request's id and user token and throw `ServiceError`. Each call gets
 * fresh call options, so a write's idempotency key is never reused across calls.
 */
export function bind<S extends DescService>(service: S, who: CallIdentity): Client<S> {
  const name = serviceNameOf(service.typeName);
  const client = clients().client(service) as unknown as Record<string, (req: unknown, options?: CallOptions) => Promise<unknown>>;
  return new Proxy(client, {
    get(target, key: string) {
      const method = target[key];
      if (typeof method !== "function") return method;
      return async (req: unknown, options: CallOptions = {}) => {
        try {
          return await method.call(target, req, startCall({ requestId: who.requestId, userToken: who.userToken ?? null }, options));
        } catch (error) {
          throw toServiceError(name, error);
        }
      };
    },
  }) as unknown as Client<S>;
}
