"use server";

import { IdentityService, AccountRole, SignOutScope } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import type { Route } from "next";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext, type ActionContext } from "@/lib/actions/context";
import { fail, fieldErrors, ok, type ActionResult } from "@/lib/actions/result";
import {
  clearPendingSignInCode,
  clearPendingVerification,
  pendingSignInCode,
  pendingVerification,
  setAgreementIntent,
  setPendingSignInCode,
  setPendingVerification,
} from "@/lib/auth/cookies";
import { emailDomain, normalizeEmail } from "@/lib/auth/email-domain";
import { homeFor, safeNext } from "@/lib/auth/gate";
import { googleAuthorizeUrl } from "@/lib/auth/google";
import { passwordSchema } from "@/lib/auth/password";
import { deviceHash } from "@/lib/auth/sign-in-record";
import { reasonOf } from "@/lib/services/refusals";
import { callIdentity } from "@/lib/services/server";
import { endSession, refreshGate, startSession } from "@/lib/services/session-actions";
import type { AccessClaims } from "@/lib/services/session";
import { bind, ServiceError } from "@/lib/services/transport";

/**
 * Sign-up, sign-in, codes, Google, password reset and change, sign-out and "not me" (PRD 5.2, 5.27, 10) through
 * identity (W13). Identity owns every rule: the signup gates, breached passwords, rate limits, captcha, device
 * records and new-device alerts. Web validates the form for inline messages, maps identity's reason codes to
 * today's wording, and keeps the session cookies (lib/services/session-actions.ts).
 */

const UNAVAILABLE = "Something went wrong on our side. Try again in a minute.";
const BREACHED = "This password has appeared in a data breach. Choose a different one.";
const CAPTCHA = "Complete the check that you're human, then try again.";

/** Identity's signup refusals, as the old Auth hook worded them. */
const SIGNUP_WORDING: Record<string, string> = {
  invalid_email: "Enter a valid email address.",
  personal_email: "Use your university email.",
  university_email: "Use your company email, not a university one.",
  university_not_on_skilient: "Your university isn't on Skilient yet.",
  wrong_university: "That university doesn't use this email domain.",
  role_not_open: "This kind of account can't sign up here yet.",
  recruiter_portal_closed: "Recruiter accounts aren't open yet. Talk to us at skilient.com/recruiters.",
  university_portal_closed: "University accounts aren't open yet. Talk to us at skilient.com/universities.",
  faculty_portal_closed: "Faculty accounts aren't open yet.",
  signup_refused: "Start again from the Skilient signup page.",
};

const emailSchema = z
  .string()
  .trim()
  .toLowerCase()
  .max(254, "Enter a valid email address.")
  .pipe(z.email("Enter a valid email address."));

function formValues(formData: FormData, keys: string[]): Record<string, string | undefined> {
  const out: Record<string, string | undefined> = {};
  for (const key of keys) {
    const v = formData.get(key);
    out[key] = typeof v === "string" ? v : undefined;
  }
  return out;
}

/** Identity as this request (signed out unless `token`). */
async function identity(token?: string | null) {
  const who = await callIdentity();
  return bind(IdentityService, { requestId: who.requestId, userToken: token === undefined ? who.userToken : token });
}

function errorCode(error: unknown): string {
  return error instanceof ServiceError ? error.reason || `code_${error.code}` : "unknown";
}

/** Where to send someone who just signed in: the two-factor step, their `next`, or their home. */
function destinationAfterSignIn(claims: AccessClaims | null, next: string | null): string {
  if (!claims?.gate) return "/feed";
  const gate = { ...claims.gate, username: null };
  if (gate.has_factor && claims.aal !== "aal2") return next ? `/signin/mfa?next=${encodeURIComponent(next)}` : "/signin/mfa";
  const home = homeFor(gate);
  // A recruiter without two-factor goes straight to turning it on (PRD 5.20): the portal needs it.
  if ((home === "/recruit" || home === "/uni") && claims.aal !== "aal2") return "/settings/security?required=1";
  // `next` wins once nothing is left to do first; the agreement screen carries it along.
  if (next && home === "/feed") return next;
  if (next && home === "/agreement") return `/agreement?next=${encodeURIComponent(next)}`;
  return home;
}

async function device() {
  return { deviceHash: await deviceHash() };
}

