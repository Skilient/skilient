import { createHash } from "node:crypto";
import { Code } from "@connectrpc/connect";
import { AccountRole, SignOutScope } from "@skilient/contracts/identity/v1/identity_pb";
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { POST as codeConfirm } from "@/app/api/app/auth/code/confirm/route";
import { POST as codeRequest } from "@/app/api/app/auth/code/request/route";
import { POST as google } from "@/app/api/app/auth/google/route";
import { POST as password } from "@/app/api/app/auth/password/route";
import { POST as refresh } from "@/app/api/app/auth/refresh/route";
import { POST as resetConfirm } from "@/app/api/app/auth/reset/confirm/route";
import { POST as resetRequest } from "@/app/api/app/auth/reset/request/route";
import { POST as signout } from "@/app/api/app/auth/signout/route";
import { POST as signup } from "@/app/api/app/auth/signup/route";
import { POST as verifyEmail } from "@/app/api/app/auth/verify-email/route";
import { postJson, refusal, startWorld, USER, type World } from "./app-gateway-support";

let world: World;
beforeAll(async () => {
  world = await startWorld();
});
afterAll(() => world.close());
beforeEach(() => world.reset());

const INSTALL = "install-0123456789abcdef";
const EMAIL = "ayesha.khan@nutech.edu.pk";
const PASSWORD = "correct horse battery";
const PHONE = { "user-agent": "Skilient Android 1.0 (Pixel 7)", "x-forwarded-for": "203.0.113.9" };
const KEY = "7b1d3c9e-0f0a-4a55-8c3e-5a2f6d7e8f90";
const SESSION = { accessToken: "access", refreshToken: "refresh", expiresInSeconds: 600 };
const ANSWER = { session: { access_token: "access", refresh_token: "refresh", expires_in_seconds: 600 } };
const error = (r: { body: Record<string, unknown> }) => r.body.error as { service: string; reason: string; message: string; values: unknown[]; retry_after_seconds: number };

