/** The Firebase Cloud Messaging sender: what Google gets, what the phone opens, and what each refusal means. */
import { describe, expect, it } from "vitest";
import { fcmSender, fitMessage, parseFcmSecret } from "../../src/domain/fcm";
import { fakeFcm, fcmError, makePhone, type Phone } from "../fakes";

const TAG = "thread:99c00000-0000-4000-8000-000000000010";
const message = { title: "Amina Tariq", body: "See you at the lab at 5pm", url: "/chat/99c00000-0000-4000-8000-000000000010", tag: TAG };
const opts = { ttl: 86_400, collapseKey: "c99c0" };
const target = (p: Phone) => ({ fcm_token: p.token, p256dh: p.p256dh, auth: p.authB64 });

describe("app push through Firebase Cloud Messaging", () => {
  it("sends a data-only, high-priority message that only the phone can open", async () => {
    const phone = await makePhone("unit");
    const fcm = fakeFcm([phone]);
    expect(await fcm.send(target(phone), message, opts)).toEqual({ outcome: "sent" });
    expect(fcm.delivered).toEqual([{ token: phone.token, size: expect.any(Number) as number, android: { priority: "HIGH", ttl: "86400s", collapse_key: "c99c0" }, message }]);
  });

  it("keeps the access token for 55 minutes, and asks for another after a 401", async () => {
    const phone = await makePhone("token");
    const fcm = fakeFcm([phone]);
    let now = Date.now();
    const send = fcmSender(parseFcmSecret(fcm.secret)!, { fetch: fcm.impl, now: () => now });
    await send(target(phone), message, opts);
    now += 54 * 60_000;
    await send(target(phone), message, opts);
    expect(fcm.tokens).toHaveLength(1);
    now += 2 * 60_000;
    await send(target(phone), message, opts);
    expect(fcm.tokens).toHaveLength(2);

    const refusing = fakeFcm([phone], [fcmError(401)]);
    expect(await refusing.send(target(phone), message, opts)).toEqual({ outcome: "unavailable", code: "send_401" });
    expect(await refusing.send(target(phone), message, opts)).toEqual({ outcome: "sent" });
    expect(refusing.tokens).toHaveLength(2);
  });

  it("tells a phone that's gone from one that failed, and both from Google refusing notify itself", async () => {
    const phone = await makePhone("refused");
    const cases = [
      [fcmError(404, "UNREGISTERED"), { outcome: "unregistered" }],
      [fcmError(400, "INVALID_ARGUMENT"), { outcome: "failed", status: 400 }],
      [fcmError(403, "SENDER_ID_MISMATCH"), { outcome: "failed", status: 403 }],
      [fcmError(429, "QUOTA_EXCEEDED"), { outcome: "failed", status: 429 }],
      [fcmError(503, "UNAVAILABLE"), { outcome: "failed", status: 503 }],
      [{ status: 500 }, { outcome: "failed", status: 500 }],
      // The API isn't switched on, or the project in the key file isn't Firebase's.
      [fcmError(403), { outcome: "unavailable", code: "send_403" }],
      [fcmError(404), { outcome: "unavailable", code: "send_404" }],
    ] as const;
    const fcm = fakeFcm([phone], cases.map(([answer]) => answer));
    for (const [answer, expected] of cases) expect(await fcm.send(target(phone), message, opts), JSON.stringify(answer)).toEqual(expected);
    expect(fcm.delivered).toEqual([]);
  });

  it("without an answer or an access token nothing is blamed on the phone; keys that can't be used are the phone's", async () => {
    const phone = await makePhone("down");
    const fcm = fakeFcm([phone]);
    const config = parseFcmSecret(fcm.secret)!;
    const down = fcmSender(config, { fetch: () => Promise.reject(new TypeError("fetch failed")) });
    expect(await down(target(phone), message, opts)).toEqual({ outcome: "unavailable", code: "no_answer" });
    const revoked = fcmSender(config, { fetch: async () => new Response('{"error":"invalid_grant"}', { status: 400 }) });
    expect(await revoked(target(phone), message, opts)).toEqual({ outcome: "unavailable", code: "token_400" });
    expect(await fcm.send({ ...target(phone), p256dh: "B" + "A".repeat(86) }, message, opts)).toEqual({ outcome: "failed", status: 0 });
  });

  it("any push fits FCM's 4,096 bytes: long text is cut between whole characters", async () => {
    const phone = await makePhone("long");
    const fcm = fakeFcm([phone]);
    // Letters with their vowel marks, a family that is one emoji of five code points, and what JSON escapes.
    const pieces = ["السَّلامُ عَلَيْكُم، کَیا حال ہَے؟ ", "👨‍👩‍👧 ", '"\n\\'];
    const long = pieces.join("").repeat(200);
    const whole = new Set([...new Intl.Segmenter("ur", { granularity: "grapheme" }).segment(long)].map((s) => s.segment));
    // Every starting point puts the cut somewhere else.
    for (let pad = 0; pad < 12; pad++) {
      const body = "x".repeat(pad) + long;
      expect(await fcm.send(target(phone), { ...message, body }, opts)).toEqual({ outcome: "sent" });
      const got = fcm.delivered.at(-1)!;
      expect(got.size).toBeLessThanOrEqual(4096);
      expect(got.size).toBeGreaterThan(3900);
      expect(got.message).toMatchObject({ title: message.title, url: message.url, tag: TAG });
      expect(got.message.body.endsWith("…")).toBe(true);
      const kept = got.message.body.slice(0, -1);
      expect(body.startsWith(kept)).toBe(true);
      for (const { segment } of new Intl.Segmenter("ur", { granularity: "grapheme" }).segment(kept.slice(pad))) expect(whole.has(segment), JSON.stringify(segment)).toBe(true);
    }
  });

  it("a long title is cut too, and what fits is left as it is", () => {
    const urdu = "روبوٹکس کی رات ".repeat(100);
    const fitted = fitMessage({ ...message, title: urdu, body: urdu });
    expect(Buffer.byteLength(JSON.stringify(fitted))).toBeLessThanOrEqual(2897);
    expect(Buffer.byteLength(fitted.title)).toBeLessThanOrEqual(600);
    expect(fitted.body.length).toBeGreaterThan(fitted.title.length);
    expect(fitMessage(message)).toEqual(message);
    expect(fitMessage({ ...message, body: "" })).toEqual({ ...message, body: "" });
  });

  it("the Key Vault secret is Google's key file; anything else means app push is off", () => {
    const { secret } = fakeFcm([]);
    expect(parseFcmSecret(secret)).toMatchObject({ projectId: "skilient-test", clientEmail: "push@skilient-test.iam.gserviceaccount.com", keyId: "sa1" });
    const file = JSON.parse(secret) as Record<string, unknown>;
    const bad = [
      null,
      "",
      "placeholder",
      "{}",
      JSON.stringify({ ...file, type: "authorized_user" }),
      JSON.stringify({ ...file, project_id: "../other" }),
      JSON.stringify({ ...file, private_key: "-----BEGIN PRIVATE KEY-----\nnope\n-----END PRIVATE KEY-----\n" }),
      JSON.stringify({ ...file, client_email: undefined }),
    ];
    for (const value of bad) expect(parseFcmSecret(value), String(value).slice(0, 40)).toBeNull();
  });
});
