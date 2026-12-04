import { create, type DescMessage, type MessageInitShape, type MessageShape } from "@bufbuild/protobuf";
import type { HandlerContext } from "@connectrpc/connect";
import { callOf, from, refuseIfRestricted, withWrite, type Logger, type User } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import { requireStaff, type Role } from "../authorize";
import type { Resolve } from "../domain/ssrf";
import type { Ports } from "../ports";
import { refused } from "../refusals";
import { fillDoc } from "../store/fill";
import { requireOrg, type OrgRole } from "../store/orgs";
import { requireUni, type Seat, type UniRole } from "../store/uni";

/** The outside world market reaches by itself (webhook deliveries, GitHub's public API for the freeze). */
export interface Outside {
  fetch: typeof fetch;
  resolve: Resolve;
}

export interface Keys {
  /** Key Vault `market-webhook-key`: seals webhook signing secrets. */
  webhook: Buffer | null;
  /** Key Vault `market-checkin-key`: university event check-in codes. */
  checkin: Buffer | null;
}

export interface ApiDeps {
  sql: postgres.Sql;
  logger: Logger;
  ports: Ports;
  keys: Keys;
  /** Cloudflare Turnstile secret for public sales-lead submissions (W13 Q3); skipped outside production when absent. */
  turnstileSecret?: string;
}

export function parse<T>(schema: z.ZodType<T>, value: unknown): T {
  const r = schema.safeParse(value);
  if (!r.success) throw refused("invalid_input");
  return r.data;
}
export const Uuid = z.uuid();
export const id = (s: string) => parse(Uuid, s);
export const optId = (s: string) => (s === "" ? null : id(s));
export const opt = (s: string) => (s === "" ? null : s);
export const ids = (xs: string[]) => xs.map(id);
/** A form object sent as JSON (the stack's `p jsonb`). */
export function obj<T = Record<string, unknown>>(s: string): T {
  let v: unknown;
  try {
    v = JSON.parse(s || "{}");
  } catch {
    throw refused("invalid_input");
  }
  if (!v || typeof v !== "object" || Array.isArray(v)) throw refused("invalid_input");
  return v as T;
}
export function json(s: string): unknown {
  try {
    return JSON.parse(s || "null");
  } catch {
    throw refused("invalid_input");
  }
}

export const userOf = (ctx: HandlerContext): User | null => callOf(ctx).user;
export const aalOf = (ctx: HandlerContext): string | null => callOf(ctx).user?.aal ?? null;
export function me(ctx: HandlerContext): string {
  const u = userOf(ctx);
  if (!u) throw refused("not_signed_in");
  return u.id;
}
/** The token's restriction, as refuse_if_restricted did on market's tables (suspended or banned accounts only read). */
export const unrestricted = (ctx: HandlerContext) => refuseIfRestricted(userOf(ctx));
/** Carries this request on to another service (depth 2). */
export const onward = (ctx: HandlerContext) => from(ctx);

/** A staff member's id (identity's StaffRolesOf, one call), or the stack's refusal. */
export async function staff(deps: ApiDeps, ctx: HandlerContext, role: "accounts" | "moderator" | null): Promise<string> {
  const user = userOf(ctx);
  // Trust's inbox (the only service caller of OpsInboxQueues) has already required staff with two-factor.
  if (callOf(ctx).caller === "trust" && user?.aal === "aal2") return user.id;
  const roles: Role[] = user && user.aal === "aal2" ? ((await deps.ports.staffRoles([user.id], onward(ctx))).get(user.id) ?? []) : [];
  return requireStaff(user, roles, role);
}

/** `require_org(roles, need_verified)` for the caller. */
export const org = (deps: ApiDeps, ctx: HandlerContext, roles: readonly OrgRole[] = ["admin", "recruiter"], needVerified = true) =>
  requireOrg(deps.sql, userOf(ctx)?.id ?? null, aalOf(ctx), roles, needVerified);
/** `require_uni(roles)` for the caller. */
export const uni = (deps: ApiDeps, ctx: HandlerContext, roles: readonly UniRole[] = ["owner", "admin"]): Promise<Seat> => requireUni(deps.sql, userOf(ctx)?.id ?? null, aalOf(ctx), roles);

/** One write: idempotency key, one transaction with its events, the body's reply built with create(). */
export function write<I extends DescMessage, O extends DescMessage>(
  deps: ApiDeps,
  ctx: HandlerContext,
  input: I,
  output: O,
  req: MessageShape<I>,
  body: (tx: postgres.TransactionSql) => Promise<MessageInitShape<O>>,
  options: { storeReply?: boolean } = {},
): Promise<MessageShape<O>> {
  return withWrite(ctx, deps.sql, { input, output }, req, async (tx) => create(output, await body(tx)), options);
}

/** A document with its names filled, as JSON. */
export async function doc(deps: ApiDeps, ctx: HandlerContext, value: unknown, universityIds: readonly string[] = []): Promise<string> {
  return JSON.stringify(await fillDoc(value, deps.ports, onward(ctx), deps.sql, universityIds));
}

export const keyOf = (k: Buffer | null) => {
  if (!k) throw refused("not_configured");
  return k;
};