describe("POST /api/app/auth/password", () => {
  const body = { email: ` ${EMAIL.toUpperCase()} `, password: PASSWORD, install_id: INSTALL, integrity_token: "pi1:abc" };

  it("signs in, filling the device hash, IP hash and user agent, and sets no cookie", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({ retryAfterSeconds: 0 });
    world.fakes["IdentityService/SignInPassword"] = async () => ({ session: { ...SESSION, accessToken: await world.token() } });
    const reply = await postJson(password, "/auth/password", { ...body, ip_hash: "x", user_agent: "x" }, PHONE);
    expect(reply.status).toBe(200);
    expect(reply.body.session).toMatchObject({ refresh_token: "refresh", expires_in_seconds: 600 });
    expect(reply.headers.get("set-cookie")).toBeNull();
    expect(reply.headers.get("cache-control")).toBe("no-store");
    const sent = world.callsTo("IdentityService/SignInPassword")[0]!.message;
    expect(sent).toMatchObject({ email: EMAIL, password: PASSWORD, deviceHash: createHash("sha256").update(INSTALL).digest("hex"), userAgent: PHONE["user-agent"], captchaToken: "pi1:abc" });
    expect(sent.ipHash).toMatch(/^[0-9a-f]{64}$/);
    expect(world.logs).toHaveLength(1);
    expect(world.logs[0]).toMatchObject({ action: "app.auth.password", outcome: "ok", user_id: USER });
  });

  it("asks for a wait instead of trying, while identity slows the address down", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({ retryAfterSeconds: 8 });
    const reply = await postJson(password, "/auth/password", body);
    expect(reply.status).toBe(429);
    expect(error(reply)).toEqual({ service: "identity", reason: "slow_down", message: "Too many wrong passwords. Wait 8 seconds and try again, or sign in with an emailed code.", values: [], retry_after_seconds: 8 });
    expect(world.callsTo("IdentityService/SignInPassword")).toEqual([]);
  });

  it("words a wrong password as web does, and the wait it may bring", async () => {
    let wait = 0;
    world.fakes["IdentityService/SigninStatus"] = () => ({ retryAfterSeconds: wait });
    world.fakes["IdentityService/SignInPassword"] = () => {
      throw refusal(Code.Unauthenticated, "invalid_credentials");
    };
    const wrong = await postJson(password, "/auth/password", body);
    expect([wrong.status, error(wrong).reason, error(wrong).message]).toEqual([401, "invalid_credentials", "That email and password don't match."]);
    world.fakes["IdentityService/SignInPassword"] = () => {
      wait = 1;
      throw refusal(Code.Unauthenticated, "invalid_credentials");
    };
    const slowed = await postJson(password, "/auth/password", body);
    expect([slowed.status, error(slowed).reason, error(slowed).retry_after_seconds]).toEqual([429, "slow_down", 1]);
    expect(error(slowed).message).toContain("Wait 1 second and");
  });

  it("says the address isn't confirmed, and leaves asking for a code to the app", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({});
    world.fakes["IdentityService/SignInPassword"] = () => {
      throw refusal(Code.FailedPrecondition, "email_not_confirmed");
    };
    const reply = await postJson(password, "/auth/password", body);
    expect([reply.status, error(reply).reason, error(reply).message]).toEqual([412, "email_not_confirmed", "Confirm your email first."]);
    expect(world.callsTo("IdentityService/RequestEmailCode")).toEqual([]);
  });

  it("takes an integrity token as long as identity does", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({});
    world.fakes["IdentityService/SignInPassword"] = () => ({ session: SESSION });
    const token = `pi1:${"x".repeat(11_996)}`;
    expect((await postJson(password, "/auth/password", { ...body, integrity_token: token })).status).toBe(200);
    expect(error(await postJson(password, "/auth/password", { ...body, integrity_token: `${token}x` })).values).toEqual(["integrity_token"]);
  });

  it("gives both captcha refusals one reason, and a ban its own", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({});
    const answer = async (code: Code, reason: string) => {
      world.fakes["IdentityService/SignInPassword"] = () => {
        throw refusal(code, reason);
      };
      const r = await postJson(password, "/auth/password", body);
      return [r.status, error(r).reason];
    };
    expect(await answer(Code.FailedPrecondition, "captcha_required")).toEqual([412, "captcha_required"]);
    expect(await answer(Code.FailedPrecondition, "captcha_invalid")).toEqual([412, "captcha_required"]);
    expect(await answer(Code.PermissionDenied, "account_banned")).toEqual([403, "account_banned"]);
  });

  it("names the fields it can't read, refuses more than 16 KB, and calls nothing", async () => {
    const bad = await postJson(password, "/auth/password", { email: "nope", password: "", install_id: INSTALL });
    expect([bad.status, error(bad).service, error(bad).reason, error(bad).values]).toEqual([400, "app", "invalid_input", ["email", "password"]]);
    expect(error(await postJson(password, "/auth/password", "{not json")).reason).toBe("invalid_input");
    expect(error(await postJson(password, "/auth/password", { ...body, extra: "x".repeat(17 * 1024) })).reason).toBe("invalid_input");
    expect(world.calls).toEqual([]);
  });

  it("logs neither the address, the password, the install id nor a token", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({});
    world.fakes["IdentityService/SignInPassword"] = () => ({ session: SESSION });
    await postJson(password, "/auth/password", body);
    world.fakes["IdentityService/SignInPassword"] = () => {
      throw refusal(Code.Unauthenticated, "invalid_credentials");
    };
    await postJson(password, "/auth/password", body);
    await postJson(password, "/auth/password", { ...body, email: "nope" });
    const logged = JSON.stringify(world.logs).toLowerCase();
    expect(world.logs).toHaveLength(3);
    for (const secret of [EMAIL, "ayesha", PASSWORD, INSTALL, "pi1:abc", '"access"', '"refresh"']) expect(logged).not.toContain(secret);
  });
});