// ---------------------------------------------------------------------------
// Sign up (PRD 5.2, 5.27)
// ---------------------------------------------------------------------------

const signUpSchema = z.object({
  fullName: z.string().trim().min(2, "Enter your name (2 to 60 characters).").max(60, "Keep your name under 60 characters."),
  email: emailSchema,
  password: passwordSchema,
  universityId: z.union([z.uuid(), z.literal("")]).optional(),
  acceptAgreement: z.literal("on", { error: "Accept the User Agreement and Privacy Notice to continue." }),
  turnstileToken: z.string().max(4096).optional(),
  // Faculty sign up here too (PRD 5.21); university officials too (PRD 5.23).
  role: z.enum(["student", "faculty", "university_admin"]).optional(),
});

/** Sign-up through identity, which checks every gate; the refusal becomes today's message on the right field. */
async function register(
  ctx: ActionContext,
  input: { email: string; password: string; fullName: string; role: AccountRole; universityId?: string; turnstileToken?: string },
  personalMessage: string,
): Promise<ActionResult> {
  try {
    const id = await identity(null);
    const version = (await id.currentAgreementVersion({})).version;
    const reply = await id.signUp({
      email: input.email,
      password: input.password,
      role: input.role,
      universityId: input.universityId ?? "",
      fullName: input.fullName,
      agreementVersion: version,
      captchaToken: input.turnstileToken ?? "",
    });
    await setPendingVerification(input.email);
    ctx.done("ok", { user_id: reply.userId });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "breached_password") return fail("breached_password", BREACHED, { fields: { password: BREACHED } });
    if (reason === "already_registered") {
      const message = "This email already has an account.";
      return fail("already_registered", `${message} Sign in`, { fields: { email: message } });
    }
    if (reason === "rate_limited") return fail("rate_limited", "Too many attempts. Wait a few minutes and try again.");
    if (reason === "captcha_required" || reason === "captcha_invalid") return fail("captcha", CAPTCHA, { requestId: ctx.requestId });
    if (reason === "invalid_input") return fail("invalid_input", "Check the highlighted fields.");
    if (reason === "personal_email") return fail("personal_email", personalMessage, { fields: { email: personalMessage } });
    if (reason === "university_not_on_skilient") return fail("not_live", SIGNUP_WORDING[reason]!, { fields: { email: SIGNUP_WORDING[reason]! } });
    if (reason === "university_email") return fail("university_email", SIGNUP_WORDING[reason]!, { fields: { email: SIGNUP_WORDING[reason]! } });
    if (reason && SIGNUP_WORDING[reason]) return fail("refused", SIGNUP_WORDING[reason]!, { fields: { email: SIGNUP_WORDING[reason]! } });
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  redirect("/signup/verify");
}

export async function signUp(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_up");
  const parsed = signUpSchema.safeParse(
    formValues(formData, ["fullName", "email", "password", "universityId", "acceptAgreement", "turnstileToken", "role"]),
  );
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const input = parsed.data;
  const role = input.role === "faculty" ? AccountRole.FACULTY : input.role === "university_admin" ? AccountRole.UNIVERSITY_ADMIN : AccountRole.STUDENT;
  // A domain several universities share needs a choice; the form shows the list (fast feedback only, identity decides).
  if (!input.universityId && role === AccountRole.STUDENT) {
    try {
      const who = await callIdentity();
      const owners = await bind(PeopleService, { requestId: who.requestId }).listUniversities({ domain: emailDomain(input.email) ?? "" });
      if (owners.universities.filter((u) => u.live).length > 1) {
        ctx.done("refused", { error_code: "choose_university" });
        return fail("choose_university", "Choose your university.", { fields: { universityId: "Choose your university." } });
      }
    } catch {
      // identity decides below
    }
  }
  return register(ctx, { ...input, role, universityId: input.universityId || undefined }, "Use your university email.");
}

// ---------------------------------------------------------------------------
// Recruiter sign up (PRD 5.20): a company email, never a webmail or university address
// ---------------------------------------------------------------------------

const recruiterSignUpSchema = z.object({
  fullName: z.string().trim().min(2, "Enter your name (2 to 60 characters).").max(60, "Keep your name under 60 characters."),
  email: emailSchema,
  password: passwordSchema,
  acceptAgreement: z.literal("on", { error: "Accept the User Agreement and Privacy Notice to continue." }),
  turnstileToken: z.string().max(4096).optional(),
});

