import { create, type DescMessage, type MessageInitShape, type MessageShape } from "@bufbuild/protobuf";
import type { HandlerContext } from "@connectrpc/connect";
import { callOf, from, withWrite, type Logger, type User } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import { requireStaff, type Role } from "../authorize";
import type { Ports } from "../ports";
import { refused } from "../refusals";
import { fillDoc } from "../store/fill";

export interface ApiDeps {
  sql: postgres.Sql;
  logger: Logger;
  ports: Ports;
}

export function parse<T>(schema: z.ZodType<T>, value: unknown): T {
  const r = schema.safeParse(value);
  if (!r.success) throw refused("invalid_input");
  return r.data;
}
export const Uuid = z.uuid();
export const id = (s: string) => parse(Uuid, s);
export const optId = (s: string) => (s === "" ? null : id(s));
export const optTime = (s: string) => (s === "" ? null : parse(z.iso.datetime({ offset: true }), s));
export const opt = (s: string) => (s === "" ? null : s);

export const userOf = (ctx: HandlerContext): User | null => callOf(ctx).user;
export function me(ctx: HandlerContext): string {
  const u = userOf(ctx);
  if (!u) throw refused("not_signed_in");
  return u.id;
}
/** Carries this request on to another service (depth 2). */
export const onward = (ctx: HandlerContext) => from(ctx);

/** A staff member's id and roles (identity's StaffRolesOf, one call), or the stack's refusal for `role`. */
export async function staff(deps: ApiDeps, ctx: HandlerContext, role: Role | null): Promise<{ me: string; roles: Role[] }> {
  const user = userOf(ctx);
  const roles = user && user.aal === "aal2" ? ((await deps.ports.staffRoles([user.id], onward(ctx))).get(user.id) ?? []) : [];
  return { me: requireStaff(user, roles, role), roles };
}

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
export async function doc(deps: ApiDeps, ctx: HandlerContext, value: unknown): Promise<string> {
  return JSON.stringify(await fillDoc(value, deps.ports, onward(ctx)));
}