describe("the emailed codes", () => {
  it("asks for a sign-in code or a new sign-up code, with web's wording for each limit", async () => {
    world.fakes["IdentityService/RequestEmailCode"] = () => ({});
    const headers = { "idempotency-key": KEY };
    expect(await postJson(codeRequest, "/auth/code/request", { email: EMAIL, integrity_token: "pi1:x" }, headers)).toMatchObject({ status: 200, body: {} });
    await postJson(codeRequest, "/auth/code/request", { email: EMAIL, verify: true }, headers);
    expect(world.callsTo("IdentityService/RequestEmailCode").map((c) => [c.message.verify, c.message.captchaToken, c.headers.get("idempotency-key")])).toEqual([
      [false, "pi1:x", KEY],
      [true, "", KEY],
    ]);
    world.fakes["IdentityService/RequestEmailCode"] = () => {
      throw refusal(Code.ResourceExhausted, "rate_limited");
    };
    expect(error(await postJson(codeRequest, "/auth/code/request", { email: EMAIL })).message).toContain("We've sent 5 codes");
    expect(error(await postJson(codeRequest, "/auth/code/request", { email: EMAIL, verify: true })).message).toContain("3 times an hour");
  });

  it("signs in with a code, without the app's key: identity never repeats a session", async () => {
    world.fakes["IdentityService/SignInWithCode"] = () => ({ session: SESSION });
    const reply = await postJson(codeConfirm, "/auth/code/confirm", { email: EMAIL, code: "123456", install_id: INSTALL }, { ...PHONE, "idempotency-key": KEY });
    expect(reply.body).toEqual(ANSWER);
    const [call] = world.callsTo("IdentityService/SignInWithCode");
    expect(call!.message).toMatchObject({ code: "123456", userAgent: PHONE["user-agent"], deviceHash: createHash("sha256").update(INSTALL).digest("hex") });
    expect(call!.headers.get("idempotency-key")).not.toBe(KEY);
  });

  it("refuses a wrong code on both screens in that screen's words", async () => {
    const wrong = () => {
      throw refusal(Code.Unauthenticated, "invalid_code");
    };
    world.fakes["IdentityService/SignInWithCode"] = wrong;
    world.fakes["IdentityService/VerifyEmail"] = wrong;
    const signIn = await postJson(codeConfirm, "/auth/code/confirm", { email: EMAIL, code: "123456", install_id: INSTALL });
    const verify = await postJson(verifyEmail, "/auth/verify-email", { email: EMAIL, code: "123456" });
    expect([signIn.status, error(signIn).reason, error(signIn).message]).toEqual([401, "invalid_code", "That code is wrong or has expired. Check the newest email, or ask for a new code."]);
    expect([verify.status, error(verify).reason, error(verify).message]).toEqual([401, "invalid_code", "That code isn't right. Check the email and try again."]);
    world.fakes["IdentityService/VerifyEmail"] = () => ({ session: SESSION });
    expect((await postJson(verifyEmail, "/auth/verify-email", { email: EMAIL, code: "123456" })).body).toEqual(ANSWER);
  });
});

describe("POST /api/app/auth/signup", () => {
  const body = { full_name: "Ayesha Khan", email: EMAIL, password: PASSWORD, university_id: "", accept_agreement: true, integrity_token: "" };
  const universities = (...live: boolean[]) => () => ({ universities: live.map((l, i) => ({ id: `u${i}`, name: `U${i}`, live: l })) });

  it("creates a student who accepted the agreement's current version", async () => {
    world.fakes["PeopleService/ListUniversities"] = universities(true, false);
    world.fakes["IdentityService/CurrentAgreementVersion"] = () => ({ version: 4 });
    world.fakes["IdentityService/SignUp"] = () => ({ userId: USER });
    expect(await postJson(signup, "/auth/signup", body, { "idempotency-key": KEY })).toMatchObject({ status: 200, body: {} });
    const [call] = world.callsTo("IdentityService/SignUp");
    expect(call!.message).toMatchObject({ email: EMAIL, fullName: "Ayesha Khan", role: AccountRole.STUDENT, agreementVersion: 4, universityId: "" });
    expect(call!.headers.get("idempotency-key")).toBe(KEY);
  });

  it("asks for the university when several live ones share the domain", async () => {
    world.fakes["PeopleService/ListUniversities"] = universities(true, true);
    const reply = await postJson(signup, "/auth/signup", body);
    expect([reply.status, error(reply).reason, error(reply).values]).toEqual([412, "choose_university", []]);
    expect(world.callsTo("IdentityService/SignUp")).toEqual([]);
  });

  it("needs the agreement accepted", async () => {
    const reply = await postJson(signup, "/auth/signup", { ...body, accept_agreement: false });
    expect([reply.status, error(reply).reason, error(reply).values]).toEqual([400, "invalid_input", ["accept_agreement"]]);
  });

  it("passes identity's reasons on in web's words", async () => {
    world.fakes["PeopleService/ListUniversities"] = universities(true);
    world.fakes["IdentityService/CurrentAgreementVersion"] = () => ({ version: 1 });
    const answer = async (code: Code, reason: string) => {
      world.fakes["IdentityService/SignUp"] = () => {
        throw refusal(code, reason);
      };
      const r = await postJson(signup, "/auth/signup", body);
      return [r.status, error(r).reason, error(r).message];
    };
    expect(await answer(Code.AlreadyExists, "already_registered")).toEqual([409, "already_registered", "This email already has an account."]);
    expect(await answer(Code.InvalidArgument, "breached_password")).toEqual([400, "breached_password", "This password has appeared in a data breach. Choose a different one."]);
    expect(await answer(Code.PermissionDenied, "personal_email")).toEqual([403, "personal_email", "Use your university email."]);
    // Nothing web words: an outage to the person, and the reason only in the log.
    expect(await answer(Code.FailedPrecondition, "something_new")).toEqual([503, "unavailable", "Something went wrong on our side. Try again in a minute."]);
    expect(world.logs.at(-1)).toMatchObject({ outcome: "error", error_code: "something_new" });
  });
});

