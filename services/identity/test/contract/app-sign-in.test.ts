/**
 * How the Android app signs in, on both transports: Google by ID token, with the account rules of the web flow,
 * and Play Integrity tokens where web sends a captcha token. Google is a local fake. What each refuses is in
 * test/refusal/app-sign-in.test.ts.
 */
import { randomUUID } from "node:crypto";
import { AccountRole, IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { describeTransports } from "@skilient/testing";
import { decodeJwt } from "jose";
import { afterAll, expect, it } from "vitest";
import { appWorld, DOMAIN, mailsTo, refusedWith, UNI } from "../app-sign-in";
import { createUser, DEVICE, IP } from "./world";

const PASSWORD = "Contract-Passw0rd-1";
const app = appWorld();
afterAll(app.stop);

describeTransports(
  ["identity"],
  (env) => {
    const id = () => env().client(IdentityService);
    const t = () => env().transport;
    const sql = () => app.world().sql;
    const google = async (claims: { sub: string; email: string; name?: string }, extra: Partial<{ deviceHash: string; agreementVersion: number }> = {}) => {
      const nonce = randomUUID();
      return id().signInWithGoogleIdToken(
        { idToken: await app.google().idToken(claims, nonce), nonce, deviceHash: DEVICE, ipHash: IP, userAgent: "Skilient Android 1.0 (Pixel)", agreementVersion: 0, ...extra },
        env().call(),
      );
    };

    it("Google: a university account signs up as a student, then signs in by its Google id", async () => {
      const email = `g-${t()}@${DOMAIN}`;
      const sub = `sub-${t()}-1`;
      const first = await google({ sub, email, name: "Google Person" }, { agreementVersion: 1 });
      expect(first.newAccount).toBe(true);
      const [user] = await sql()<{ id: string; role: string; confirmed: boolean }[]>`
        select id, role, email_confirmed_at is not null as confirmed from identity.users where email = ${email}`;
      expect([user?.role, user?.confirmed]).toEqual(["student", true]);
      expect(await sql()`select provider, user_id from identity.identities where provider_user_id = ${sub}`).toEqual([{ provider: "google", user_id: user!.id }]);
      expect(decodeJwt(first.session!.accessToken)).toMatchObject({ sub: user!.id, gate: { has_profile: true, agreement_accepted: true, email_allowed: true, role: "student" } });

      const again = await google({ sub, email: `renamed-${t()}@${DOMAIN}` });
      expect(again.newAccount).toBe(false);
      expect(decodeJwt(again.session!.accessToken).sub).toBe(user!.id);
      const refreshed = await id().refresh({ refreshToken: again.session!.refreshToken }, env().call());
      expect(refreshed.session?.accessToken).toBeTruthy();
    });

    it("Google: links the account with that verified address, and emails about a new device", async () => {
      const email = `pw-then-g-${t()}@${DOMAIN}`;
      const uid = await createUser(sql(), email, PASSWORD);
      await sql()`insert into identity.profile_facts (user_id, has_profile, role, university_id, onboarding_complete, onboarding_step) values (${uid}, true, 'student', ${UNI}, true, 6)`;
      const linked = await google({ sub: `sub-${t()}-2`, email });
      expect([linked.newAccount, decodeJwt(linked.session!.accessToken).sub]).toEqual([false, uid]);
      expect(mailsTo(email, "new_device")).toHaveLength(0);
      await google({ sub: `sub-${t()}-2`, email }, { deviceHash: "e".repeat(64) });
      expect(mailsTo(email, "new_device")).toHaveLength(1);
      const [event] = await sql()<{ meta: Record<string, unknown> }[]>`select meta from identity.security_events where user_id = ${uid} and kind = 'sign_in' order by created_at desc limit 1`;
      expect(event?.meta).toMatchObject({ method: "google", new_device: true });
    });

    it("Google: the web flow is off with no client secret, while the app's works", async () => {
      await expect(
        id().signInWithGoogle(
          { code: "code", codeVerifier: "v".repeat(43), redirectUri: "http://127.0.0.1:3000/auth/callback", deviceHash: DEVICE, ipHash: IP, userAgent: "web", agreementVersion: 0 },
          env().call(),
        ),
      ).rejects.toSatisfy(refusedWith("google_unavailable"));
    });

    it("Play Integrity stands in for the captcha on sign-up, an email code, a throttled sign-in and a reset", async () => {
      const email = `pi-${t()}@${DOMAIN}`;
      const token = (action: Parameters<ReturnType<typeof app.google>["integrityToken"]>[1]) => app.google().integrityToken(email, action);
      const signedUp = await id().signUp(
        // The address is compared trimmed and in lower case, as the app hashes it.
        { email: ` ${email.toUpperCase()} `, password: PASSWORD, role: AccountRole.STUDENT, fullName: "App Person", agreementVersion: 1, universityId: "", captchaToken: token("sign_up") },
        env().call(),
      );
      expect(signedUp.verificationSent).toBe(true);
      await id().requestEmailCode({ email, captchaToken: token("email_code"), verify: true }, env().call());
      expect(mailsTo(email, "signup_code")).toHaveLength(2);
      await sql()`update identity.users set email_confirmed_at = now() where id = ${signedUp.userId}`;

      const signIn = (password: string, captchaToken: string) =>
        id().signInPassword({ email, password, deviceHash: DEVICE, ipHash: `${t() === "memory" ? "a" : "b"}`.repeat(64), userAgent: "app", captchaToken }, env().call());
      for (let i = 0; i < 3; i++) await expect(signIn("wrong-password", "")).rejects.toSatisfy(refusedWith("invalid_credentials"));
      await expect(signIn(PASSWORD, "")).rejects.toSatisfy(refusedWith("captcha_required"));
      expect((await signIn(PASSWORD, token("sign_in"))).session?.accessToken).toBeTruthy();

      await id().requestPasswordReset({ email, captchaToken: token("password_reset") }, env().call());
      await expect.poll(() => mailsTo(email, "password_reset").length).toBe(1);
    });

    it("takes a Play Integrity token longer than a Turnstile one", async () => {
      // Google doesn't know this one, so it is refused as a bad token and not as bad input.
      const ask = (captchaToken: string) => id().requestEmailCode({ email: `long-${t()}@${DOMAIN}`, captchaToken }, env().call());
      await expect(ask(`pi1:${"x".repeat(8000)}`)).rejects.toSatisfy(refusedWith("captcha_invalid"));
      await expect(ask("x".repeat(4097))).rejects.toSatisfy(refusedWith("invalid_input"));
    });
  },
  app.options,
);
