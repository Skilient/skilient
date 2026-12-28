import http2 from "node:http2";
import type { AddressInfo } from "node:net";
import type { DescService } from "@bufbuild/protobuf";
import { Code, ConnectError, createClient, type Client, type HandlerContext, type Interceptor } from "@connectrpc/connect";
import { connectNodeAdapter } from "@connectrpc/connect-node";
import { readAllBytes, universalClientResponseFromFetch } from "@connectrpc/connect/protocol";
import { createTransport } from "@connectrpc/connect/protocol-connect";
import { exportJWK, generateKeyPair, SignJWT } from "jose";
import { serviceKeysFrom, verifyServiceToken } from "@skilient/platform/service-token";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { setLogSink } from "@/lib/log";
import type { TokenGate } from "@/lib/services/session";

/**
 * The app gateway's unit tests: its routes in this process, web's real client (lib/services/transport.ts), and fake
 * services answering over HTTP/2, so what crosses to a service is what is checked.
 */
export type Fake = (message: Record<string, unknown>, ctx: HandlerContext) => unknown;

export interface ServiceCall {
  /** "IdentityService/SignUp" */
  method: string;
  message: Record<string, unknown>;
  headers: Headers;
  caller: string | null;
}

export interface World {
  /** By "Service/Method"; one that isn't here refuses as unimplemented. */
  fakes: Record<string, Fake>;
  calls: ServiceCall[];
  callsTo(method: string): ServiceCall[];
  /** The JSON log lines since `reset`. */
  logs: Record<string, unknown>[];
  token(claims?: { gate?: Partial<TokenGate> | null; aal?: "aal1" | "aal2"; sub?: string; expired?: boolean }): Promise<string>;
  forgedToken(): Promise<string>;
  reset(): void;
  close(): Promise<void>;
}

export const USER = "0190a000-0000-7000-8000-000000000001";

export const READY: TokenGate = {
  has_profile: true,
  role: "student",
  university_id: "0190a000-0000-7000-8000-0000000000aa",
  onboarding_complete: true,
  onboarding_step: 6,
  agreement_version: 1,
  agreement_accepted: true,
  email_allowed: true,
  status: "active",
};

export function refusal(code: Code, reason: string, values?: string): ConnectError {
  return new ConnectError(reason, code, { "x-refusal": reason, ...(values ? { "x-refusal-values": values } : {}) });
}

const SERVICES: DescService[] = [IdentityService, PeopleService, ContentService, MediaService, MarketService];

export async function startWorld(): Promise<World> {
  const serviceKey = Buffer.alloc(32, 7).toString("base64url");
  const keys = serviceKeysFrom(serviceKey);
  const calls: ServiceCall[] = [];
  const fakes: Record<string, Fake> = {};
  const server = http2.createServer(
    {},
    connectNodeAdapter({
      routes: (router) => {
        for (const service of SERVICES)
          for (const method of service.methods)
            router.rpc(method, (async (message: Record<string, unknown>, ctx: HandlerContext) => {
              const name = `${service.typeName.split(".").at(-1)}/${method.name}`;
              const audience = service.typeName.split(".")[1]!;
              calls.push({ method: name, message, headers: new Headers(ctx.requestHeader), caller: await verifyServiceToken(keys, ctx.requestHeader.get("x-skilient-service") ?? "", audience) });
              const fake = fakes[name];
              if (!fake) throw new ConnectError(`no fake for ${name}`, Code.Unimplemented);
              return (await fake(message, ctx)) ?? {};
            }) as never);
      },
    }),
  );
  const sessions = new Set<http2.ServerHttp2Session>();
  server.on("session", (s) => sessions.add(s));
  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  const url = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;

  const mine = await generateKeyPair("EdDSA", { crv: "Ed25519", extractable: true });
  const other = await generateKeyPair("EdDSA", { crv: "Ed25519", extractable: true });
  const jwks = { keys: [{ ...(await exportJWK(mine.publicKey)), kid: "unit", alg: "EdDSA", use: "sig" }] };
  Object.assign(process.env, { APP_GATEWAY: "on", IP_HASH_SECRET: "unit", SERVICE_TOKEN_KEY: serviceKey, CORE_A_URL: url, CORE_B_URL: url, USER_TOKEN_JWKS: JSON.stringify(jwks) });

  const sign = (key: CryptoKey, claims: Record<string, unknown>, sub: string, exp: number) =>
    new SignJWT(claims).setProtectedHeader({ alg: "EdDSA", kid: "unit" }).setIssuer("skilient-identity").setAudience("skilient").setSubject(sub).setExpirationTime(exp).sign(key);
  const now = () => Math.floor(Date.now() / 1000);

  const logs: Record<string, unknown>[] = [];
  const restoreLog = setLogSink((line) => logs.push(JSON.parse(line) as Record<string, unknown>));

  return {
    fakes,
    calls,
    callsTo: (method) => calls.filter((c) => c.method === method),
    logs,
    token: ({ gate = {}, aal = "aal1", sub = USER, expired = false } = {}) =>
      sign(mine.privateKey, { aal, sid: "s1", gate: gate === null ? null : { ...READY, ...gate } }, sub, now() + (expired ? -60 : 600)),
    forgedToken: () => sign(other.privateKey, { aal: "aal1", gate: READY }, USER, now() + 600),
    reset() {
      calls.length = 0;
      logs.length = 0;
      for (const key of Object.keys(fakes)) delete fakes[key];
    },
    async close() {
      restoreLog();
      for (const s of sessions) s.destroy();
      await new Promise<void>((resolve) => server.close(() => resolve()));
    },
  };
}

export type RouteHandler = (request: Request) => Promise<Response>;

/** The app's Connect client over the gateway: binary protobuf, as the app sends it. */
export function appClient<S extends DescService>(
  service: S,
  handler: RouteHandler,
  headers: Record<string, string> = {},
  seen: (response: Response) => void = () => {},
  baseUrl = "https://pr-1.skilient.com/api/app/rpc",
): Client<S> {
  const addHeaders: Interceptor = (next) => (req) => {
    for (const [k, v] of Object.entries(headers)) req.header.set(k, v);
    return next(req);
  };
  return createClient(
    service,
    createTransport({
      baseUrl,
      // Connect's own fetch client streams the body, which Node's Request refuses without `duplex`.
      httpClient: async (req) => {
        const body = req.body ? await readAllBytes(req.body, 1 << 24) : null;
        const response = await handler(new Request(req.url, { method: req.method, headers: req.header, body: body && new Uint8Array(body) }));
        seen(response.clone());
        return universalClientResponseFromFetch(response);
      },
      useBinaryFormat: true,
      interceptors: [addHeaders],
      acceptCompression: [],
      sendCompression: null,
      compressMinBytes: 0,
      readMaxBytes: 1 << 24,
      writeMaxBytes: 1 << 24,
    }),
  );
}

/** A JSON POST to one of the gateway's own routes. */
export async function postJson(handler: RouteHandler, path: string, body: unknown, headers: Record<string, string> = {}): Promise<{ status: number; headers: Headers; body: Record<string, unknown> }> {
  const response = await handler(
    new Request(`https://pr-1.skilient.com/api/app${path}`, { method: "POST", headers: { "content-type": "application/json", ...headers }, body: typeof body === "string" ? body : JSON.stringify(body) }),
  );
  return { status: response.status, headers: response.headers, body: (await response.json()) as Record<string, unknown> };
}
