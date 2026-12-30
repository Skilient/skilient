import "server-only";

import type { DescMethod, DescService } from "@bufbuild/protobuf";
import { Code, ConnectError, createConnectRouter, createContextKey, createContextValues, type CallOptions, type HandlerContext } from "@connectrpc/connect";
import { universalServerRequestFromFetch, universalServerResponseToFetch, type UniversalHandler } from "@connectrpc/connect/protocol";
import { codeToHttpStatus, errorToJson } from "@connectrpc/connect/protocol-connect";
import { hashIp } from "@/lib/security/hash";
import { clientIp, userAgent } from "@/lib/security/request-meta";
import { serviceNameOf } from "@/lib/services/placement";
import { verifyAccessToken } from "@/lib/services/session";
import { bind, toServiceError } from "@/lib/services/transport";
import { admit } from "./admit";
import { ALLOWLIST, type Tag } from "./allowlist";
import type { AppCall } from "./http";
import { callPatience } from "./patience";

/**
 * `POST /api/app/rpc/<package.Service>/<Method>` (docs/mobile/gateway.md): the Connect protocol towards the app, and
 * web's own typed calls (`bind`) towards the services. The gateway decides who may call (admit.ts) and passes the
 * request, the reply and any refusal on; the services keep every rule.
 */
const PREFIX = "/api/app/rpc/";

/** Far above any request the app sends (a post is 2,000 characters; images go through /api/app/upload). */
const MAX_REQUEST_BYTES = 256 * 1024;

interface RpcCall {
  app: AppCall;
  /** Passed on to the service; null for a visitor. */
  userToken: string | null;
}
const rpcKey = createContextKey<RpcCall | undefined>(undefined, { description: "app gateway call" });

interface Refused {
  service: string;
  /** Empty for a failure that isn't a refusal. */
  reason: string;
  code: Code;
  values?: readonly (string | number)[];
}

/** The error the app gets: the reason, whose it is and its values, as docs/mobile/gateway.md lists them. */
function refusalError({ service, reason, code, values = [] }: Refused): ConnectError {
  const metadata = new Headers({ "x-refusal-service": service });
  if (reason) metadata.set("x-refusal", reason);
  // A header holds Latin-1 only, and values can be names: the same JSON, with anything else escaped.
  if (values.length) metadata.set("x-refusal-values", JSON.stringify(values).replace(/[\u007f-\uffff]/g, (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`));
  return new ConnectError(reason || "unavailable", code, metadata);
}

const OUTAGES = new Set([Code.Unavailable, Code.DeadlineExceeded, Code.Internal, Code.Unknown]);

function note(app: AppCall, r: Refused): void {
  app.outcome = OUTAGES.has(r.code) ? "error" : "refused";
  app.fields.error_code = r.reason || `code_${r.code}`;
}

/** What the gateway knows better than the app: these request fields are always filled here. */
const SERVER_FIELDS: Record<string, (headers: Headers) => string> = {
  ipHash: (h) => hashIp(clientIp(h)) ?? "",
  userAgent: (h) => userAgent(h),
};

function delegate(service: DescService, method: DescMethod) {
  const name = serviceNameOf(service.typeName);
  const filled = method.input.fields.map((f) => f.localName).filter((field) => field in SERVER_FIELDS);
  return async (message: Record<string, unknown>, ctx: HandlerContext) => {
    const { app, userToken } = ctx.values.get(rpcKey)!;
    for (const field of filled) message[field] = SERVER_FIELDS[field]!(app.request.headers);
    // The same key on a repeat makes the service answer with the first result; without one, `bind` makes a fresh key.
    // The app's deadline and its hanging up are not passed on: they would count as the service's failures in the
    // circuit breaker this process shares with every page.
    const key = ctx.requestHeader.get("idempotency-key");
    const options: CallOptions = { ...callPatience(), ...(key ? { headers: { "idempotency-key": key } } : {}) };
    try {
      const client = bind(service, { requestId: app.requestId, userToken }) as unknown as Record<string, (m: unknown, o: CallOptions) => Promise<object>>;
      return await client[method.localName]!(message, options);
    } catch (error) {
      const e = toServiceError(name, error);
      note(app, e);
      throw refusalError(e);
    }
  };
}

const procedures: ReadonlyMap<string, { tag: Tag; handler: UniversalHandler }> = (() => {
  const router = createConnectRouter({ grpc: false, grpcWeb: false, readMaxBytes: MAX_REQUEST_BYTES });
  const tags = new Map<string, Tag>();
  for (const { service, methods } of ALLOWLIST)
    for (const [localName, tag] of Object.entries(methods) as [string, Tag][]) {
      const method = service.method[localName]!;
      router.rpc(method, delegate(service, method) as never);
      tags.set(`/${service.typeName}/${method.name}`, tag);
    }
  return new Map(router.handlers.map((handler) => [handler.requestPath.slice(1), { tag: tags.get(handler.requestPath)!, handler }]));
})();

/** A refusal before the call reaches Connect, in the shape Connect gives one. */
function refuse(app: AppCall, r: Refused): Response {
  note(app, r);
  const error = refusalError(r);
  const headers = new Headers(error.metadata);
  headers.set("content-type", "application/json");
  return new Response(JSON.stringify(errorToJson(error, undefined)), { status: codeToHttpStatus(error.code), headers });
}

export async function rpc(app: AppCall): Promise<Response> {
  const procedure = new URL(app.request.url).pathname.slice(PREFIX.length);
  const found = procedures.get(procedure);
  // An unknown path isn't logged: it is whatever the caller typed.
  if (!found) return refuse(app, { service: "app", reason: "not_available", code: Code.Unimplemented });
  app.fields.rpc = procedure;

  const claims = await verifyAccessToken(app.token);
  if (claims) app.fields.user_id = claims.sub;
  const refused = admit(found.tag, procedure, claims);
  if (refused?.reason === "token_invalid") return refuse(app, { service: "app", reason: refused.reason, code: Code.Unauthenticated });
  if (refused?.reason === "use_website") return refuse(app, { service: "app", reason: refused.reason, code: Code.PermissionDenied });
  if (refused) return refuse(app, { service: "app", reason: refused.reason, code: Code.FailedPrecondition, values: [refused.stage] });

  const contextValues = createContextValues().set(rpcKey, { app, userToken: claims ? app.token : null });
  const reply = await found.handler({ ...universalServerRequestFromFetch(app.request, {}), contextValues });
  // Connect's own answers: a wrong content type, or a body it can't read.
  if (reply.status !== 200 && app.outcome === "ok") {
    app.outcome = "refused";
    app.fields.error_code = `http_${reply.status}`;
  }
  return universalServerResponseToFetch(reply);
}
