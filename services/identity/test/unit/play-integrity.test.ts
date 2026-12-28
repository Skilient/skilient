/** Play Integrity: the `pi1:` tokens the Android app sends where web sends a Turnstile token. */
import { createHash } from "node:crypto";
import { createLogger, refusalReason, type Logger } from "@skilient/platform";
import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from "vitest";
import { CaptchaToken, checkIntegrityToken, requireHumanCheck } from "../../src/captcha";
import { integrityHash, MAX_INTEGRITY_TOKEN, parsePlayIntegrityConfig, playIntegrityCheck, type PlayIntegrityCheck } from "../../src/domain/play-integrity";
import { PACKAGE, startFakeGoogle, type FakeGoogle } from "../fake-google";

const EMAIL = "person@contract-uni.test";
const DECODE = `/v1/${PACKAGE}:decodeIntegrityToken`;

describe("Play Integrity", () => {
  let google: FakeGoogle;
  let logger: Logger;
  let check: PlayIntegrityCheck;
  let now = 0;
  const lines: Record<string, unknown>[] = [];
  const outcome = (token: string, email = EMAIL) => check({ token, email, action: "sign_up" }).then(() => "accepted", refusalReason);
  const lastProblem = () => lines.at(-1)?.["error_code"];

  beforeAll(async () => {
    google = await startFakeGoogle();
    logger = createLogger({ write: (l) => lines.push(JSON.parse(l) as Record<string, unknown>) });
    const config = await parsePlayIntegrityConfig(google.integritySecret);
    check = playIntegrityCheck(config!, { logger, apiUrl: google.url, tokenUrl: google.tokenUrl, now: () => Date.now() + now });
  });
  afterEach(() => {
    now = 0;
    vi.unstubAllGlobals();
  });
  afterAll(() => google.close());

  it("binds a token to the email and action as docs/mobile/gateway.md says", () => {
    expect(integrityHash("  Person@Contract-Uni.TEST ", "sign_up")).toBe(createHash("sha256").update("person@contract-uni.test:sign_up").digest("hex"));
  });

  it("accepts a recognised app on a trusted device, once, and keeps the access token", async () => {
    const token = google.integrityToken(EMAIL, "sign_up");
    expect(await outcome(token)).toBe("accepted");
    expect(await outcome(token)).toBe("captcha_invalid"); // Google clears a token's verdicts when it is decoded again
    expect(await outcome(google.integrityToken(EMAIL, "sign_up"))).toBe("accepted");
    expect(google.hits["/token"]).toBe(1);
    now = 56 * 60_000; // its hour is nearly over: a new one
    await outcome(google.integrityToken(EMAIL, "sign_up"));
    expect(google.hits["/token"]).toBe(2);
  });

  it("refuses a token made for another email, action, package or time", async () => {
    expect(await outcome(google.integrityToken("someone@contract-uni.test", "sign_up"))).toBe("captcha_invalid");
    expect(lastProblem()).toBe("other_request");
    expect(await outcome(google.integrityToken(EMAIL, "password_reset"))).toBe("captcha_invalid");
    expect(lastProblem()).toBe("other_request");
    expect(await outcome(google.integrityToken(EMAIL, "sign_up", (p) => (p.requestDetails.requestPackageName = "com.other.app")))).toBe("captcha_invalid");
    expect(lastProblem()).toBe("other_package");
    for (const minutes of [-11, 11]) {
      expect(await outcome(google.integrityToken(EMAIL, "sign_up", (p) => (p.requestDetails.timestampMillis = String(Date.now() + minutes * 60_000))))).toBe("captcha_invalid");
      expect(lastProblem()).toBe("not_recent");
    }
  });

  it("refuses an app Play doesn't recognise and a device that fails integrity", async () => {
    for (const verdict of ["UNRECOGNIZED_VERSION", "UNEVALUATED"]) {
      expect(await outcome(google.integrityToken(EMAIL, "sign_up", (p) => (p.appIntegrity.appRecognitionVerdict = verdict)))).toBe("captcha_invalid");
      expect(lastProblem()).toBe("app_not_recognised");
    }
    expect(await outcome(google.integrityToken(EMAIL, "sign_up", (p) => (p.appIntegrity.packageName = "com.other.app")))).toBe("captcha_invalid");
    for (const labels of [undefined, [], ["MEETS_BASIC_INTEGRITY"], ["MEETS_VIRTUAL_INTEGRITY"]]) {
      expect(await outcome(google.integrityToken(EMAIL, "sign_up", (p) => (p.deviceIntegrity.deviceRecognitionVerdict = labels)))).toBe("captcha_invalid");
      expect(lastProblem()).toBe("device_not_trusted");
    }
  });

  it("refuses what Google can't decode, and doesn't ask about an empty or oversized token", async () => {
    expect(await outcome("pi1:made-up")).toBe("captcha_invalid");
    const asked = google.hits[DECODE];
    expect(await outcome("pi1:")).toBe("captcha_invalid");
    expect(await outcome(`pi1:${"x".repeat(MAX_INTEGRITY_TOKEN)}`)).toBe("captcha_invalid");
    expect(google.hits[DECODE]).toBe(asked);
  });

  it("is unavailable, not passed, when Google fails; no log line holds the email or the token", async () => {
    for (const status of [401, 403, 429, 500]) {
      google.failDecode(status);
      expect(await outcome(google.integrityToken(EMAIL, "sign_up"))).toBe("captcha_unavailable");
      expect(lastProblem()).toBe(`decode_${status}`);
    }
    const config = (await parsePlayIntegrityConfig(google.integritySecret))!;
    const down = playIntegrityCheck(config, { logger, fetch: () => Promise.reject(new TypeError("fetch failed")) });
    await expect(down({ token: "pi1:x", email: EMAIL, action: "sign_up" })).rejects.toSatisfy((e) => refusalReason(e) === "captcha_unavailable");
    const refused = playIntegrityCheck({ ...config, clientEmail: "other@skilient-test.iam.gserviceaccount.com" }, { logger, apiUrl: google.url, tokenUrl: google.tokenUrl });
    await expect(refused({ token: google.integrityToken(EMAIL, "sign_up"), email: EMAIL, action: "sign_up" })).rejects.toSatisfy((e) => refusalReason(e) === "captcha_unavailable");
    expect(lastProblem()).toBe("token_400");
    expect(JSON.stringify(lines)).not.toMatch(/contract-uni|integrity-\d/);
  });

  it("calls only Google's two hosts by default", async () => {
    const hosts: string[] = [];
    const config = (await parsePlayIntegrityConfig(google.integritySecret))!;
    const real = playIntegrityCheck(config, {
      logger,
      fetch: async (url) => {
        hosts.push(String(url));
        return Response.json({ access_token: "a", expires_in: 3599 });
      },
    });
    await real({ token: "pi1:x", email: EMAIL, action: "sign_up" }).catch(() => undefined);
    expect(hosts).toEqual(["https://oauth2.googleapis.com/token", `https://playintegrity.googleapis.com/v1/${PACKAGE}:decodeIntegrityToken`]);
  });

  it("takes only a whole secret; a placeholder or a broken key means not configured", async () => {
    const good = JSON.parse(google.integritySecret) as { package_name: string; service_account: Record<string, string> };
    expect((await parsePlayIntegrityConfig(google.integritySecret))?.packageName).toBe(PACKAGE);
    const bad = [
      "",
      "placeholder",
      "{}",
      JSON.stringify({ ...good, package_name: "not a package" }),
      JSON.stringify({ package_name: PACKAGE }),
      JSON.stringify({ ...good, service_account: { ...good.service_account, client_email: "placeholder" } }),
      JSON.stringify({ ...good, service_account: { ...good.service_account, private_key: "placeholder" } }),
    ];
    for (const secret of bad) expect(await parsePlayIntegrityConfig(secret)).toBeNull();
  });

  it("allows long tokens only with the app's prefix", () => {
    const ok = (t: string) => CaptchaToken.safeParse(t).success;
    expect([ok(""), ok("x".repeat(4096)), ok("x".repeat(4097))]).toEqual([true, true, false]);
    expect([ok(`pi1:${"x".repeat(8000)}`), ok(`pi1:${"x".repeat(MAX_INTEGRITY_TOKEN)}`)]).toEqual([true, false]);
  });

  it("sends every other token, and every token while it isn't configured, to Turnstile", async () => {
    const asked: string[] = [];
    vi.stubGlobal("fetch", async (url: string, init: { body: URLSearchParams }) => {
      asked.push(`${new URL(url).host} ${init.body.get("response")}`);
      return Response.json({ success: init.body.get("response") === "human" });
    });
    const never: PlayIntegrityCheck = () => Promise.reject(new Error("not for this token"));
    const run = (token: string, playIntegrity?: PlayIntegrityCheck, turnstileSecret: string | undefined = "turnstile") =>
      requireHumanCheck({ playIntegrity, turnstileSecret }, { token, email: EMAIL, action: "sign_up" }).then(() => "accepted", refusalReason);
    expect(await run("human", never)).toBe("accepted");
    expect(await run("robot", never)).toBe("captcha_invalid");
    expect(await run("", never)).toBe("captcha_required");
    expect(await run("pi1:token")).toBe("captcha_invalid");
    expect(asked).toEqual(["challenges.cloudflare.com human", "challenges.cloudflare.com robot", "challenges.cloudflare.com pi1:token"]);
    // A configured check answers for the app's tokens alone.
    expect(await run("pi1:token", () => Promise.resolve())).toBe("accepted");
    expect(asked).toHaveLength(3);
    // The password reset asks for no token, so only the app's own is looked at.
    expect(await checkIntegrityToken({ playIntegrity: never }, { token: "", email: EMAIL, action: "password_reset" })).toBe(false);
    expect(await checkIntegrityToken({}, { token: "pi1:token", email: EMAIL, action: "password_reset" })).toBe(false);
  });
});
