"use server";

import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import type { Route } from "next";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, ok, type ActionResult } from "@/lib/actions/result";
import { homeFor, safeNext } from "@/lib/auth/gate";
import { qrDataUri } from "@/lib/cv/qr";
import { reasonOf } from "@/lib/services/refusals";
import { callIdentity } from "@/lib/services/server";
import { startSession } from "@/lib/services/session-actions";
import { bind, ServiceError } from "@/lib/services/transport";

/**
 * Two-factor with an authenticator app (TOTP), PRD 10, through identity (W13): several authenticators, 10
 * single-use backup codes shown once when two-factor is first turned on and regenerable, and the sign-in step.
 * Identity owns the rules (limits, replay protection, aal2 for a second authenticator, the backup-code email).
 */

const codeSchema = z.string().trim().regex(/^\d{6}$/, "Enter the 6-digit code from your authenticator app.");

export interface TotpEnrollment {
  factorId: string;
  /** QR code of the otpauth URI, as a data URI; safe for <img src>. */
  qrCode: string;
  secret: string;
}

async function identity() {
  const who = await callIdentity();
  return { who, id: bind(IdentityService, { requestId: who.requestId, userToken: who.userToken }) };
}

const code = (error: unknown) => (error instanceof ServiceError ? error.reason || `code_${error.code}` : "unknown");

export async function startTotpEnrollment(): Promise<ActionResult<TotpEnrollment>> {
  const ctx = await actionContext("mfa.enroll_start");
  const { who, id } = await identity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to set up two-factor.");
  }
  try {
    const e = await id.enrollTotp({});
    ctx.done("ok", { user_id: who.claims.sub });
    return ok({ factorId: e.factorId, qrCode: await qrDataUri(e.otpauthUri), secret: e.secret });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: code(error), user_id: who.claims.sub });
    if (reason === "too_many_factors") return fail("too_many_factors", "You can add up to 5 authenticators. Remove one first.");
    // Adding another authenticator needs this session to have passed two-factor.
    if (reason === "two-factor session required") return fail("aal2_required", "Sign out and back in with your authenticator code, then add another.");
    return fail("unavailable", "Couldn't start two-factor set-up. Try again.", { requestId: ctx.requestId });
  }
}

/** Backup codes are returned only when this turned two-factor on (the first authenticator). */
export async function confirmTotpEnrollment(formData: FormData): Promise<ActionResult<{ backupCodes: string[] | null }>> {
  const ctx = await actionContext("mfa.enroll_confirm");
  const parsed = z.object({ factorId: z.uuid(), code: codeSchema }).safeParse({ factorId: formData.get("factorId"), code: formData.get("code") });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter the 6-digit code from your authenticator app.", { fields: fieldErrors(parsed.error.issues) });
  }
  const { who, id } = await identity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("expired", "This set-up has expired. Start again.");
  }
  const first = !who.claims.gate?.has_factor;
  try {
    const v = await id.verifyTotp({ factorId: parsed.data.factorId, code: parsed.data.code });
    await startSession(v.session);
    await bind(IdentityService, { requestId: who.requestId, userToken: v.session?.accessToken })
      .logSecurityEvent({ kind: "mfa_enrolled", ipHash: ctx.ipHash ?? "", userAgent: ctx.userAgent })
      .catch(() => undefined);
    let backupCodes: string[] | null = null;
    if (first) {
      // The session is aal2 now, which identity requires to create codes.
      backupCodes = (await bind(IdentityService, { requestId: who.requestId, userToken: v.session?.accessToken }).createBackupCodes({}).catch(() => null))?.codes ?? null;
    }
    ctx.done("ok", { user_id: who.claims.sub });
    return ok({ backupCodes });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: code(error), user_id: who.claims.sub });
    if (!reason) return fail("unavailable", "Couldn't check that code. Try again.", { requestId: ctx.requestId });
    if (reason === "no_factor" || reason === "not_found") return fail("expired", "This set-up has expired. Start again.");
    return fail("invalid_code", "That code didn't work. Check your app's clock and try the newest code.", { fields: { code: "That code didn't work." } });
  }
}

