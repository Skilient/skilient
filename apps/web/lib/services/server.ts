import "server-only";

import type { DescService } from "@bufbuild/protobuf";
import type { Client } from "@connectrpc/connect";
import { cookies, headers } from "next/headers";
import { cache } from "react";
import { requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { sessionCookieNames, verifyAccessToken, type AccessClaims } from "./session";
import { bind, type CallIdentity } from "./transport";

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

/** A client for one service, bound to this request. Usage: `const people = await svc(PeopleService)`. */
export async function svc<S extends DescService>(service: S): Promise<Client<S>> {
  return bind(service, await callIdentity());
}

/** The verified claims of the signed-in user, or null. No call: web checks the token itself. */
export async function viewerClaims(): Promise<AccessClaims | null> {
  return (await callIdentity()).claims;
}

/** The signed-in user's id from the verified token, or null. */
export async function viewerId(): Promise<string | null> {
  return (await viewerClaims())?.sub ?? null;
}
