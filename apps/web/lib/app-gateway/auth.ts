import "server-only";

import { Code, type CallOptions } from "@connectrpc/connect";
import { AccountRole, IdentityService, SignOutScope } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { z } from "zod";
import { emailDomain } from "@/lib/auth/email-domain";
import { PASSWORD_MAX, passwordSchema } from "@/lib/auth/password";
import { hashIp, sha256Hex } from "@/lib/security/hash";
import { clientIp, userAgent } from "@/lib/security/request-meta";
import { refreshSession } from "@/lib/services/refresh";
import { verifyAccessToken } from "@/lib/services/session";
import { bind, toServiceError, type ServiceError } from "@/lib/services/transport";
import { AppRefusal, readBody, unavailable, type AppCall } from "./http";
import { AUTH_WORDING, confirmEmail, SESSION_ENDED, slowDown } from "./wording";

/**
 * `POST /api/app/auth/*` (docs/mobile/gateway.md): signing up, in and out for the Android app, through identity as
 * web's actions do (lib/actions/auth.ts). Identity owns every rule; this fills in what the app may not choose (the
 * IP hash, the device hash, the user agent, the agreement's version) and words the refusals as web does. A session
 * goes back in the body: no cookie is read or set. Nothing the person typed is ever logged.
 */
const MAX_BODY_BYTES = 16 * 1024;

const email = z.string().trim().toLowerCase().max(254).pipe(z.email());
const code = z.string().trim().regex(/^\d{6}$/);
const installId = z.string().regex(/^[A-Za-z0-9_-]{16,128}$/);
const integrityToken = z.string().max(4096).default("");

const identity = (call: AppCall, userToken: string | null = null) => bind(IdentityService, { requestId: call.requestId, userToken });

async function input<T>(call: AppCall, schema: z.ZodType<T>, message: string): Promise<T> {
  const raw = await readBody(call.request, MAX_BODY_BYTES);
  let json: unknown;
  try {
    json = JSON.parse(raw?.toString("utf8") ?? "");
  } catch {
    json = undefined;
  }
  const parsed = schema.safeParse(json);
  if (parsed.success) return parsed.data;
  const fields = new Set(parsed.error.issues.map((i) => String(i.path[0] ?? "body")));
  throw new AppRefusal(400, "app", "invalid_input", message, { values: [...fields] });
}

const deviceOf = (call: AppCall, install: string) => ({ deviceHash: sha256Hex(install), ...originOf(call) });
const originOf = (call: AppCall) => ({ ipHash: hashIp(clientIp(call.request.headers)) ?? "", userAgent: userAgent(call.request.headers) });

/**
 * The app's key, for the calls whose answer says nothing secret: a repeat gets the first answer instead of a second
 * email. The ones that end in a session don't keep it, because identity refuses to repeat a session.
 */
function once(call: AppCall): CallOptions {
  const key = call.request.headers.get("idempotency-key");
  return key ? { headers: { "idempotency-key": key } } : {};
}

const STATUS: Partial<Record<Code, number>> = {
  [Code.InvalidArgument]: 400,
  [Code.Unauthenticated]: 401,
  [Code.PermissionDenied]: 403,
  [Code.AlreadyExists]: 409,
  [Code.FailedPrecondition]: 412,
  [Code.ResourceExhausted]: 429,
};

/** Both captcha refusals ask the app for the same thing. */
const reasonIn = (e: ServiceError) => (e.reason === "captcha_invalid" ? "captcha_required" : e.reason);

/** Identity's refusal in web's words, or an outage where web has none for it. */
function refused(error: unknown, wording: Record<string, string>): AppRefusal {
  if (error instanceof AppRefusal) return error;
  const e = toServiceError("identity", error);
  const reason = reasonIn(e);
  const status = STATUS[e.code];
  const message = wording[reason];
  if (!status || !message) return unavailable(e.reason || `code_${e.code}`);
  return new AppRefusal(status, "identity", reason, message);
}

