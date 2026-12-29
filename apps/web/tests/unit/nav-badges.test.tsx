// @vitest-environment jsdom
import { act, cleanup, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

let live: ((m: { event: string; payload: Record<string, unknown> }) => void) | null = null;
const pathname = vi.fn(() => "/feed");

vi.mock("next/navigation", () => ({ usePathname: () => pathname() }));
vi.mock("@/lib/realtime/client", () => ({
  subscribe: (_topic: string, handler: typeof live) => {
    live = handler;
    return () => (live = null);
  },
}));
vi.mock("@/components/providers/current-user-provider", () => ({ useCurrentUser: () => ({ id: "me" }) }));

import { MarkSeen } from "@/components/shell/mark-seen";
import { NavBadgesSync, useNavBadges } from "@/components/shell/nav-badges";

const shell = { chat: 0, notifications: 0, friends: 0, ventures: 0, openings: 0 };
const fetchMock = vi.fn(async () => new Response(JSON.stringify(shell)));

function Shown() {
  const b = useNavBadges();
  return <output>{`${b.notifications} ${b.chat} ${b.friends}`}</output>;
}

describe("nav badges clear and stay cleared (decisions 2026-12-29)", () => {
  beforeEach(() => {
    Object.assign(shell, { chat: 2, notifications: 3, friends: 1 });
    fetchMock.mockClear();
    vi.stubGlobal("fetch", fetchMock);
    pathname.mockReturnValue("/feed");
  });
  afterEach(() => {
    cleanup();
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  const tree = (page: React.ReactNode = null) => (
    <>
      <NavBadgesSync userId="me" />
      <Shown />
      {page}
    </>
  );

  it("a count its owner just sent beats people's older copy on the next navigation, and the copy wins again later", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    const view = render(tree());
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 2 1"));

    act(() => live!({ event: "badge", payload: { key: "notifications", count: 0 } }));
    expect(screen.getByRole("status")).toHaveTextContent("0 2 1");

    // The next page asks the shell again, which still has the old 3.
    pathname.mockReturnValue("/friends");
    view.rerender(tree());
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    await act(async () => {});
    expect(screen.getByRole("status")).toHaveTextContent("0 2 1");

    vi.setSystemTime(Date.now() + 10_000);
    shell.notifications = 4;
    pathname.mockReturnValue("/feed");
    view.rerender(tree());
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("4 2 1"));
  });

  it("opening a page marks what waits there as seen once, and again when something new arrives", async () => {
    const action = vi.fn(async () => ({ ok: true as const, data: null }));
    const page = (waiting: string) => tree(<MarkSeen badge="friends" waiting={waiting} action={action} />);
    const view = render(page("r1"));
    await waitFor(() => expect(action).toHaveBeenCalledTimes(1));
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 2 0"));
    view.rerender(page("r1"));
    expect(action).toHaveBeenCalledTimes(1);
    view.rerender(page("r2,r1"));
    await waitFor(() => expect(action).toHaveBeenCalledTimes(2));
  });

  it("keeps the dot when marking failed", async () => {
    const action = vi.fn(async () => ({ ok: false as const, code: "unavailable", message: "Try again" }));
    render(tree(<MarkSeen badge="friends" waiting="r1" action={action as never} />));
    await waitFor(() => expect(action).toHaveBeenCalled());
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 2 1"));
  });
});
