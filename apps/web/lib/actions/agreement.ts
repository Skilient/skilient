"use server";

import type { Route } from "next";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { homeFor, safeNext } from "@/lib/auth/gate";
import { identity } from "@/lib/services/identity";
import { reasonOf } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";
import { refreshGate } from "@/lib/services/session-actions";

/** Accept the current agreement version (PRD 5.27 re-accept gate, and first accept after Google). */
export async function acceptAgreement(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("agreement.accept");
  const parsed = z
    .object({ version: z.coerce.number().int().positive(), next: z.string().max(512).optional() })
    .safeParse({ version: formData.get("version"), next: formData.get("next") ?? undefined });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Refresh the page and try again.");
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to continue.");
  }
  try {
    await (await identity()).acceptAgreement({ version: parsed.data.version, ipHash: ctx.ipHash ?? "" });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: reason ?? "accept_failed", user_id: userId });
    if (reason) return fail("stale_version", "A newer version was just published. Refresh the page to read it.");
    return fail("unavailable", "Couldn't save your acceptance. Try again.", { requestId: ctx.requestId });
  }
  // The gate flags in the token change now, not at the next refresh.
  const claims = await refreshGate((g) => g.agreement_accepted === true);
  const home = claims?.gate ? homeFor({ ...claims.gate, agreement_accepted: true, username: null }) : "/feed";
  const next = safeNext(parsed.data.next);
  ctx.done("ok", { user_id: userId });
  redirect((home === "/feed" && next ? next : home) as Route);
}