async function signedIn(call: AppCall, s: { accessToken: string; refreshToken: string; expiresInSeconds: number } | undefined, extra: Record<string, unknown> = {}): Promise<Response> {
  if (!s?.accessToken || !s.refreshToken) throw unavailable("no_session");
  call.fields.user_id = (await verifyAccessToken(s.accessToken))?.sub;
  return Response.json({ session: { access_token: s.accessToken, refresh_token: s.refreshToken, expires_in_seconds: s.expiresInSeconds || 600 }, ...extra });
}

const passwordInput = z.object({ email, password: z.string().min(1).max(PASSWORD_MAX), install_id: installId, integrity_token: integrityToken });

export async function password(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.password;
  const body = await input(call, passwordInput, wording.invalid_input);
  const id = identity(call);
  const device = deviceOf(call, body.install_id);
  const wait = async () => (await id.signinStatus({ email: body.email, ipHash: device.ipHash })).retryAfterSeconds;
  const slow = (seconds: number) => new AppRefusal(429, "identity", "slow_down", slowDown(seconds), { retryAfterSeconds: seconds });
  let reply;
  try {
    // Never a lockout: at most a wait of seconds, and the emailed code always works.
    const seconds = await wait();
    if (seconds > 0) throw slow(seconds);
    reply = await id.signInPassword({ email: body.email, password: body.password, ...device, captchaToken: body.integrity_token });
  } catch (error) {
    if (error instanceof AppRefusal) throw error;
    const e = toServiceError("identity", error);
    if (e.reason === "email_not_confirmed") {
      const sent = await id.requestEmailCode({ email: body.email, captchaToken: "", verify: true }).then(() => true, () => false);
      throw new AppRefusal(412, "identity", e.reason, confirmEmail(body.email, sent));
    }
    if (e.reason === "invalid_credentials" || e.reason === "retry_later") {
      const seconds = await wait().catch(() => 0);
      throw seconds > 0 ? slow(seconds) : new AppRefusal(401, "identity", "invalid_credentials", wording.invalid_credentials);
    }
    throw refused(e, wording);
  }
  return signedIn(call, reply.session);
}

const codeRequestInput = z.object({ email, integrity_token: integrityToken, verify: z.boolean().default(false) });

/** The answer is the same whether or not the address has an account. */
export async function codeRequest(call: AppCall): Promise<Response> {
  const body = await input(call, codeRequestInput, AUTH_WORDING.codeRequest.invalid_input);
  try {
    await identity(call).requestEmailCode({ email: body.email, captchaToken: body.integrity_token, verify: body.verify }, once(call));
  } catch (error) {
    throw refused(error, body.verify ? AUTH_WORDING.codeResend : AUTH_WORDING.codeRequest);
  }
  return Response.json({});
}

const codeConfirmInput = z.object({ email, code, install_id: installId });

export async function codeConfirm(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.codeConfirm;
  const body = await input(call, codeConfirmInput, wording.invalid_input);
  const reply = await identity(call)
    .signInWithCode({ email: body.email, code: body.code, ...deviceOf(call, body.install_id) })
    .catch((error: unknown) => Promise.reject(refused(error, wording)));
  return signedIn(call, reply.session);
}

const signupInput = z.object({
  full_name: z.string().trim().min(2).max(60),
  email,
  password: passwordSchema,
  university_id: z.union([z.uuid(), z.literal("")]).default(""),
  accept_agreement: z.literal(true),
  integrity_token: integrityToken,
});

/** A new student. Other kinds of account sign up on the website. */
export async function signup(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.signup;
  const body = await input(call, signupInput, wording.invalid_input);
  // A domain several universities share needs a choice; the app shows the list (fast feedback only, identity decides).
  if (!body.university_id) {
    const owners = await bind(PeopleService, { requestId: call.requestId })
      .listUniversities({ domain: emailDomain(body.email) ?? "" })
      .catch(() => null);
    if ((owners?.universities.filter((u) => u.live).length ?? 0) > 1) throw new AppRefusal(412, "app", "choose_university", wording.choose_university);
  }
  const id = identity(call);
  try {
    const { version } = await id.currentAgreementVersion({});
    const reply = await id.signUp(
      {
        email: body.email,
        password: body.password,
        role: AccountRole.STUDENT,
        universityId: body.university_id,
        fullName: body.full_name,
        agreementVersion: version,
        captchaToken: body.integrity_token,
      },
      once(call),
    );
    call.fields.user_id = reply.userId;
  } catch (error) {
    throw refused(error, wording);
  }
  return Response.json({});
}

