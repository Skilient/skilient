// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from "vitest";
import { safeAction } from "@/lib/actions/safe-call";

describe("safeAction (UX-007)", () => {
  const originalOnLine = Object.getOwnPropertyDescriptor(navigator, "onLine");

  function setOnline(online: boolean) {
    Object.defineProperty(navigator, "onLine", { configurable: true, value: online });
  }

  afterEach(() => {
    if (originalOnLine) Object.defineProperty(navigator, "onLine", originalOnLine);
    else setOnline(true);
  });

  it("returns an offline error without calling the server action when navigator.onLine is false", async () => {
    setOnline(false);
    const fn = vi.fn(async () => ({ ok: true as const, data: "posted" }));
    const res = await safeAction(fn, { offlineMessage: "Offline draft kept." });
    expect(fn).not.toHaveBeenCalled();
    expect(res).toEqual({ ok: false, code: "offline", message: "Offline draft kept." });
  });

  it("catches network fetch rejections and returns a recoverable network_error", async () => {
    setOnline(true);
    const res = await safeAction(async () => {
      throw new TypeError("Failed to fetch");
    });
    expect(res.ok).toBe(false);
    if (!res.ok) {
      expect(res.code).toBe("network_error");
      expect(res.message).toContain("draft");
    }
  });

  it("re-throws Next.js NEXT_REDIRECT control-flow errors", async () => {
    setOnline(true);
    const redirectErr = Object.assign(new Error("NEXT_REDIRECT"), { digest: "NEXT_REDIRECT;replace;/feed;307;" });
    await expect(
      safeAction(async () => {
        throw redirectErr;
      }),
    ).rejects.toThrow("NEXT_REDIRECT");
  });

  it("passes successful ActionResult through untouched", async () => {
    setOnline(true);
    const res = await safeAction(async () => ({ ok: true as const, data: { id: "p1" } }));
    expect(res).toEqual({ ok: true, data: { id: "p1" } });
  });
});
