// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { ChatMessage, ChatPerson, ThreadRow } from "@/lib/data/chat";

const sendMessage = vi.fn();
const muteThread = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

vi.mock("@/lib/realtime/client", () => ({
  subscribe: () => () => {},
  signal: vi.fn(),
}));

vi.mock("@/lib/actions/chat", () => ({
  sendMessage: (...args: unknown[]) => sendMessage(...args),
  muteThread: (...args: unknown[]) => muteThread(...args),
  markThreadRead: vi.fn().mockResolvedValue({ ok: true, data: undefined }),
  loadLatestMessages: vi.fn().mockResolvedValue({ ok: true, data: [] }),
  loadPins: vi.fn().mockResolvedValue({ ok: true, data: [] }),
  loadReactions: vi.fn().mockResolvedValue({ ok: true, data: {} }),
  loadReceipt: vi.fn().mockResolvedValue({ ok: true, data: null }),
  deleteMessage: vi.fn().mockResolvedValue({ ok: true, data: undefined }),
  editMessage: vi.fn().mockResolvedValue({ ok: true, data: undefined }),
  pinMessage: vi.fn().mockResolvedValue({ ok: true, data: [] }),
  searchChats: vi.fn().mockResolvedValue({ ok: true, data: [] }),
  signImages: vi.fn().mockResolvedValue({ ok: true, data: {} }),
  toggleReaction: vi.fn().mockResolvedValue({ ok: true, data: [] }),
}));

vi.mock("@/lib/actions/community", () => ({
  loadSharedPreviews: vi.fn().mockResolvedValue({ ok: true, data: {} }),
}));

vi.mock("@/components/pwa/push-offer", () => ({
  PushOffer: () => null,
}));

import { Conversation } from "@/components/chat/conversation";

const THREAD: ThreadRow = {
  id: "thread-1",
  type: "dm",
  title: "Bina Chatter",
  username: "bina",
  ventureId: null,
  avatarUrl: null,
  lastMessage: null,
  lastSenderIsMe: false,
  lastAt: null,
  timeLabel: "",
  unread: 0,
  muted: false,
};

const PEOPLE: ChatPerson[] = [
  { userId: "me", name: "Amir", username: "amir", avatarUrl: null, isMe: true, blocked: false },
  { userId: "other", name: "Bina Chatter", username: "bina", avatarUrl: null, isMe: false, blocked: false },
];

const INITIAL: ChatMessage[] = [
  {
    id: "m-1",
    senderId: "other",
    body: "Hey Amir",
    imageUrl: null,
    imageWidth: null,
    imageHeight: null,
    createdAt: "2026-12-06T10:00:00.000Z",
    timeLabel: "15:00",
    edited: false,
    deleted: false,
    replyTo: null,
    reactions: [],
    pinned: false,
    link: null,
    shared: null,
  },
];

function setOnline(value: boolean) {
  Object.defineProperty(window.navigator, "onLine", {
    configurable: true,
    value,
  });
  window.dispatchEvent(new Event(value ? "online" : "offline"));
}

