import { describe, expect, it } from "vitest";
import { refusalReason, requireCaptcha } from "../src";

describe("requireCaptcha (Turnstile)", () => {
  const reason = (p: Promise<unknown>) => p.then(() => null, (e) => refusalReason(e));

  it("skips outside production when no secret is set; refuses in production", async () => {
    const prev = process.env["SKILIENT_ENV"];
    try {
      delete process.env["SKILIENT_ENV"];
      await expect(requireCaptcha(undefined, "")).resolves.toBeUndefined();
      process.env["SKILIENT_ENV"] = "production";
      expect(await reason(requireCaptcha(undefined, "tok"))).toBe("captcha_unavailable");
    } finally {
      if (prev === undefined) delete process.env["SKILIENT_ENV"];
      else process.env["SKILIENT_ENV"] = prev;
    }
  });

  it("verifies tokens against siteverify and maps missing, invalid and unavailable responses", async () => {
    expect(await reason(requireCaptcha("secret", ""))).toBe("captcha_required");
    const okFetch = (async () => new Response(JSON.stringify({ success: true }), { status: 200 })) as unknown as typeof fetch;
    await expect(requireCaptcha("secret", "good-tok", null, okFetch)).resolves.toBeUndefined();
    const badFetch = (async () => new Response(JSON.stringify({ success: false }), { status: 200 })) as unknown as typeof fetch;
    expect(await reason(requireCaptcha("secret", "bad-tok", null, badFetch))).toBe("captcha_invalid");
    const downFetch = (async () => {
      throw new Error("timeout");
    }) as unknown as typeof fetch;
    expect(await reason(requireCaptcha("secret", "tok", null, downFetch))).toBe("captcha_unavailable");
  });
});