const verifyEmailInput = z.object({ email, code });

export async function verifyEmail(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.verifyEmail;
  const body = await input(call, verifyEmailInput, wording.invalid_input);
  const reply = await identity(call)
    .verifyEmail({ email: body.email, code: body.code })
    .catch((error: unknown) => Promise.reject(refused(error, wording)));
  return signedIn(call, reply.session);
}

const googleInput = z.object({ id_token: z.string().min(1).max(8192), nonce: z.string().min(16).max(256), accept_agreement: z.boolean().default(false), install_id: installId });

export async function google(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.google;
  const body = await input(call, googleInput, wording.invalid_input);
  const id = identity(call);
  // Unknown for a moment is not a refusal, as on web: the agreement screen then asks.
  const agreementVersion = body.accept_agreement ? await id.currentAgreementVersion({}).then((r) => r.version, () => 0) : 0;
  let reply;
  try {
    reply = await id.signInWithGoogleIdToken({ idToken: body.id_token, nonce: body.nonce, ...deviceOf(call, body.install_id), agreementVersion });
  } catch (error) {
    const e = toServiceError("identity", error);
    // Not configured here, or Google can't be reached: the other ways in still work.
    if (e.code === Code.Unavailable && e.reason) throw new AppRefusal(503, "identity", "google_unavailable", wording.google_unavailable, { logAs: e.reason });
    // Every other refusal of the token reads the same to the person; the reason stays identity's.
    throw refused(e, e.reason ? { [e.reason]: wording.google_failed, ...wording } : wording);
  }
  return signedIn(call, reply.session, { new_account: reply.newAccount });
}

const resetRequestInput = z.object({ email, integrity_token: integrityToken });

/** The answer is the same whether or not the address has an account. */
export async function resetRequest(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.resetRequest;
  const body = await input(call, resetRequestInput, wording.invalid_input);
  try {
    await identity(call).requestPasswordReset({ email: body.email, captchaToken: body.integrity_token }, once(call));
  } catch (error) {
    throw refused(error, wording);
  }
  return Response.json({});
}

const resetConfirmInput = z.object({ token: z.string().min(1).max(200), new_password: passwordSchema });

export async function resetConfirm(call: AppCall): Promise<Response> {
  const wording = AUTH_WORDING.resetConfirm;
  const body = await input(call, resetConfirmInput, wording.invalid_input);
  const reply = await identity(call)
    .resetPassword({ token: body.token, newPassword: body.new_password })
    .catch((error: unknown) => Promise.reject(refused(error, wording)));
  return signedIn(call, reply.session);
}

const refreshInput = z.object({ refresh_token: z.string().min(1).max(200) });

/** Web's own refresh, so concurrent refreshes of one token share a call here too. */
export async function refresh(call: AppCall): Promise<Response> {
  const body = await input(call, refreshInput, SESSION_ENDED);
  const outcome = await refreshSession(body.refresh_token, call.requestId);
  if (outcome.kind === "ended") throw new AppRefusal(401, "identity", "session_ended", SESSION_ENDED);
  if (outcome.kind === "unavailable") throw unavailable("refresh_unavailable");
  return signedIn(call, outcome.tokens);
}

/** Ends this device's session. A session identity has already ended is signed out all the same. */
export async function signout(call: AppCall): Promise<Response> {
  const claims = await verifyAccessToken(call.token);
  if (!claims) throw new AppRefusal(401, "app", "token_invalid", SESSION_ENDED);
  call.fields.user_id = claims.sub;
  try {
    await identity(call, call.token).signOut({ scope: SignOutScope.LOCAL });
  } catch (error) {
    const e = toServiceError("identity", error);
    if (!e.refused) throw unavailable(e.reason || `code_${e.code}`);
  }
  return Response.json({});
}
