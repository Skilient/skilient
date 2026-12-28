import "server-only";

import { logger, type LogFields, type Outcome } from "@/lib/log";
import { newRequestId, REQUEST_ID_HEADER } from "@/lib/request-id";
import { UNAVAILABLE } from "./wording";

/**
 * What every app gateway route shares (docs/mobile/gateway.md): the flag, the request id, the token from the
 * `Authorization` header and one log line. Routes export what `appRoute` returns, so none can answer while the flag
 * is off (tests/unit/app-gateway-routes.test.ts finds each route on disk and checks it).
 */
const METHODS = ["GET", "HEAD", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"] as const;
type Method = (typeof METHODS)[number];

/** Read at request time: production's web container has no APP_GATEWAY, so there the gateway doesn't exist. */
export function appGatewayOn(): boolean {
  return process.env.APP_GATEWAY === "on";
}

/** One request from the app, and what its log line will say. */
export interface AppCall {
  request: Request;
  requestId: string;
  /** From the `Authorization` header, unverified. The gateway never reads a cookie. */
  token: string | null;
  outcome: Outcome;
  fields: LogFields;
}

export type AppHandler = (call: AppCall) => Promise<Response>;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function appCall(request: Request): AppCall {
  const id = request.headers.get(REQUEST_ID_HEADER) ?? "";
  const build = request.headers.get("x-app-build") ?? "";
  return {
    request,
    requestId: UUID.test(id) ? id : newRequestId(),
    token: /^Bearer (\S+)$/i.exec(request.headers.get("authorization") ?? "")?.[1] ?? null,
    outcome: "ok",
    fields: { app_build: /^\d{1,10}$/.test(build) ? Number(build) : undefined },
  };
}

/** The handlers of one route. `name` is the log line's action. */
export function appRoute(name: string, handlers: Partial<Record<Method, AppHandler>>): Record<Method, (request: Request) => Promise<Response>> {
  const allow = METHODS.filter((m) => handlers[m]).join(", ");
  const guard = (method: Method) => async (request: Request) => {
    if (!appGatewayOn()) return new Response(null, { status: 404 });
    const handler = handlers[method];
    if (!handler) return new Response(null, { status: 405, headers: { allow } });
    const started = performance.now();
    const call = appCall(request);
    let response: Response;
    try {
      response = await handler(call);
    } catch (error) {
      response = refusal(call, new AppRefusal(503, "app", "unavailable", UNAVAILABLE), error instanceof Error ? error.name : "unknown");
    }
    response.headers.set(REQUEST_ID_HEADER, call.requestId);
    if (!response.headers.has("cache-control")) response.headers.set("cache-control", "no-store");
    const level = call.outcome === "error" ? "error" : call.outcome === "refused" ? "warn" : "info";
    logger[level]("app.gateway", { request_id: call.requestId, action: name, duration_ms: Math.round(performance.now() - started), outcome: call.outcome, ...call.fields });
    return response;
  };
  return Object.fromEntries(METHODS.map((m) => [m, guard(m)])) as ReturnType<typeof appRoute>;
}

/** An error a JSON route answers with. `message` is web's wording; the app decides on `reason`. */
export class AppRefusal extends Error {
  constructor(
    readonly status: number,
    readonly service: string,
    readonly reason: string,
    message: string,
    readonly extra: { values?: readonly (string | number)[]; retryAfterSeconds?: number } = {},
  ) {
    super(message);
    this.name = "AppRefusal";
  }
}

/** The answer for a refusal, noted for the log line: `code` when the reason alone wouldn't say enough. */
export function refusal(call: AppCall, r: AppRefusal, code = r.reason): Response {
  call.outcome = r.status === 503 ? "error" : "refused";
  call.fields.error_code = code;
  return Response.json(
    {
      error: { service: r.service, reason: r.reason, message: r.message, values: r.extra.values ?? [], retry_after_seconds: r.extra.retryAfterSeconds ?? 0 },
      request_id: call.requestId,
    },
    { status: r.status },
  );
}

/** The request's body, or null when it is larger than `max` bytes (a missing or wrong content-length changes nothing). */
export async function readBody(request: Request, max: number): Promise<Buffer | null> {
  if (Number(request.headers.get("content-length") ?? 0) > max) return null;
  const chunks: Uint8Array[] = [];
  let size = 0;
  const reader = request.body?.getReader();
  if (!reader) return Buffer.alloc(0);
  for (;;) {
    const { done, value } = await reader.read();
    if (done) return Buffer.concat(chunks);
    size += value.byteLength;
    if (size > max) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }
}