describe("POST /api/app/auth/google", () => {
  const body = { id_token: "header.payload.signature", nonce: "0123456789abcdef0123", accept_agreement: true, install_id: INSTALL };

  it("passes the ID token and nonce to identity and says whether the account is new", async () => {
    world.fakes["IdentityService/CurrentAgreementVersion"] = () => ({ version: 4 });
    world.fakes["IdentityService/SignInWithGoogleIdToken"] = () => ({ session: SESSION, newAccount: true });
    expect((await postJson(google, "/auth/google", body, PHONE)).body).toEqual({ ...ANSWER, new_account: true });
    expect(world.callsTo("IdentityService/SignInWithGoogleIdToken")[0]!.message).toMatchObject({
      idToken: body.id_token,
      nonce: body.nonce,
      agreementVersion: 4,
      userAgent: PHONE["user-agent"],
      deviceHash: createHash("sha256").update(INSTALL).digest("hex"),
    });
    await postJson(google, "/auth/google", { ...body, accept_agreement: false });
    expect(world.callsTo("IdentityService/SignInWithGoogleIdToken")[1]!.message.agreementVersion).toBe(0);
  });

  it("tells an account from outside a university apart from a sign-in that didn't work", async () => {
    world.fakes["IdentityService/CurrentAgreementVersion"] = () => ({ version: 4 });
    const answer = async (code: Code, reason: string) => {
      world.fakes["IdentityService/SignInWithGoogleIdToken"] = () => {
        throw refusal(code, reason);
      };
      const r = await postJson(google, "/auth/google", body);
      return [r.status, error(r).reason, error(r).message];
    };
    expect(await answer(Code.PermissionDenied, "google_domain")).toEqual([403, "google_domain", "Use your university Google account."]);
    expect(await answer(Code.Unauthenticated, "google_token_invalid")).toEqual([401, "google_token_invalid", "Google sign-in didn't finish. Try again, or use your email and password."]);
    expect(await answer(Code.Unavailable, "google_unavailable")).toEqual([503, "google_unavailable", "Google sign-in isn't available right now. Use your email and password."]);
    // Identity's stub, until its Android sign-in is built.
    expect((await answer(Code.Unavailable, "not_implemented"))[1]).toBe("google_unavailable");
  });
});

describe("password reset", () => {
  it("answers the same for any address", async () => {
    world.fakes["IdentityService/RequestPasswordReset"] = () => ({});
    expect(await postJson(resetRequest, "/auth/reset/request", { email: EMAIL, integrity_token: "pi1:x" })).toMatchObject({ status: 200, body: {} });
    expect(world.callsTo("IdentityService/RequestPasswordReset")[0]!.message).toMatchObject({ email: EMAIL, captchaToken: "pi1:x" });
  });

  it("sets the new password and signs in, or says what is wrong with it", async () => {
    world.fakes["IdentityService/ResetPassword"] = () => ({ session: SESSION });
    expect((await postJson(resetConfirm, "/auth/reset/confirm", { token: "t".repeat(43), new_password: PASSWORD })).body).toEqual(ANSWER);
    expect(error(await postJson(resetConfirm, "/auth/reset/confirm", { token: "t", new_password: "short" })).values).toEqual(["new_password"]);
    world.fakes["IdentityService/ResetPassword"] = () => {
      throw refusal(Code.FailedPrecondition, "reset_link_expired");
    };
    const expired = await postJson(resetConfirm, "/auth/reset/confirm", { token: "t", new_password: PASSWORD });
    expect([expired.status, error(expired).reason]).toEqual([412, "reset_link_expired"]);
  });
});

