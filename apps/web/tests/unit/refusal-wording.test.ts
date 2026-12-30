import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { render, renderDart } from "../../scripts/refusals.mts";
import { refusalText, translate } from "@/lib/services/refusals";
import { ServiceError } from "@/lib/services/transport";
import { Code } from "@connectrpc/connect";

describe("refusal wording (W13)", () => {
  it("lib/services/refusal-wording.ts matches every service's src/refusals.ts (pnpm --filter web refusals:sync)", async () => {
    const current = readFileSync(join(__dirname, "..", "..", "lib", "services", "refusal-wording.ts"), "utf8");
    expect(current).toBe(await render());
  }, 60_000);

  it("the Android app's copy matches too (apps/mobile/lib/core/refusals/refusal_wording.g.dart)", async () => {
    const current = readFileSync(join(__dirname, "..", "..", "..", "mobile", "lib", "core", "refusals", "refusal_wording.g.dart"), "utf8");
    expect(current).toBe(await renderDart());
  }, 60_000);

  it("maps a refusal to today's code and wording", () => {
    const t = translate(new ServiceError("people", "already_friends", Code.AlreadyExists, []));
    expect(t).toEqual({ code: "duplicate", message: "You're already friends.", refused: true });
    expect(refusalText("people", "no_such_user")).toBe("no one has that username");
  });

  it("turns an outage into a generic error and a lost session into no_session", () => {
    expect(translate(new ServiceError("people", "", Code.Unavailable, []))).toMatchObject({ code: "unavailable", refused: false });
    expect(translate(new ServiceError("people", "", Code.Unauthenticated, []))).toMatchObject({ code: "no_session" });
  });

  it("includes exact wait time on friend-request rate limits and clear wording on share rate limits (UX-031, UX-042)", () => {
    const friendLimit = translate(new ServiceError("people", "request_rate_limited", Code.ResourceExhausted, []));
    expect(friendLimit).toEqual({
      code: "rate_limited",
      message: "You're sending friend requests too quickly. Try again in 5 seconds.",
      refused: true,
    });

    const shareLimit = translate(new ServiceError("messaging", "share_rate_limited", Code.ResourceExhausted, []));
    expect(shareLimit).toEqual({
      code: "rate_limited",
      message: "You're sharing too fast. Wait a minute before sharing again.",
      refused: true,
    });
  });
});
