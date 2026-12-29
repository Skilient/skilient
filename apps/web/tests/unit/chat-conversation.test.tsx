// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { ChatMessage, ChatPerson, ThreadRow } from "@/lib/data/chat";

const sendMessage = vi.fn();
const muteThread = vi.fn();
const deleteMessage = vi.fn();
const openDm = vi.fn();
const toggleReaction = vi.fn();
const markThreadRead = vi.fn().mockResolvedValue({ ok: true, data: 0 });
const pathname = vi.fn(() => "/chat");

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
  usePathname: () => pathname(),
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
  markThreadRead: (...args: unknown[]) => markThreadRead(...args),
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
  toggleReaction: (...args: unknown[]) => toggleReaction(...args),
}));

vi.mock("@/lib/actions/community", () => ({
  loadSharedPreviews: vi.fn().mockResolvedValue({ ok: true, data: {} }),
}));

vi.mock("@/components/pwa/push-offer", () => ({
  PushOffer: () => null,
}));

import { Conversation } from "@/components/chat/conversation";
import { NewMessagePicker } from "@/components/chat/new-message-picker";
import { ThreadList } from "@/components/chat/thread-list";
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
    expect(within(pendingMsg).queryByRole("button", { name: "Message options" })).toBeNull();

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
    expect(within(confirmedMsg).getByRole("button", { name: "Message options" })).toHaveClass("size-8");
    fireEvent.click(within(confirmedMsg).getByRole("button", { name: "Message options" }));
    expect(screen.getByRole("menuitem", { name: "Edit" })).toBeInTheDocument();
    expect(screen.getByRole("menuitem", { name: "Delete" })).toBeInTheDocument();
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
    expect(within(failedMsg).queryByRole("button", { name: "Message options" })).toBeNull();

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

    fireEvent.click(screen.getByRole("button", { name: "Message options" }));
    fireEvent.click(screen.getByRole("menuitem", { name: "Delete" }));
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

    fireEvent.click(screen.getByRole("button", { name: "Message options" }));
    fireEvent.click(screen.getByRole("menuitem", { name: "Delete" }));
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

