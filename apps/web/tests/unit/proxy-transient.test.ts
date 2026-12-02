import { Code } from "@connectrpc/connect";
import { describe, expect, it } from "vitest";
import { NextResponse } from "next/server";
import { busyWithCookies } from "@/lib/services/proxy-session";
import { ServiceError } from "@/lib/services/transport";

describe("ServiceError.refused", () => {
  it("treats unavailable, deadline and internal failures as transient (not a refusal)", () => {
    expect(new ServiceError("identity", "", Code.Unavailable, []).refused).toBe(false);
    expect(new ServiceError("identity", "timeout", Code.DeadlineExceeded, []).refused).toBe(false);
    expect(new ServiceError("identity", "boom", Code.Internal, []).refused).toBe(false);
  });

  it("treats a typed auth refusal as a real refusal", () => {
    expect(new ServiceError("identity", "refresh_token_reused", Code.Unauthenticated, []).refused).toBe(true);
    expect(new ServiceError("identity", "session_expired", Code.Unauthenticated, []).refused).toBe(true);
  });
});

describe("busyWithCookies", () => {
  it("answers 503 and keeps refreshed cookies", async () => {
    const from = NextResponse.next();
    from.cookies.set("__Secure-skl-at", "jwt-abc");
    from.headers.set("x-request-id", "req-1");
    const res = busyWithCookies(from);
    expect(res.status).toBe(503);
    expect(res.headers.get("retry-after")).toBe("5");
    expect(res.headers.get("x-request-id")).toBe("req-1");
    expect(res.cookies.get("__Secure-skl-at")?.value).toBe("jwt-abc");
    expect(await res.text()).toContain("You are still signed in");
  });
});