/** Replaces the backup codes; the old ones stop working. Needs a two-factor session. */
export async function regenerateBackupCodes(): Promise<ActionResult<{ backupCodes: string[] }>> {
  const ctx = await actionContext("mfa.backup_codes_regenerate");
  const { who, id } = await identity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to make new backup codes.");
  }
  if (!who.claims.gate?.has_factor) {
    ctx.done("refused", { error_code: "no_factor", user_id: who.claims.sub });
    return fail("no_factor", "Turn on two-factor first.");
  }
  try {
    const r = await id.createBackupCodes({});
    ctx.done("ok", { user_id: who.claims.sub });
    return ok({ backupCodes: r.codes });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: code(error), user_id: who.claims.sub });
    if (reason === "rate_limited" || reason === "rate limited") return fail("rate_limited", "You've made new codes too often. Try again in an hour.");
    if (reason) return fail("aal2_required", "Sign out and back in with your authenticator code, then try again.");
    return fail("unavailable", "Couldn't make new backup codes. Try again.", { requestId: ctx.requestId });
  }
}

export async function removeTotpFactor(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("mfa.unenroll");
  const parsed = z.object({ factorId: z.uuid() }).safeParse({ factorId: formData.get("factorId") });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Refresh the page and try again.");
  }
  const { who, id } = await identity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Sign in again to change two-factor.");
  }
  try {
    // Identity removes the authenticator, and the backup codes with the last one, and logs the event.
    await id.removeTotp({ factorId: parsed.data.factorId });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: code(error), user_id: who.claims.sub });
    if (reason === "not_found" || reason === "no_factor") return fail("not_found", "That authenticator isn't on your account.");
    return fail("unavailable", "Couldn't turn two-factor off. Sign in again with your code, then retry.", { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: who.claims.sub });
  return ok(null);
}

/** Second step of sign-in when the account has two-factor on (/signin/mfa). */
export async function verifySignInCode(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("mfa.challenge");
  const parsed = z.object({ code: codeSchema, next: z.string().max(512).optional() }).safeParse({ code: formData.get("code"), next: formData.get("next") ?? undefined });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter the 6-digit code from your authenticator app.", { fields: fieldErrors(parsed.error.issues) });
  }
  const { who, id } = await identity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Your sign-in expired. Sign in again.");
  }
  let claims;
  try {
    // With several authenticators the code may come from any of them (factor id left empty).
    const v = await id.verifyTotp({ factorId: "", code: parsed.data.code });
    claims = await startSession(v.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: code(error), user_id: who.claims.sub });
    if (reason === "rate_limited" || reason === "rate limited" || reason === "too_many_attempts") return fail("too_many_attempts", "Too many attempts. Wait 15 minutes and try again.");
    if (reason === "no_factor") return fail("no_factor", "Two-factor isn't set up on this account.");
    if (!reason) return fail("unavailable", "Couldn't check that code. Try again.", { requestId: ctx.requestId });
    return fail("invalid_code", "That code didn't work. Try the newest code in your app.", { fields: { code: "That code didn't work." } });
  }
  const next = safeNext(parsed.data.next);
  const home = claims?.gate ? homeFor({ ...claims.gate, username: null }) : "/feed";
  ctx.done("ok", { user_id: who.claims.sub });
  redirect((home === "/feed" && next ? next : home) as Route);
}

const backupCodeSchema = z
  .string()
  .transform((v) => v.replace(/[\s-]/g, "").toLowerCase())
  .pipe(z.string().regex(/^[0-9a-z]{10}$/, "Enter one of your 10-character backup codes."));

/**
 * Second step of sign-in with a backup code instead of the app: identity accepts it once, turns two-factor off
 * (the authenticators and the other codes go), emails the owner, and raises this session; the owner is sent to
 * set it up again.
 */
export async function redeemBackupCode(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("mfa.backup_code_use");
  const parsed = backupCodeSchema.safeParse(formData.get("backupCode"));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter one of your 10-character backup codes.", { fields: { backupCode: "Enter one of your 10-character backup codes." } });
  }
  const { who, id } = await identity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "Your sign-in expired. Sign in again.");
  }
  try {
    const used = await id.useBackupCode({ code: parsed.data });
    if (!used.ok) {
      ctx.done("refused", { error_code: "invalid_code", user_id: who.claims.sub });
      return fail("invalid_code", "That backup code isn't right, or it was already used.", { fields: { backupCode: "That code didn't work." } });
    }
    await startSession(used.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: code(error), user_id: who.claims.sub });
    if (reason === "rate_limited" || reason === "rate limited" || reason === "too_many_attempts") return fail("too_many_attempts", "Too many attempts. Wait 15 minutes and try again.");
    return fail("unavailable", "Couldn't check that code. Try again.", { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: who.claims.sub });
  redirect("/settings/security?backup=used");
}
