import { NextRequest } from "next/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

const readGithubState = vi.fn();
const clearGithubState = vi.fn();
const viewerId = vi.fn();
const connectGithub = vi.fn();

vi.mock("server-only", () => ({}));

vi.mock("@/lib/github/state", async (orig) => {
  const actual = await orig<typeof import("@/lib/github/state")>();
  return {
    ...actual,
    readGithubState: () => readGithubState(),
    clearGithubState: () => clearGithubState(),
  };
});

vi.mock("@/lib/services/server", () => ({
  viewerId: () => viewerId(),
}));

vi.mock("@/lib/services/work", () => ({
  work: async () => ({ connectGithub: (...args: unknown[]) => connectGithub(...args) }),
}));

vi.mock("@/lib/log", () => ({
  logger: { info: vi.fn(), warn: vi.fn(), error: vi.fn() },
  requestIdFrom: () => "req-test",
}));

import { GET } from "@/app/api/github/callback/route";
import { GITHUB_OUTCOMES } from "@/lib/data/github";

beforeEach(() => {
  vi.clearAllMocks();
  viewerId.mockResolvedValue("user-1");
  clearGithubState.mockResolvedValue(undefined);
});

describe("UX-060: GitHub callback cancellation handling", () => {
  it("uses clear cancellation copy in GITHUB_OUTCOMES.denied", () => {
    expect(GITHUB_OUTCOMES.denied.message).toBe("You didn't finish on GitHub. Connect again when you're ready.");
  });

  it("redirects error=access_denied without state to ?github=denied instead of ?github=state", async () => {
    readGithubState.mockResolvedValue({ state: "abc123", userId: "user-1", returnTo: "settings" });
    const req = new NextRequest("https://skilient.com/api/github/callback?error=access_denied");
    const res = await GET(req);
    expect(res.status).toBe(303);
    const dest = new URL(res.headers.get("location")!);
    expect(`${dest.pathname}${dest.search}`).toBe("/settings/github?github=denied");
    expect(clearGithubState).toHaveBeenCalledTimes(1);
    expect(connectGithub).not.toHaveBeenCalled();
  });

  it("returns to onboarding with ?github=denied when cancelled during onboarding", async () => {
    readGithubState.mockResolvedValue({ state: "abc123", userId: "user-1", returnTo: "onboarding" });
    const req = new NextRequest("https://skilient.com/api/github/callback?error=access_denied");
    const res = await GET(req);
    const dest = new URL(res.headers.get("location")!);
    expect(`${dest.pathname}${dest.search}`).toBe("/onboarding/github?github=denied");
  });

  it("treats returning with own active state and no code/installation_id as cancelled (?github=denied)", async () => {
    readGithubState.mockResolvedValue({ state: "abc123", userId: "user-1", returnTo: "settings" });
    const req = new NextRequest("https://skilient.com/api/github/callback");
    const res = await GET(req);
    const dest = new URL(res.headers.get("location")!);
    expect(`${dest.pathname}${dest.search}`).toBe("/settings/github?github=denied");
  });

  it("still rejects another user's state with ?github=state", async () => {
    readGithubState.mockResolvedValue(null);
    const req = new NextRequest("https://skilient.com/api/github/callback?code=stolen&installation_id=1&state=other");
    const res = await GET(req);
    const dest = new URL(res.headers.get("location")!);
    expect(`${dest.pathname}${dest.search}`).toBe("/settings/github?github=state");
  });
});