export async function signUpRecruiter(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_up_recruiter");
  const parsed = recruiterSignUpSchema.safeParse(formValues(formData, ["fullName", "email", "password", "acceptAgreement", "turnstileToken"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  return register(ctx, { ...parsed.data, role: AccountRole.RECRUITER }, "Use your work email: webmail addresses can't create a recruiter account.");
}

// ---------------------------------------------------------------------------
// Email verification: 6-digit code (this tab) or link (/auth/confirm)
// ---------------------------------------------------------------------------

const codeSchema = z.object({ code: z.string().trim().regex(/^\d{6}$/, "Enter the 6-digit code from the email.") });

export async function verifyEmailCode(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.verify_code");
  const email = await pendingVerification();
  if (!email) {
    ctx.done("refused", { error_code: "no_pending_signup" });
    return fail("no_pending_signup", "This page has expired. Sign in, or sign up again.");
  }
  const parsed = codeSchema.safeParse(formValues(formData, ["code"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter the 6-digit code from the email.", { fields: fieldErrors(parsed.error.issues) });
  }
  let claims: AccessClaims | null;
  try {
    const reply = await (await identity(null)).verifyEmail({ email, code: parsed.data.code });
    claims = await startSession(reply.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "too_many_attempts") return fail("too_many_attempts", "Too many attempts. Send a new code or wait 15 minutes.");
    if (reason === "account_banned") return fail("suspended", "This account is suspended. Check your email for the reason and how to appeal.");
    if (!reason) return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
    return fail("invalid_code", "That code isn't right. Check the email and try again.");
  }
  await clearPendingVerification();
  ctx.done("ok", { user_id: claims?.sub });
  redirect(destinationAfterSignIn(claims, null) as Route);
}

export async function resendVerificationCode(): Promise<ActionResult> {
  const ctx = await actionContext("auth.resend_code");
  const email = await pendingVerification();
  if (!email) {
    ctx.done("refused", { error_code: "no_pending_signup" });
    return fail("no_pending_signup", "This page has expired. Sign in, or sign up again.");
  }
  try {
    await (await identity(null)).requestEmailCode({ email, captchaToken: "", verify: true });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    // PRD 5.27: resend limited to 3 per hour.
    if (reason === "rate_limited") return fail("rate_limited", "You can resend the code 3 times an hour. Try again later.");
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  ctx.done("ok");
  return ok(null);
}

// ---------------------------------------------------------------------------
// Password sign-in, throttled without lockout (PRD 5.2, 10; decisions 2026-09-28)
// ---------------------------------------------------------------------------

const signInSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, "Enter your password.").max(128, "Enter your password."),
  turnstileToken: z.string().max(4096).optional(),
  next: z.string().max(512).optional(),
});

const waitMessage = (seconds: number) =>
  `Too many wrong passwords. Wait ${seconds} second${seconds === 1 ? "" : "s"} and try again, or sign in with an emailed code.`;

export async function signIn(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_in");
  const parsed = signInSchema.safeParse(formValues(formData, ["email", "password", "turnstileToken", "next"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter your email and password.", { fields: fieldErrors(parsed.error.issues) });
  }
  const input = parsed.data;
  const id = await identity(null);
  const ipHash = ctx.ipHash ?? "";
  let claims: AccessClaims | null;
  try {
    // Never a lockout: at most a wait of seconds, and the emailed code always works.
    const status = await id.signinStatus({ email: input.email, ipHash });
    if (status.retryAfterSeconds > 0) {
      ctx.done("refused", { error_code: "slow_down" });
      return fail("slow_down", waitMessage(status.retryAfterSeconds), { hints: { captcha: status.captchaRequired, retryAfter: status.retryAfterSeconds } });
    }
    const reply = await id.signInPassword({ email: input.email, password: input.password, ...(await device()), ipHash, userAgent: ctx.userAgent, captchaToken: input.turnstileToken ?? "" });
    claims = await startSession(reply.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "email_not_confirmed") {
      await setPendingVerification(input.email);
      let resent = false;
      let rateLimited = false;
      try {
        await id.requestEmailCode({ email: input.email, captchaToken: "", verify: true });
        resent = true;
      } catch (resendError) {
        if (reasonOf(resendError, "identity") === "rate_limited") rateLimited = true;
      }
      const message = resent
        ? `Confirm your email first. We sent a new code to ${input.email}.`
        : "Confirm your email first. Use the code in your inbox or request a new one shortly.";
      return fail("email_not_confirmed", message, { hints: { verify: true, resent, rateLimited } });
    }
    if (reason === "account_banned") return fail("suspended", "This account is suspended. Check your email for the reason and how to appeal.");
    if (reason === "captcha_required" || reason === "captcha_invalid")
      return fail("captcha_required", "Complete the check that you're human, then sign in.", { hints: { captcha: true } });
    if (reason === "invalid_credentials" || reason === "retry_later") {
      const after = await id.signinStatus({ email: input.email, ipHash }).catch(() => null);
      const wait = after?.retryAfterSeconds ?? 0;
      if (wait > 0) return fail("slow_down", waitMessage(wait), { hints: { captcha: !!after?.captchaRequired, retryAfter: wait } });
      return fail("invalid_credentials", "That email and password don't match.", { hints: { captcha: !!after?.captchaRequired } });
    }
    if (reason === "rate_limited") return fail("rate_limited", "Too many attempts. Wait a few minutes, or sign in with an emailed code.");
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: claims?.sub });
  redirect(destinationAfterSignIn(claims, safeNext(input.next)) as Route);
}

// ---------------------------------------------------------------------------
// Sign in with an emailed code (decisions 2026-09-28): always available, even while
// password sign-in is slowed, so nobody can lock a student out.
// ---------------------------------------------------------------------------

const requestCodeSchema = z.object({
  email: emailSchema,
  turnstileToken: z.string().max(4096).optional(),
  next: z.string().max(512).optional(),
});

const CODES_SENT = "We've sent 5 codes to this address in the last hour. Use the newest one, or try again later.";

export async function requestSignInCode(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_in_code_request");
  const parsed = requestCodeSchema.safeParse(formValues(formData, ["email", "turnstileToken", "next"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter a valid email address.", { fields: fieldErrors(parsed.error.issues) });
  }
  const input = parsed.data;
  try {
    // Same answer whether or not the account exists (unknown addresses get no email).
    await (await identity(null)).requestEmailCode({ email: input.email, captchaToken: input.turnstileToken ?? "", verify: false });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "captcha_required" || reason === "captcha_invalid") return fail("captcha", CAPTCHA, { requestId: ctx.requestId });
    if (reason === "rate_limited") return fail("rate_limited", CODES_SENT);
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  await setPendingSignInCode(input.email);
  ctx.done("ok");
  const next = safeNext(input.next);
  redirect((next ? `/signin/code?next=${encodeURIComponent(next)}` : "/signin/code") as Route);
}

const signInCodeSchema = z.object({
  code: z.string().trim().regex(/^\d{6}$/, "Enter the 6-digit code from the email."),
  next: z.string().max(512).optional(),
});

export async function verifyEmailSignInCode(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_in_code_verify");
  const email = await pendingSignInCode();
  if (!email) {
    ctx.done("refused", { error_code: "no_pending_code" });
    return fail("no_pending_code", "This code request has expired. Ask for a new code.");
  }
  const parsed = signInCodeSchema.safeParse(formValues(formData, ["code", "next"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter the 6-digit code from the email.", { fields: fieldErrors(parsed.error.issues) });
  }
  let claims: AccessClaims | null;
  try {
    const reply = await (await identity(null)).signInWithCode({ email, code: parsed.data.code, ...(await device()), ipHash: ctx.ipHash ?? "", userAgent: ctx.userAgent });
    claims = await startSession(reply.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "too_many_attempts") return fail("too_many_attempts", "Too many wrong codes. Ask for a new code.");
    if (reason === "account_banned") return fail("suspended", "This account is suspended. Check your email for the reason and how to appeal.");
    if (!reason) return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
    return fail("invalid_code", "That code is wrong or has expired. Check the newest email, or ask for a new code.");
  }
  await clearPendingSignInCode();
  ctx.done("ok", { user_id: claims?.sub });
  redirect(destinationAfterSignIn(claims, safeNext(parsed.data.next)) as Route);
}

/** Resends to the address held in the httpOnly cookie. */
export async function resendSignInCode(): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_in_code_resend");
  const email = await pendingSignInCode();
  if (!email) {
    ctx.done("refused", { error_code: "no_pending_code" });
    return fail("no_pending_code", "This code request has expired. Ask for a new code.");
  }
  try {
    await (await identity(null)).requestEmailCode({ email, captchaToken: "", verify: false });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "rate_limited") return fail("rate_limited", CODES_SENT);
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  ctx.done("ok");
  return ok(null);
}

export async function forgetSignInCode(): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_in_code_forget");
  await clearPendingSignInCode();
  ctx.done("ok");
  redirect("/signin/code");
}

// ---------------------------------------------------------------------------
// Google sign-in, university accounts only (PRD 5.27): web runs the redirect with PKCE (lib/auth/google.ts);
// identity exchanges the code and checks the domain at /auth/callback.
// ---------------------------------------------------------------------------

const googleSchema = z.object({
  next: z.string().max(512).optional(),
  email: z.string().max(254).optional(),
  acceptAgreement: z.literal("on").optional(),
});

export async function startGoogleSignIn(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.google_start");
  const parsed = googleSchema.safeParse(formValues(formData, ["next", "email", "acceptAgreement"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Try again from the sign-in page.");
  }
  if (parsed.data.acceptAgreement) {
    const version = (await (await identity(null)).currentAgreementVersion({}).catch(() => ({ version: 0 }))).version;
    if (version) await setAgreementIntent(version);
  }
  // `hd` is only a hint for Google's account chooser; identity enforces the domain.
  const hint = parsed.data.email ? emailDomain(normalizeEmail(parsed.data.email)) : null;
  const url = await googleAuthorizeUrl(ctx.origin, safeNext(parsed.data.next), hint);
  if (!url) {
    ctx.done("error", { error_code: "google_not_configured" });
    return fail("unavailable", "Google sign-in isn't available right now. Use your email and password.", { requestId: ctx.requestId });
  }
  ctx.done("ok");
  redirect(url as Route);
}

// ---------------------------------------------------------------------------
// Password reset (PRD 5.2): identity emails a one-hour link to /reset-password?token=
// ---------------------------------------------------------------------------

export async function requestPasswordReset(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.password_reset_request");
  const parsed = z.object({ email: emailSchema }).safeParse(formValues(formData, ["email"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Enter a valid email address.", { fields: fieldErrors(parsed.error.issues) });
  }
  try {
    // Same answer whether or not the account exists.
    await (await identity(null)).requestPasswordReset({ email: parsed.data.email, captchaToken: "" });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "rate_limited") return fail("rate_limited", "Too many reset emails. Try again in an hour.");
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  ctx.done("ok");
  return ok(null);
}

const resetSchema = z
  .object({ token: z.string().min(1).max(200), password: passwordSchema, confirm: z.string() })
  .refine((v) => v.password === v.confirm, { path: ["confirm"], message: "The two passwords don't match." });

export async function resetPassword(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.password_reset");
  const parsed = resetSchema.safeParse(formValues(formData, ["token", "password", "confirm"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    if (parsed.error.issues.some((i) => i.path[0] === "token")) return fail("expired", "This reset link has expired. Ask for a new one.");
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  let claims: AccessClaims | null;
  try {
    // A reset ends every other session (PRD 10) and logs the security event; identity does both.
    const reply = await (await identity(null)).resetPassword({ token: parsed.data.token, newPassword: parsed.data.password });
    claims = await startSession(reply.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error) });
    if (reason === "breached_password") return fail("breached_password", BREACHED, { fields: { password: BREACHED } });
    if (reason === "same_password") return fail("same_password", "Choose a password you haven't used here before.", { fields: { password: "Choose a new password." } });
    if (reason === "reset_link_expired" || reason === "invalid_input") return fail("expired", "This reset link has expired. Ask for a new one.");
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: claims?.sub });
  redirect(destinationAfterSignIn(claims, null) as Route);
}

// ---------------------------------------------------------------------------
// Change password while signed in (Settings → Security; ASVS V6.2.2/V6.2.3): identity checks the current
// password, ends every other session and returns a fresh one for this device.
// ---------------------------------------------------------------------------

const changeSchema = z
  .object({ current: z.string().min(1, "Enter your current password.").max(128), password: passwordSchema, confirm: z.string() })
  .refine((v) => v.password === v.confirm, { path: ["confirm"], message: "The two passwords don't match." })
  .refine((v) => v.password !== v.current, { path: ["password"], message: "Choose a password you haven't used here before." });

export async function changePassword(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("auth.password_change");
  const parsed = changeSchema.safeParse(formValues(formData, ["current", "password", "confirm"]));
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const who = await callIdentity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("unauthenticated", "Sign in again to change your password.");
  }
  try {
    const reply = await (await identity()).changePassword({ currentPassword: parsed.data.current, newPassword: parsed.data.password });
    await startSession(reply.session);
  } catch (error) {
    const reason = reasonOf(error, "identity");
    ctx.done(reason ? "refused" : "error", { error_code: errorCode(error), user_id: who.claims.sub });
    if (reason === "rate_limited" || reason === "too_many_attempts") return fail("rate_limited", "Too many tries. Wait 15 minutes and try again.");
    if (reason === "wrong_password" || reason === "invalid_credentials") {
      const message = "That isn't your current password. Signed up with Google? Use \"Forgot password\" on the sign-in page to set one.";
      return fail("wrong_password", message, { fields: { current: message } });
    }
    if (reason === "breached_password") return fail("breached_password", BREACHED, { fields: { password: BREACHED } });
    if (reason === "same_password") return fail("same_password", "Choose a password you haven't used here before.", { fields: { password: "Choose a new password." } });
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  ctx.done("ok", { user_id: who.claims.sub });
  return ok(null);
}

// ---------------------------------------------------------------------------
// Sign out (PRD 5.2): the client then clears its state and hard-navigates to "/".
// ---------------------------------------------------------------------------

export async function signOut(): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_out");
  const who = await callIdentity();
  let failed = false;
  if (who.userToken) {
    try {
      await (await identity()).signOut({ scope: SignOutScope.LOCAL });
    } catch {
      failed = true;
    }
  }
  await endSession();
  ctx.done(failed ? "error" : "ok", { user_id: who.claims?.sub });
  return ok(null);
}

export async function signOutOtherDevices(): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_out_others");
  const who = await callIdentity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "You're already signed out.");
  }
  try {
    const id = await identity();
    await id.signOut({ scope: SignOutScope.OTHERS });
    // Revoking other sessions bumps token_version; rotate this device's tokens immediately so it stays signed in.
    await refreshGate();
  } catch (error) {
    ctx.done("error", { user_id: who.claims.sub, error_code: errorCode(error) });
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  revalidatePath("/settings/security");
  ctx.done("ok", { user_id: who.claims.sub });
  return ok(null);
}

export async function signOutEverywhere(): Promise<ActionResult> {
  const ctx = await actionContext("auth.sign_out_everywhere");
  const who = await callIdentity();
  if (!who.claims) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", "You're already signed out.");
  }
  try {
    const id = await identity();
    await id.logSecurityEvent({ kind: "signed_out_everywhere", ipHash: ctx.ipHash ?? "", userAgent: ctx.userAgent });
    await id.signOut({ scope: SignOutScope.GLOBAL });
  } catch (error) {
    ctx.done("error", { user_id: who.claims.sub, error_code: errorCode(error) });
    return fail("unavailable", UNAVAILABLE, { requestId: ctx.requestId });
  }
  await endSession();
  ctx.done("ok", { user_id: who.claims.sub });
  return ok(null);
}

// ---------------------------------------------------------------------------
// "This wasn't me" (PRD 10): from the new-device email, signed in or not.
// ---------------------------------------------------------------------------

export async function reportNotMe(formData: FormData): Promise<ActionResult> {
  const ctx: ActionContext = await actionContext("auth.not_me");
  const token = formValues(formData, ["token"]).token ?? "";
  if (!/^[0-9a-f]{64}$/.test(token)) {
    ctx.done("refused", { error_code: "invalid_token" });
    return fail("invalid_token", "This link isn't valid. Sign in and change your password from Settings.");
  }
  try {
    const id = await identity(null);
    const result = await id.securityNotMe({ token });
    if (!result.ok || !result.email) throw new Error("token_used_or_expired");
    // Every session is already gone; drop this browser's cookies and send a reset link.
    await endSession();
    await id.requestPasswordReset({ email: result.email, captchaToken: "" }).catch(() => undefined);
  } catch (error) {
    ctx.done("refused", { error_code: errorCode(error) });
    return fail("invalid_token", "This link has expired or was already used. Reset your password from the sign-in page.");
  }
  ctx.done("ok");
  return ok(null);
}