describe("Message options behind the three dots (decisions 2026-12-29)", () => {
  afterEach(cleanup);

  beforeEach(() => {
    markThreadRead.mockClear();
    toggleReaction.mockReset();
    toggleReaction.mockResolvedValue({ ok: true, data: [{ emoji: "👍", count: 1, mine: true }] });
    Element.prototype.scrollIntoView = vi.fn();
  });

  const MINE: ChatMessage = { ...INITIAL[0]!, id: "m-mine", senderId: "me", body: "My own words" };
  const show = (over: Partial<Parameters<typeof Conversation>[0]> = {}) =>
    render(
      <Toaster>
        <Conversation thread={THREAD} people={PEOPLE} initial={[INITIAL[0]!, MINE]} hasOlder={false} meId="me" initialPins={[]} initialReceipt={null} canPin={false} {...over} />
      </Toaster>,
    );
  const items = () => screen.getAllByRole("menuitem").map((x) => x.textContent);
  const openMenu = async (index: number) => {
    fireEvent.click(screen.getAllByRole("button", { name: "Message options" })[index]!);
    await screen.findByRole("menu");
  };
  const press = (key: string) => fireEvent.keyDown(document.activeElement ?? document.body, { key });

  it("shows no action until the dots are pressed, then only what applies to that message", async () => {
    show();
    for (const name of ["Reply", "React", "Copy", "Edit", "Delete", "Report"]) expect(screen.queryByRole("button", { name })).toBeNull();
    expect(screen.queryByRole("menu")).toBeNull();

    await openMenu(0);
    expect(items()).toEqual(["Reply", "React", "Copy", "Report"]);
    press("Escape");
    await waitFor(() => expect(screen.queryByRole("menu")).toBeNull());
    expect(screen.getAllByRole("button", { name: "Message options" })[0]).toHaveFocus();

    await openMenu(1);
    expect(items()).toEqual(["Reply", "React", "Copy", "Edit", "Delete"]);
    // Tab leaves the menu the same way.
    await waitFor(() => expect(screen.getByRole("menu").contains(document.activeElement)).toBe(true));
    press("Tab");
    expect(screen.queryByRole("menu")).toBeNull();
    expect(screen.getAllByRole("button", { name: "Message options" })[1]).toHaveFocus();
  });

  it("adds Pin, Mute and Remove for a room's moderator", async () => {
    show({ thread: { ...THREAD, type: "event", canModerate: true }, canPin: true });
    await openMenu(0);
    expect(items()).toEqual(["Reply", "React", "Copy", "Pin", "Report", "Mute 24h", "Remove"]);
  });

  it("works from the keyboard: arrows open it and move, and Reply puts the cursor in the message box", async () => {
    show();
    screen.getAllByRole("button", { name: "Message options" })[0]!.focus();
    press("ArrowDown");
    await waitFor(() => expect(screen.getByRole("menuitem", { name: "Reply" })).toHaveFocus());
    press("ArrowDown");
    await waitFor(() => expect(screen.getByRole("menuitem", { name: "React" })).toHaveFocus());
    press("ArrowUp");
    await waitFor(() => expect(screen.getByRole("menuitem", { name: "Reply" })).toHaveFocus());
    fireEvent.click(document.activeElement!);
    expect(screen.queryByRole("menu")).toBeNull();
    expect(screen.getByTestId("replying-to")).toHaveTextContent("Replying to Bina Chatter");
    await waitFor(() => expect(screen.getByLabelText("Message")).toHaveFocus());
  });

  it("React opens the emoji picker and sends the one chosen; Edit and Report open their own forms", async () => {
    show();
    await openMenu(0);
    fireEvent.click(screen.getByRole("menuitem", { name: "React" }));
    fireEvent.click(within(screen.getByRole("group", { name: "Pick any emoji reaction" })).getByRole("button", { name: "React 👍" }));
    expect(toggleReaction).toHaveBeenCalledWith("m-1", "👍");
    expect(await screen.findByRole("button", { name: "👍 1, including you" })).toBeInTheDocument();

    await openMenu(1);
    fireEvent.click(screen.getByRole("menuitem", { name: "Edit" }));
    expect(screen.getByLabelText("Edit message")).toHaveValue("My own words");

    await openMenu(0);
    fireEvent.click(screen.getByRole("menuitem", { name: "Report" }));
    expect(await screen.findByRole("dialog", { name: "Report this message" })).toBeInTheDocument();
  });

  it("marks a message request read too, so its dot can clear", async () => {
    show({ thread: { ...THREAD, requestState: "pending", requestIncoming: true, unread: 1 } });
    await waitFor(() => expect(markThreadRead).toHaveBeenCalledWith("thread-1"));
  });
});

describe("Unread counts in the chat list (decisions 2026-12-29)", () => {
  afterEach(() => {
    cleanup();
    pathname.mockReturnValue("/chat");
  });

  it("a chat that was opened stays read after another one is opened", () => {
    const threads: ThreadRow[] = [
      { ...THREAD, id: "t-a", title: "Asma", unread: 3 },
      { ...THREAD, id: "t-b", title: "Bilal", unread: 2 },
    ];
    pathname.mockReturnValue("/chat");
    const view = render(<ThreadList threads={threads} />);
    expect(screen.getAllByTestId("thread-unread").map((x) => x.textContent)).toEqual(["3 unread", "2 unread"]);
    pathname.mockReturnValue("/chat/t-a");
    view.rerender(<ThreadList threads={threads} />);
    expect(screen.getAllByTestId("thread-unread").map((x) => x.textContent)).toEqual(["2 unread"]);
    pathname.mockReturnValue("/chat/t-b");
    view.rerender(<ThreadList threads={threads} />);
    expect(screen.queryAllByTestId("thread-unread")).toEqual([]);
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
