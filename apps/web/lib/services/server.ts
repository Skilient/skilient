import "server-only";

import type { DescService } from "@bufbuild/protobuf";
import type { Client } from "@connectrpc/connect";
import type { Route } from "next";
import { cookies, headers } from "next/headers";
import { redirect } from "next/navigation";
import { cache } from "react";
import { requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { sessionCookieNames, verifyAccessToken, type AccessClaims } from "./session";
import { PATH_HEADER, safeNext, STALE_COOKIE, tokenTag } from "./stale";
import { bind, ServiceError, type CallIdentity } from "./transport";

/**
 * Who this request is, for server components, route handlers and server actions: the request id proxy.ts
 * minted and the access token proxy.ts checked (and refreshed when it was close to expiry). Cached per request.
 */
export const callIdentity = cache(async (): Promise<CallIdentity & { claims: AccessClaims | null }> => {
  const [h, jar] = await Promise.all([headers(), cookies()]);
  const token = jar.get(sessionCookieNames().access)?.value ?? null;
  const claims = await verifyAccessToken(token);
  return { requestId: requestIdFrom(h) ?? newRequestId(), userToken: claims ? token : null, claims };
});

/**
 * A client for one service, bound to this request. Usage: `const people = await svc(PeopleService)`. A call
 * refused with `user_token_invalid` (the token version was bumped since it was issued) sends the browser through
 * /api/session/refresh and back to this page, once.
 */
export async function svc<S extends DescService>(service: S): Promise<Client<S>> {
  const who = await callIdentity();
  const client = bind(service, who) as unknown as Record<string, unknown>;
  if (!who.userToken) return client as unknown as Client<S>;
  return new Proxy(client, {
    get(target, key: string) {
      const method = target[key];
      if (typeof method !== "function") return method;
      return async (...args: unknown[]) => {
        try {
          return await (method as (...a: unknown[]) => Promise<unknown>).apply(target, args);
        } catch (error) {
          if (error instanceof ServiceError && error.reason === "user_token_invalid") await staleToken(who.userToken!);
          throw error;
        }
      };
    },
  }) as unknown as Client<S>;
}

async function staleToken(token: string): Promise<void> {
  const [h, jar] = await Promise.all([headers(), cookies()]);
  if (jar.get(STALE_COOKIE)?.value === tokenTag(token)) return;
  redirect(`/api/session/refresh?next=${encodeURIComponent(safeNext(h.get(PATH_HEADER)))}` as Route);
}

/** The verified claims of the signed-in user, or null. No call: web checks the token itself. */
export async function viewerClaims(): Promise<AccessClaims | null> {
  return (await callIdentity()).claims;
}

/** The signed-in user's id from the verified token, or null. */
export async function viewerId(): Promise<string | null> {
  return (await viewerClaims())?.sub ?? null;
}
