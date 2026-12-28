/**
 * What the Android app's sign-in refuses, on both transports, and that a refusal leaves nothing behind: Google ID
 * tokens that aren't for this app and this attempt, accounts the gates keep out, and Play Integrity tokens made for
 * something else. Which claims are checked is in test/unit/{google-id-token,play-integrity}.test.ts.
 */
import { randomUUID } from "node:crypto";
import { Code, ConnectError } from "@connectrpc/connect";
import { AccountRole, IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, expect, it } from "vitest";
import { appWorld, DOMAIN, mailsTo, PERSONAL, refusedWith, UNI } from "../app-sign-in";
import { createUser, DEVICE, IP } from "../contract/world";
import type { IdTokenOptions } from "../fake-google";

const PASSWORD = "Contract-Passw0rd-1";
const app = appWorld();
afterAll(app.stop);

describeTransports(
  ["identity"],
  (env) => {
    const id = (as?: string) => env().client(IdentityService, as);
    const t = () => env().transport;
    const sql = () => app.world().sql;
    const send = (idToken: string, nonce: string, as?: string) =>
      id(as).signInWithGoogleIdToken({ idToken, nonce, deviceHash: DEVICE, ipHash: IP, userAgent: "app", agreementVersion: 0 }, env().call());
    const google = async (claims: Record<string, unknown>, options?: IdTokenOptions) => {
      const nonce = randomUUID();
      return send(await app.google().idToken(claims, nonce, options), nonce);
    };
    const accounts = (email: string) => sql()`select 1 from identity.users where email = ${email}`.then((r) => r.length);
    const sessions = (email: string) => sql()`select 1 from identity.sessions s join identity.users u on u.id = s.user_id where u.email = ${email}`.then((r) => r.length);

    it("a Google token that isn't for this app and this attempt makes no account", async () => {
      const email = `bad-${t()}@${DOMAIN}`;
      const who = { sub: `bad-${t()}`, email };
      const invalid: IdTokenOptions[] = [{ nonceClaim: null }, { nonceClaim: "0".repeat(64) }, { expires: "-1s" }, { audience: "other.apps.test" }, { issuer: "https://evil.test" }, { key: "other" }];
      for (const options of invalid) await expect(google(who, options)).rejects.toSatisfy(refusedWith("google_token_invalid"));
      await expect(google({ ...who, email_verified: false })).rejects.toSatisfy(refusedWith("google_email_unverified"));
      expect(await accounts(email)).toBe(0);
    });

    it("the same token and nonce sign in once, even from a new request", async () => {
      const email = `replay-${t()}@${DOMAIN}`;
      const nonce = randomUUID();
      const token = await app.google().idToken({ sub: `replay-${t()}`, email }, nonce);
      await send(token, nonce);
      await expect(send(token, nonce)).rejects.toSatisfy(refusedWith("google_token_invalid"));
      await expect(send(token, randomUUID())).rejects.toSatisfy(refusedWith("google_token_invalid"));
      expect(await sessions(email)).toBe(1);

      // Two at once: one wins.
      const both = randomUUID();
      const second = await app.google().idToken({ sub: `replay-${t()}`, email }, both);
      const results = await Promise.allSettled([send(second, both), send(second, both)]);
      expect(results.map((r) => r.status).sort()).toEqual(["fulfilled", "rejected"]);
      expect(await sessions(email)).toBe(2);
    });

    it("the web flow's account rules hold: other domains, banned accounts, a domain that left, a second Google account", async () => {
      await expect(google({ sub: `p-${t()}`, email: `x-${t()}@${PERSONAL}` })).rejects.toSatisfy(refusedWith("google_domain"));
      await expect(google({ sub: `n-${t()}`, email: `x-${t()}@nowhere.test` })).rejects.toSatisfy(refusedWith("google_domain"));
      expect(await accounts(`x-${t()}@${PERSONAL}`)).toBe(0);

      const banned = `banned-${t()}@${DOMAIN}`;
      const uid = await createUser(sql(), banned, PASSWORD);
      await sql()`update identity.users set banned_until = now() + interval '1 day' where id = ${uid}`;
      await expect(google({ sub: `b-${t()}`, email: banned })).rejects.toSatisfy(refusedWith("account_banned"));
      expect(await sql()`select 1 from identity.identities where user_id = ${uid}`).toHaveLength(0);

      const left = `left-${t()}@left-uni.test`;
      const gone = await createUser(sql(), left, PASSWORD);
      await sql()`insert into identity.profile_facts (user_id, has_profile, role, university_id, onboarding_complete, onboarding_step) values (${gone}, true, 'student', ${UNI}, true, 6)`;
      await expect(google({ sub: `l-${t()}`, email: left })).rejects.toSatisfy(refusedWith("google_domain"));
      expect([await sessions(banned), await sessions(left)]).toEqual([0, 0]);

      const email = `two-${t()}@${DOMAIN}`;
      await google({ sub: `two-${t()}-1`, email });
      await expect(google({ sub: `two-${t()}-2`, email })).rejects.toSatisfy(refusedWith("google_already_linked"));
    });

    it("only web may call it, and bad input never reaches Google's keys", async () => {
      const nonce = randomUUID();
      const token = await app.google().idToken({ sub: `c-${t()}`, email: `c-${t()}@${DOMAIN}` }, nonce);
      await expect(send(token, nonce, "people")).rejects.toSatisfy((e) => ConnectError.from(e).code === Code.PermissionDenied);
      await expect(send(token, "")).rejects.toSatisfy(refusedWith("invalid_input"));
      await expect(send("", nonce)).rejects.toSatisfy(refusedWith("invalid_input"));
      await expect(send("x".repeat(4097), nonce)).rejects.toSatisfy(refusedWith("invalid_input"));
      expect(await accounts(`c-${t()}@${DOMAIN}`)).toBe(0);
    });

    it("a Play Integrity token made for another person or action does nothing", async () => {
      const email = `pi-${t()}@${DOMAIN}`;
      const { integrityToken } = app.google();
      const signUp = (captchaToken: string) =>
        id().signUp({ email, password: PASSWORD, role: AccountRole.STUDENT, fullName: "", agreementVersion: 1, universityId: "", captchaToken }, env().call());
      await expect(signUp("")).rejects.toSatisfy(refusedWith("captcha_required"));
      await expect(signUp(integrityToken(`other-${t()}@${DOMAIN}`, "sign_up"))).rejects.toSatisfy(refusedWith("captcha_invalid"));
      await expect(signUp(integrityToken(email, "email_code"))).rejects.toSatisfy(refusedWith("captcha_invalid"));
      const used = integrityToken(email, "sign_up", (p) => (p.deviceIntegrity = {}));
      await expect(signUp(used)).rejects.toSatisfy(refusedWith("captcha_invalid"));
      expect(await accounts(email)).toBe(0);

      const uid = await createUser(sql(), email, PASSWORD);
      await expect(id().requestEmailCode({ email, captchaToken: integrityToken(email, "sign_up") }, env().call())).rejects.toSatisfy(refusedWith("captcha_invalid"));
      await expect(id().requestPasswordReset({ email, captchaToken: integrityToken(email, "sign_in") }, env().call())).rejects.toSatisfy(refusedWith("captcha_invalid"));
      expect(await sql()`select 1 from identity.email_codes where user_id = ${uid}`).toHaveLength(0);
      expect([mailsTo(email, "signin_code"), mailsTo(email, "password_reset")]).toEqual([[], []]);
      // A reset without a token is asked for as before: web sends none.
      await id().requestPasswordReset({ email, captchaToken: "" }, env().call());
      await expect.poll(() => mailsTo(email, "password_reset").length).toBe(1);
    });
  },
  app.options,
);