describe("Chat Conversation sending/failure states and tap targets (UX-079, UX-080)", () => {
  afterEach(() => {
    cleanup();
    setOnline(true);
  });

  beforeEach(() => {
    sendMessage.mockReset();
    muteThread.mockReset();
    setOnline(true);
    Element.prototype.scrollIntoView = vi.fn();
  });

  it("shows Sending… without delivered timestamp/Edit/Delete while in flight, then reveals them on confirmation", async () => {
    let resolveSend!: (value: unknown) => void;
    sendMessage.mockReturnValue(
      new Promise((resolve) => {
        resolveSend = resolve;
      }),
    );

    render(
      <Conversation
        thread={THREAD}
        people={PEOPLE}
        initial={INITIAL}
        hasOlder={false}
        meId="me"
        initialPins={[]}
        initialReceipt={null}
        canPin={false}
      />,
    );

    fireEvent.change(screen.getByLabelText("Message"), { target: { value: "Are we meeting at 4?" } });
    fireEvent.click(screen.getByRole("button", { name: "Send" }));

    const messages = screen.getAllByTestId("message");
    const pendingMsg = messages[messages.length - 1];
    expect(pendingMsg).toHaveAttribute("data-status", "sending");
    expect(within(pendingMsg).getByTestId("message-status")).toHaveTextContent("Sending…");
    // No delivered timestamp or Edit/Delete until confirmed
    expect(pendingMsg.querySelector("time")).toBeNull();
    expect(within(pendingMsg).queryByRole("button", { name: "Edit" })).toBeNull();
    expect(within(pendingMsg).queryByRole("button", { name: "Delete" })).toBeNull();

    await act(async () => {
      resolveSend({
        ok: true,
        data: { id: "m-2", createdAt: "2026-12-06T10:05:00.000Z", imageUrl: null },
      });
    });

    await waitFor(() => {
      const latest = screen.getAllByTestId("message");
      expect(latest[latest.length - 1]).toHaveAttribute("data-status", "sent");
    });
    const confirmedMsg = screen.getAllByTestId("message")[1];
    expect(within(confirmedMsg).queryByTestId("message-status")).toBeNull();
    expect(confirmedMsg.querySelector("time")).not.toBeNull();
    expect(within(confirmedMsg).getByRole("button", { name: "Edit" })).toHaveClass("min-h-7", "min-w-7");
    expect(within(confirmedMsg).getByRole("button", { name: "Delete" })).toHaveClass("min-h-7", "min-w-7");
  });

  it("shows Not sent yet with Retry and Discard when offline or failed, and supports both actions", async () => {
    setOnline(false);

    render(
      <Conversation
        thread={THREAD}
        people={PEOPLE}
        initial={[]}
        hasOlder={false}
        meId="me"
        initialPins={[]}
        initialReceipt={null}
        canPin={false}
      />,
    );

    expect(screen.getByTestId("reconnecting")).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText("Message"), { target: { value: "Offline hello" } });
    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Send" }));
    });

    const failedMsg = screen.getByTestId("message");
    expect(failedMsg).toHaveAttribute("data-status", "failed");
    expect(within(failedMsg).getByTestId("message-status")).toHaveTextContent("Not sent yet");
    expect(failedMsg.querySelector("time")).toBeNull();
    expect(within(failedMsg).queryByRole("button", { name: "Edit" })).toBeNull();
    expect(within(failedMsg).queryByRole("button", { name: "Delete" })).toBeNull();

    const retryBtn = within(failedMsg).getByRole("button", { name: "Retry" });
    const discardBtn = within(failedMsg).getByRole("button", { name: "Discard" });
    expect(retryBtn).toHaveClass("min-h-7", "min-w-7");
    expect(discardBtn).toHaveClass("min-h-7", "min-w-7");

    // Going back online and clicking Retry confirms the message
    setOnline(true);
    sendMessage.mockResolvedValueOnce({
      ok: true,
      data: { id: "m-retried", createdAt: "2026-12-06T10:10:00.000Z", imageUrl: null },
    });

    await act(async () => {
      fireEvent.click(retryBtn);
    });

    await waitFor(() => {
      expect(screen.getByTestId("message")).toHaveAttribute("data-status", "sent");
    });

    // A second failed message can be discarded cleanly
    sendMessage.mockResolvedValueOnce({ ok: false, code: "unavailable", message: "Try again" });
    fireEvent.change(screen.getByLabelText("Message"), { target: { value: "Drop me" } });
    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Send" }));
    });
    await waitFor(() => {
      expect(screen.getAllByTestId("message")[1]).toHaveAttribute("data-status", "failed");
    });
    fireEvent.click(within(screen.getAllByTestId("message")[1]).getByRole("button", { name: "Discard" }));
    expect(screen.getAllByTestId("message")).toHaveLength(1);
  });
});
