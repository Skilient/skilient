import { create, type DescMessage, type MessageInitShape, type MessageShape } from "@bufbuild/protobuf";
import type { HandlerContext } from "@connectrpc/connect";
import { callOf, from, withWrite, type Logger, type User } from "@skilient/platform";
import type postgres from "postgres";
import { z } from "zod";
import { requireOrg, requireStaff, requireUni, type OrgRole, type Role, type UniRole } from "../authorize";
import type { Subject } from "../domain/entitlements";
import type { BillingGateways } from "../domain/gateways/config";
import type { Ports } from "../ports";
import { refused } from "../refusals";
import { gather, type Parties, type Wanted } from "../store/parties";

export interface ApiDeps {
  sql: postgres.Sql;
  logger: Logger;
  ports: Ports;
  /** The gateway adapters, built from Key Vault secrets and the selection variables (cached). */
  gateways: () => Promise<BillingGateways>;
  /** Whether this host runs in production (the simulated-in-production rule). */
  production: boolean;
  /** The simulated gateway's signing secret (Key Vault `billing-simulated-secret`), or null when not configured. */
  simulatedSecret: () => string | null;
  /** The adapters' variables and secrets by their stack names, for the readiness view (never printed). */
  env: (name: string) => string | undefined;
}

export function parse<T>(schema: z.ZodType<T>, value: unknown): T {
  const r = schema.safeParse(value);
  if (!r.success) throw refused("invalid_input");
  return r.data;
}
export const Uuid = z.uuid();
export const id = (s: string) => parse(Uuid, s);
export const optId = (s: string) => (s === "" ? null : id(s));
export function obj(s: string): Record<string, unknown> {
  let v: unknown;
  try {
    v = JSON.parse(s || "{}");
  } catch {
    throw refused("invalid_input");
  }
  if (!v || typeof v !== "object" || Array.isArray(v)) throw refused("invalid_input");
  return v as Record<string, unknown>;
}

export const userOf = (ctx: HandlerContext): User | null => callOf(ctx).user;
export function me(ctx: HandlerContext): string {
  const u = userOf(ctx);
  if (!u) throw refused("not_signed_in");
  return u.id;
}
/** Carries this request on to another service (depth 2). */
export const onward = (ctx: HandlerContext) => from(ctx);

/** Gathers the parties a handler needs with one batch call per owner, the caller's seat included. */
export const partiesFor = (deps: ApiDeps, ctx: HandlerContext, w: Wanted): Promise<Parties> => gather(deps.ports, onward(ctx), { caller: userOf(ctx)?.id ?? null, ...w });

/** A staff member's id (identity's StaffRolesOf, one call), or the stack's refusal. */
export async function staff(deps: ApiDeps, ctx: HandlerContext, role: "accounts" | "super_admin" | null): Promise<string> {
  const user = userOf(ctx);
  // Trust's inbox (the only service caller of OpsInboxQueues) has already required staff with two-factor.
  if (callOf(ctx).caller === "trust" && user?.aal === "aal2") return user.id;
  const roles: Role[] = user && user.aal === "aal2" ? ((await deps.ports.staffRoles([user.id], onward(ctx))).get(user.id) ?? []) : [];
  return requireStaff(user, roles, role);
}
/** Whether the caller is staff (any role, or the named one), without refusing. */
export async function isStaffCaller(deps: ApiDeps, ctx: HandlerContext, role: "accounts" | null): Promise<boolean> {
  try {
    await staff(deps, ctx, role);
    return true;
  } catch {
    return false;
  }
}

const SUBJECTS = ["user", "org", "university"] as const;
export const subjectType = (s: string): Subject => {
  if (!(SUBJECTS as readonly string[]).includes(s)) throw refused("unknown_subject");
  return s as Subject;
};

/**
 * The caller's billing subject: themselves; their organisation (any role to read, admin or billing to pay); their
 * university (any seat to read, the owner to pay). `my_subject` (reads) and `billing_subject_of_caller` (writes).
 * A student needs onboarding done to pay (`require_user`).
 */
export async function subjectOf(deps: ApiDeps, ctx: HandlerContext, subject: string, mode: "read" | "pay", p?: Parties): Promise<{ type: Subject; id: string; parties: Parties }> {
  const type = subjectType(subject);
  const user = userOf(ctx);
  if (!user) throw refused("not_signed_in");
  const parties = p ?? (await partiesFor(deps, ctx, type === "user" ? { users: [user.id] } : {}));
  if (type === "user") {
    if (mode === "pay" && !parties.cards.get(user.id)?.onboardingComplete) throw refused("finish_onboarding_first");
    return { type, id: user.id, parties };
  }
  if (type === "org") {
    const roles: OrgRole[] = mode === "read" ? ["admin", "recruiter", "billing"] : ["admin", "billing"];
    return { type, id: requireOrg(user, parties.subjects.seat, roles, false), parties };
  }
  const roles: UniRole[] = mode === "read" ? ["owner", "admin", "career", "coordinator", "comms"] : ["owner"];
  return { type, id: requireUni(user, parties.subjects.seat, roles), parties };
}

/** `billing_readers(type, id)` for the caller, from the gathered facts. */
export function isReader(p: Parties, userId: string | null, type: Subject, id: string | null): boolean {
  if (!userId || !id) return false;
  if (type === "user") return id === userId;
  if (type === "org") return (p.subjects.orgs[id]?.readers ?? []).includes(userId) || (p.subjects.seat.org?.org_id === id && p.subjects.seat.org.status === "active" && ["admin", "billing"].includes(p.subjects.seat.org.role));
  return (p.subjects.universities[id]?.readers ?? []).includes(userId) || (p.subjects.seat.university?.university_id === id && p.subjects.seat.university.role === "owner");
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
  return withWrite(ctx, deps.sql, { input, output }, req, async (tx) => create(output, await body(tx)), options).catch((e: unknown) => {
    // A check constraint the stack also had (a reason's length, a value's range) refuses as invalid input.
    if ((e as { code?: string }).code === "23514") throw refused("invalid_input");
    throw e;
  });
}

export const json = (v: unknown) => JSON.stringify(v);
