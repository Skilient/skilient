// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { ChatMessage, ChatPerson, ThreadRow } from "@/lib/data/chat";

const sendMessage = vi.fn();
const muteThread = vi.fn();
const deleteMessage = vi.fn();
const openDm = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

vi.mock("@/lib/realtime/client", () => ({
  subscribe: () => () => {},
  signal: vi.fn(),
  subscribePresence: () => () => {},
  requestPresence: vi.fn(),
}));

vi.mock("@/lib/actions/chat", () => ({
  sendMessage: (...args: unknown[]) => sendMessage(...args),
  muteThread: (...args: unknown[]) => muteThread(...args),
  openDm: (...args: unknown[]) => openDm(...args),
  markThreadRead: vi.fn().mockResolvedValue({ ok: true, data: undefined }),
  markThreadDelivered: vi.fn().mockResolvedValue({ ok: true, data: undefined }),
  loadLatestMessages: vi.fn().mockResolvedValue({ ok: true, data: [] }),
  loadPins: vi.fn().mockResolvedValue({ ok: true, data: [] }),
  loadReactions: vi.fn().mockResolvedValue({ ok: true, data: {} }),
  loadReceipt: vi.fn().mockResolvedValue({ ok: true, data: null }),
  deleteMessage: (...args: unknown[]) => deleteMessage(...args),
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
import { NewMessagePicker } from "@/components/chat/new-message-picker";
import { Toaster } from "@/components/ui/toast";

const THREAD: ThreadRow = {
  id: "thread-1",
  type: "dm",
  title: "Bina Chatter",
  username: "bina",
  ventureId: null,
  eventId: null,
  societyId: null,
  readOnlyAfter: null,
  readOnly: false,
  canModerate: false,
  requestState: "",
  requestIncoming: false,
  pinnedAt: null,
  archivedAt: null,
  otherDeliveredAt: null,
  otherReadAt: null,
  otherId: "other",
  avatarUrl: null,
  lastMessage: null,
  lastSenderIsMe: false,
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
    deleteMessage.mockReset();
    deleteMessage.mockResolvedValue({ ok: true, data: undefined });
    openDm.mockReset();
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

describe("Chat message delete 4s Undo toast and Mute toast (UX-033, UX-108)", () => {
  afterEach(() => {
    vi.useRealTimers();
    cleanup();
  });

  beforeEach(() => {
    muteThread.mockReset();
    deleteMessage.mockReset();
    deleteMessage.mockResolvedValue({ ok: true, data: null });
    Element.prototype.scrollIntoView = vi.fn();
  });

  const MY_MESSAGE: ChatMessage = {
    ...INITIAL[0]!,
    id: "m-mine",
    senderId: "me",
    body: "Delete me carefully",
  };

  it("shows a 4s Undo toast on delete and restores the message if Undo is clicked (UX-033)", () => {
    vi.useFakeTimers();

    render(
      <Toaster>
        <Conversation
          thread={THREAD}
          people={PEOPLE}
          initial={[MY_MESSAGE]}
          hasOlder={false}
          meId="me"
          initialPins={[]}
          initialReceipt={null}
          canPin={false}
        />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Delete" }));
    expect(screen.queryByText("Delete me carefully")).toBeNull();
    expect(within(screen.getByTestId("message")).getByText("Message deleted")).toBeInTheDocument();
    expect(deleteMessage).not.toHaveBeenCalled();

    const toastCard = screen.getByTestId("toast-card");
    expect(within(toastCard).getByText("Message deleted")).toBeInTheDocument();
    fireEvent.click(within(toastCard).getByRole("button", { name: "Undo" }));

    expect(screen.getByText("Delete me carefully")).toBeInTheDocument();
    act(() => {
      vi.advanceTimersByTime(5000);
    });
    expect(deleteMessage).not.toHaveBeenCalled();
  });

  it("commits deleteMessage after 4 seconds when Undo is not clicked (UX-033)", async () => {
    vi.useFakeTimers();

    render(
      <Toaster>
        <Conversation
          thread={THREAD}
          people={PEOPLE}
          initial={[MY_MESSAGE]}
          hasOlder={false}
          meId="me"
          initialPins={[]}
          initialReceipt={null}
          canPin={false}
        />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Delete" }));
    expect(deleteMessage).not.toHaveBeenCalled();

    await act(async () => {
      vi.advanceTimersByTime(4000);
    });
    expect(deleteMessage).toHaveBeenCalledWith("m-mine");
  });

  it("toasts a clear confirmation when muting and unmuting a chat (UX-108)", async () => {
    muteThread.mockResolvedValue({ ok: true, data: null });

    render(
      <Toaster>
        <Conversation
          thread={THREAD}
          people={PEOPLE}
          initial={INITIAL}
          hasOlder={false}
          meId="me"
          initialPins={[]}
          initialReceipt={null}
          canPin={false}
        />
      </Toaster>,
    );

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Mute" }));
    });
    expect(muteThread).toHaveBeenCalledWith("thread-1", 8760);
    expect(screen.getByText("Muted. You won't be notified about this chat. Unmute any time.")).toBeInTheDocument();

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Unmute" }));
    });
    expect(muteThread).toHaveBeenCalledWith("thread-1", 0);
    expect(screen.getByText("Unmuted. You'll be notified about new messages in this chat.")).toBeInTheDocument();
  });
});

describe("NewMessagePicker on /chat (UX-078)", () => {
  afterEach(cleanup);

  beforeEach(() => {
    openDm.mockReset();
  });

  it("filters friends and opens a DM on selection", async () => {
    openDm.mockResolvedValue({ ok: true, data: null });

    render(
      <NewMessagePicker
        friends={[
          { username: "bina", fullName: "Bina Chatter", department: "CS", graduationYear: 2027, avatarUrl: null },
          { username: "hamza", fullName: "Hamza Tariq", department: "EE", graduationYear: 2026, avatarUrl: null },
        ]}
      />,
    );

    fireEvent.click(screen.getByTestId("new-message-button"));
    expect(screen.getByText("Bina Chatter")).toBeInTheDocument();
    expect(screen.getByText("Hamza Tariq")).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText("Filter friends"), { target: { value: "hamza" } });
    expect(screen.queryByText("Bina Chatter")).toBeNull();
    expect(screen.getByText("Hamza Tariq")).toBeInTheDocument();

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Message Hamza Tariq" }));
    });
    expect(openDm).toHaveBeenCalledWith("hamza");
  });

  it("shows a friendly empty state with a link to /friends when the user has no friends", () => {
    render(<NewMessagePicker friends={[]} />);
    fireEvent.click(screen.getByTestId("new-message-button"));
    expect(screen.getByTestId("new-message-empty")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Go to Friends" })).toHaveAttribute("href", "/friends");
  });
});
