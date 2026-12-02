"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { identity } from "@/lib/services/identity";
import { StaffRole } from "@skilient/contracts/identity/v1/identity_pb";
import { STAFF_ROLES } from "@/lib/ops/nav";

/**
 * Staff roles (PRD 5.26): super admins grant and revoke roles with a reason. SQL re-checks the
 * caller (super admin on two-factor), refuses an account without two-factor, keeps at least one
 * super admin and writes ops_audit_log with the roles before and after.
 */

const ROLE_WIRE: Record<(typeof STAFF_ROLES)[number], StaffRole> = {
  moderator: StaffRole.MODERATOR,
  trust_reviewer: StaffRole.TRUST_REVIEWER,
  accounts: StaffRole.ACCOUNTS,
  super_admin: StaffRole.SUPER_ADMIN,
};

const reason = z.string().trim().min(3, "Give a reason.").max(2000, "Keep the reason under 2,000 characters.");

export async function grantStaffRole(email: string, role: string, why: string): Promise<ActionResult<string>> {
  const ctx = await actionContext("ops.staff_grant");
  const parsed = z
    .object({ email: z.email("Enter the account's email.").max(320), role: z.enum(STAFF_ROLES, "Choose a role."), why: reason })
    .safeParse({ email: email.trim().toLowerCase(), role, why });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  return serviceAction(
    ctx,
    async () => (await (await identity()).grantStaffRole({ email: parsed.data.email, role: ROLE_WIRE[parsed.data.role], reason: parsed.data.why })).userId,
    { revalidate: ["/ops/staff", "/ops/audit"] },
  );
}

export async function revokeStaffRole(userId: string, role: string, why: string): Promise<ActionResult> {
  const ctx = await actionContext("ops.staff_revoke");
  const parsed = z.object({ userId: z.uuid(), role: z.enum(STAFF_ROLES), why: reason }).safeParse({ userId, role, why });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the form.");
  }
  return serviceAction(ctx, async () => {
    await (await identity()).revokeStaffRole({ userId: parsed.data.userId, role: ROLE_WIRE[parsed.data.role], reason: parsed.data.why });
    return null;
  }, { revalidate: ["/ops/staff", "/ops/audit"] });
}
