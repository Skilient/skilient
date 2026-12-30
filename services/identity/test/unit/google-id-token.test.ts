/** Which Google ID tokens the Android app may sign in with (docs/mobile/plan.md §4). */
import { refusalReason } from "@skilient/platform";
import { SignJWT, UnsecuredJWT } from "jose";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { googleIdTokenVerifier } from "../../src/store/google";
import { APP_CLIENT_ID, sha256, startFakeGoogle, type FakeGoogle, type IdTokenOptions } from "../fake-google";

const NONCE = "a-one-time-value-from-the-app";
const PERSON = { sub: "sub-1", email: "Person@Contract-Uni.test", name: " A Person " };

describe("Google ID tokens from the app", () => {
  let google: FakeGoogle;
  let check: ReturnType<typeof googleIdTokenVerifier>;
  beforeAll(async () => {
    google = await startFakeGoogle();
    check = googleIdTokenVerifier({ clientId: APP_CLIENT_ID, jwksUrl: google.jwksUrl, issuer: "https://accounts.google.com" });
  });
  afterAll(() => google.close());

  const refusal = (idToken: string, nonce = NONCE) => check({ idToken, nonce }).then(() => "accepted", refusalReason);
  const token = (options?: IdTokenOptions, claims: Record<string, unknown> = {}) => google.idToken({ ...PERSON, ...claims }, NONCE, options);

  it("accepts a token that carries the hash of the app's nonce", async () => {
    expect(await check({ idToken: await token(), nonce: NONCE })).toEqual({
      profile: { sub: "sub-1", email: "person@contract-uni.test", name: "A Person" },
      nonceHash: sha256(NONCE),
    });
    // Google documents both spellings of its issuer.
    expect(await refusal(await token({ issuer: "accounts.google.com" }))).toBe("accepted");
  });

  it("refuses a token with no nonce, another nonce, or the nonce unhashed", async () => {
    expect(await refusal(await token({ nonceClaim: null }))).toBe("google_token_invalid");
    expect(await refusal(await token(), "another-one-time-value")).toBe("google_token_invalid");
    expect(await refusal(await token({ nonceClaim: NONCE }))).toBe("google_token_invalid");
    expect(await refusal(await token({ nonceClaim: sha256(NONCE).toUpperCase() }))).toBe("google_token_invalid");
  });

  it("refuses an expired token, another audience, another issuer and another key", async () => {
    expect(await refusal(await token({ expires: "-1s" }))).toBe("google_token_invalid");
    expect(await refusal(await token({ audience: "someone-else.apps.test" }))).toBe("google_token_invalid");
    expect(await refusal(await token({ issuer: "https://accounts.evil.test" }))).toBe("google_token_invalid");
    expect(await refusal(await token({ key: "other" }))).toBe("google_token_invalid");
  });

  it("refuses a token that isn't signed with RS256, and one that isn't a token", async () => {
    const claims = { ...PERSON, email_verified: true, nonce: sha256(NONCE) };
    const hs = await new SignJWT(claims)
      .setProtectedHeader({ alg: "HS256", kid: "g1" })
      .setIssuer("https://accounts.google.com")
      .setAudience(APP_CLIENT_ID)
      .setExpirationTime("5m")
      .sign(new TextEncoder().encode(APP_CLIENT_ID.padEnd(32, "x")));
    expect(await refusal(hs)).toBe("google_token_invalid");
    expect(await refusal(new UnsecuredJWT(claims).setIssuer("https://accounts.google.com").setAudience(APP_CLIENT_ID).setExpirationTime("5m").encode())).toBe("google_token_invalid");
    expect(await refusal("not.a.token")).toBe("google_token_invalid");
  });

  it("refuses an address Google hasn't verified", async () => {
    expect(await refusal(await token({}, { email_verified: false }))).toBe("google_email_unverified");
    expect(await refusal(await token({}, { email_verified: "true" }))).toBe("google_email_unverified");
    expect(await refusal(await token({}, { email: undefined }))).toBe("google_email_unverified");
  });
});
