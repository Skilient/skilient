import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { AUTH_WORDING, confirmEmail, SESSION_ENDED, slowDown, UNAVAILABLE } from "@/lib/app-gateway/wording";
import { NO_SESSION_MESSAGE } from "@/lib/services/refusals";

// Web's own sentences, where it says them.
const web = ["lib/actions/auth.ts", "app/(auth)/signin/page.tsx"].map((f) => readFileSync(f, "utf8")).join("\n");

describe("the app gateway's sign-in wording", () => {
  it("is web's, sentence for sentence", () => {
    const sentences = Object.values(AUTH_WORDING).flatMap((byReason) => Object.values(byReason));
    expect([...new Set([UNAVAILABLE, ...sentences])].filter((s) => !web.includes(s))).toEqual([]);
    expect(SESSION_ENDED).toBe(NO_SESSION_MESSAGE);
  });

  it("is web's where a sentence holds a value", () => {
    const template = (text: string, value: string, code: string) => text.replace(value, code);
    expect(web).toContain(template(slowDown(5), "5 seconds", '${seconds} second${seconds === 1 ? "" : "s"}'));
    expect(web).toContain(template(confirmEmail("a@b.pk", true), "a@b.pk", "${input.email}"));
    expect(web).toContain(confirmEmail("a@b.pk", false));
  });
});