describe("keeping and ending a session", () => {
  it("refreshes, and tells an ended session from an outage", async () => {
    world.fakes["IdentityService/Refresh"] = () => ({ session: SESSION });
    expect((await postJson(refresh, "/auth/refresh", { refresh_token: "first" })).body).toEqual(ANSWER);
    world.fakes["IdentityService/Refresh"] = () => {
      throw refusal(Code.Unauthenticated, "refresh_token_reused");
    };
    const ended = await postJson(refresh, "/auth/refresh", { refresh_token: "second" });
    expect([ended.status, error(ended).reason]).toEqual([401, "session_ended"]);
    world.fakes["IdentityService/Refresh"] = () => {
      throw refusal(Code.Unavailable, "");
    };
    const down = await postJson(refresh, "/auth/refresh", { refresh_token: "third" });
    expect([down.status, error(down).reason]).toEqual([503, "unavailable"]);
  });

  it("signs this device out with its token, and needs one", async () => {
    world.fakes["IdentityService/SignOut"] = () => ({});
    const authorization = `Bearer ${await world.token()}`;
    expect(await postJson(signout, "/auth/signout", "", { authorization })).toMatchObject({ status: 200, body: {} });
    const [call] = world.callsTo("IdentityService/SignOut");
    expect([call!.message.scope, call!.headers.get("authorization")]).toEqual([SignOutScope.LOCAL, authorization]);
    const none = await postJson(signout, "/auth/signout", "", { cookie: `skl-at=${await world.token()}` });
    expect([none.status, error(none).reason]).toEqual([401, "token_invalid"]);
    // Already ended by identity: signed out is what the person asked for.
    world.fakes["IdentityService/SignOut"] = () => {
      throw refusal(Code.Unauthenticated, "user_token_invalid");
    };
    expect((await postJson(signout, "/auth/signout", "", { authorization })).status).toBe(200);
  });
});

describe("how long a sign-in may take", () => {
  const body = { email: EMAIL, password: PASSWORD, install_id: INSTALL };
  const waited = (method: string) => Number(world.callsTo(method)[0]!.headers.get("connect-timeout-ms"));
  afterEach(() => vi.unstubAllEnvs());

  // Identity sends the new-device email before it answers, so 2 seconds called sign-ins that worked a failure.
  it("leaves identity time for its email", async () => {
    world.fakes["IdentityService/SigninStatus"] = () => ({ retryAfterSeconds: 0 });
    world.fakes["IdentityService/SignInPassword"] = async () => ({ session: { ...SESSION, accessToken: await world.token() } });
    expect((await postJson(password, "/auth/password", body)).status).toBe(200);
    expect(waited("IdentityService/SignInPassword")).toBeGreaterThan(9_000);
    expect(waited("IdentityService/SignInPassword")).toBeLessThanOrEqual(10_000);
  });

  it("waits for a preview to wake, and wakes it before a refresh", async () => {
    vi.stubEnv("SKILIENT_ENV", "preview");
    world.fakes["IdentityService/SigninStatus"] = () => ({ retryAfterSeconds: 0 });
    world.fakes["IdentityService/SignInPassword"] = async () => ({ session: { ...SESSION, accessToken: await world.token() } });
    world.fakes["IdentityService/CurrentAgreementVersion"] = () => ({ version: 1 });
    world.fakes["IdentityService/Refresh"] = async () => ({ session: { ...SESSION, accessToken: await world.token() } });
    expect((await postJson(password, "/auth/password", body)).status).toBe(200);
    expect(waited("IdentityService/SignInPassword")).toBeGreaterThan(79_000);
    expect((await postJson(refresh, "/auth/refresh", { refresh_token: "asleep" })).status).toBe(200);
    expect(waited("IdentityService/CurrentAgreementVersion")).toBeGreaterThan(79_000);
    expect(world.calls.map((c) => c.method).slice(-2)).toEqual(["IdentityService/CurrentAgreementVersion", "IdentityService/Refresh"]);
  });
});
