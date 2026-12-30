// @vitest-environment jsdom
import { act, cleanup, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

let live: ((m: { event: string; payload: Record<string, unknown> }) => void) | null = null;
const pathname = vi.fn(() => "/feed");
const subscribed = vi.fn();

vi.mock("next/navigation", () => ({ usePathname: () => pathname() }));
vi.mock("@/lib/realtime/client", () => ({
  subscribe: (topic: string, handler: typeof live) => {
    subscribed(topic);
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
    subscribed.mockClear();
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

  it("shows a message that landed after the first read and before the socket was listening", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    shell.chat = 0;
    render(tree());
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 0 1"));
    // No live count reached this tab; only the copy knows.
    shell.chat = 1;
    // One tab can be told twice (topic and reconnect): still one more read.
    act(() => live!({ event: "subscribed", payload: {} }));
    act(() => live!({ event: "subscribed", payload: {} }));
    await act(async () => void (await vi.advanceTimersByTimeAsync(1_100)));
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 1 1"));
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("asks again once the copy has had time to catch up, when it disagreed with the owner", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    render(tree());
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 2 1"));
    act(() => live!({ event: "badge", payload: { key: "chat", count: 0 } }));
    // Reading one chat gave 0; a message in another landed while the socket was away, so the copy's 1 is the newer one.
    shell.chat = 1;
    act(() => live!({ event: "subscribed", payload: {} }));
    await act(async () => void (await vi.advanceTimersByTimeAsync(1_100)));
    expect(screen.getByRole("status")).toHaveTextContent("3 0 1");
    await act(async () => void (await vi.advanceTimersByTimeAsync(5_100)));
    await waitFor(() => expect(screen.getByRole("status")).toHaveTextContent("3 1 1"));
  });

  it("keeps one subscription across pages, so nothing sent while you move is lost", async () => {
    const view = render(tree());
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    pathname.mockReturnValue("/friends");
    view.rerender(tree());
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    expect(subscribed).toHaveBeenCalledTimes(1);
    expect(live).not.toBeNull();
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
