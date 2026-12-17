"use client";

import {
  ArrowBendUpLeft,
  ArrowClockwise,
  BellSimple,
  BellSlash,
  CalendarBlank,
  ImageSquare,
  MagnifyingGlass,
  PaperPlaneRight,
  PushPin,
  SignOut,
  Smiley,
  UsersThree,
  WifiSlash,
  X,
} from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useId, useRef, useState, useSyncExternalStore, useTransition } from "react";
import { Avatar, Button, FieldError, Input, Textarea, useOptionalToast } from "@/components/ui";
import {
  deleteMessage,
  editMessage,
  leaveThread,
  loadLatestMessages,
  loadPins,
  loadReactions,
  loadReceipt,
  markThreadDelivered,
  markThreadRead,
  moderateThread,
  muteThread,
  pinMessage,
  respondDmRequest,
  searchChats,
  sendMessage,
  signImages,
  toggleReaction,
  type ChatSearchHit,
} from "@/lib/actions/chat";
import { EXTENDED_REACTIONS, isSingleEmoji } from "@/lib/chat/constants";
import type { ChatLink, ChatMessage, ChatPerson, ChatPin, Reaction, ThreadRow } from "@/lib/data/chat";
import { prepareImages } from "@/lib/images/downscale";
import { linkify } from "@/lib/format/linkify";
import { clockTime } from "@/lib/format/time";
import { ReportButton, type EarlierMessage } from "@/components/reports/report-button";
import { SharedPostCard } from "@/components/chat/shared-post-card";
import { IosInstallPrompt } from "@/components/pwa/ios-install-prompt";
import { PushOffer } from "@/components/pwa/push-offer";
import { loadSharedPreviews } from "@/lib/actions/community";
import { requestPresence, signal, subscribe, subscribePresence, type PresenceEntry } from "@/lib/realtime/client";
import { cn } from "@/lib/cn";
import { ImageLightbox } from "@/components/posts/photo-viewer";

type Status = "sent" | "sending" | "failed";
type ReplyTarget = NonNullable<ChatMessage["replyTo"]>;
interface Item extends ChatMessage {
  status: Status;
  /** Client id for optimistic messages until the server's id arrives. */
  clientId?: string;
  retry?: { body: string; image: File | null; replyTo: ReplyTarget | null };
}

interface Row {
  id: string;
  thread_id: string;
  sender_id: string;
  body: string;
  media_path: string | null;
  media_width: number | null;
  media_height: number | null;
  created_at: string;
  edited_at: string | null;
  deleted_at: string | null;
  reply_to_id: string | null;
  shared_post_id?: string | null;
  shared?: boolean;
}

/** How long a "typing" ping shows, and how often we send one (PRD 5.28: at most every 3 s). */
const TYPING_SHOWN_MS = 4_000;
const TYPING_EVERY_MS = 3_000;

function subscribeOnline(listener: () => void) {
  window.addEventListener("online", listener);
  window.addEventListener("offline", listener);
  return () => {
    window.removeEventListener("online", listener);
    window.removeEventListener("offline", listener);
  };
}

const getOnlineSnapshot = () => (typeof navigator === "undefined" ? true : navigator.onLine);
const getOnlineServerSnapshot = () => true;

function excerptOf(m: Pick<ChatMessage, "body" | "deleted"> & { shared?: ChatMessage["shared"] }): string {
  if (m.deleted) return "Message deleted";
  return m.body ? m.body.slice(0, 140) : m.shared ? "Shared a post" : "Image";
}

function dateKey(iso: string): string {
  return iso.slice(0, 10);
}

function dateSeparatorLabel(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "";
  return d.toLocaleDateString("en-PK", { weekday: "short", month: "short", day: "numeric" });
}

function presenceLabel(p: PresenceEntry | null): string | null {
  if (!p) return null;
  if (p.online) return "Online";
  if (!p.last_active_at) return null;
  const mins = Math.max(1, Math.floor((Date.now() - new Date(p.last_active_at).getTime()) / 60_000));
  if (mins < 60) return `Active ${mins} min ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `Active ${hrs}h ago`;
  return null;
}

/**
 * A conversation (PRD 5.9, 5.28, screen spec 3.5): Realtime delivery with a visible
 * "Reconnecting" state, optimistic sends that turn into Retry on failure, one image per
 * message, replies, the six reactions, pins in team chats (owner), typing, DM read
 * receipts, search within the thread, and read marks as you look. Typing and "changed"
 * pings go over the thread's members-only broadcast channel; the data behind a ping is
 * always re-read through SQL, which applies blocks and receipt settings.
 */
export function Conversation({
  thread,
  people,
  initial,
  hasOlder,
  meId,
  initialPins,
  initialReceipt,
  canPin,
}: {
  thread: ThreadRow;
  people: ChatPerson[];
  initial: ChatMessage[];
  hasOlder: boolean;
  meId: string;
  initialPins: ChatPin[];
  initialReceipt: string | null;
  canPin: boolean;
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [items, setItems] = useState<Item[]>(() => initial.map((m) => ({ ...m, status: "sent" as const })));
  const online = useSyncExternalStore(subscribeOnline, getOnlineSnapshot, getOnlineServerSnapshot);
  const [muted, setMuted] = useState(thread.muted);
  const [mutePending, startMuteTransition] = useTransition();
  const [leavePending, startLeaveTransition] = useTransition();
  const [requestPending, startRequestTransition] = useTransition();
  const [requestState, setRequestState] = useState(thread.requestState);
  const [requestIncoming, setRequestIncoming] = useState(thread.requestIncoming);
  const [pins, setPins] = useState(initialPins);
  const [receipt, setReceipt] = useState(initialReceipt);
  const [deliveredAt, setDeliveredAt] = useState<string | null>(thread.otherDeliveredAt);
  const [presenceText, setPresenceText] = useState<string | null>(null);
  const [typing, setTyping] = useState<Record<string, number>>({});
  const [replyTo, setReplyTo] = useState<ReplyTarget | null>(null);
  const [searching, setSearching] = useState(false);
  const [highlight, setHighlight] = useState<string | null>(null);
  const [initialUnread] = useState(thread.unread);
  const listRef = useRef<HTMLOListElement>(null);
  const pingRef = useRef<(() => void) | null>(null);
  const lastTypingSent = useRef(0);
  const byId = new Map(people.map((p) => [p.userId, p]));
  // A DM whose other member deleted their account: only the caller is left in it.
  const partnerGone = thread.type === "dm" && !people.some((p) => !p.isMe);
  const eventReadOnly = thread.readOnly;
  const isRoom = thread.type !== "dm";
  const pendingOutgoing = thread.type === "dm" && requestState === "pending" && !requestIncoming;
  const firstUnreadIndex = initialUnread > 0 && items.length >= initialUnread ? items.length - initialUnread : -1;

  const scrollDown = useCallback(() => {
    requestAnimationFrame(() => listRef.current?.lastElementChild?.scrollIntoView({ block: "end" }));
  }, []);

  const ping = useCallback((event: "typing") => { void event; pingRef.current?.(); }, []);

  // Read + delivered marks: on open, on focus, and when a message arrives while the tab is visible.
  // Pending incoming requests never expose read receipts until accepted.
  const markRead = useCallback(() => {
    if (document.visibilityState !== "visible") return;
    if (!requestIncoming) {
      void markThreadRead(thread.id);
    }
  }, [thread.id, requestIncoming]);
  useEffect(() => {
    markRead();
    scrollDown();
    window.addEventListener("focus", markRead);
    return () => window.removeEventListener("focus", markRead);
  }, [markRead, scrollDown]);

  // Live presence for DMs (respects show_active privacy switch on the realtime hub).
  useEffect(() => {
    if (thread.type !== "dm" || !thread.otherId) return;
    const otherId = thread.otherId;
    const stopPresence = subscribePresence((users) => {
      if (otherId in users) setPresenceText(presenceLabel(users[otherId] ?? null));
    });
    requestPresence([otherId]);
    const iv = setInterval(() => requestPresence([otherId]), 30_000);
    return () => {
      clearInterval(iv);
      stopPresence();
    };
  }, [thread.type, thread.otherId]);

  // Realtime: messaging publishes on the thread's topic (checked by realtime: members only): `message.sent`,
  // `message.edited`, `message.deleted` (blanked), `message.removed` (an undone share), `reaction.changed`,
  // `pins.changed` and `read`; the socket itself carries the typing signal. Every ping that holds no data
  // makes this tab re-read through messaging, which applies blocks and receipt settings.
  useEffect(() => {
    const topic = `thread:${thread.id}`;
    pingRef.current = () => signal(topic, "typing");
    const stop = subscribe(topic, async (m) => {
      const p = m.payload;
      if (m.event === "subscribed") {
        // Messages sent while this tab was subscribing: read the newest and add what's missing.
        const latest = await loadLatestMessages(thread.id).catch(() => null);
        if (latest?.ok) {
          setItems((prev) => {
            const known = new Set(prev.map((x) => x.id));
            const missing = latest.data.filter((x) => !known.has(x.id)).map((x) => ({ ...x, status: "sent" as const }));
            return missing.length ? [...prev, ...missing].sort((x, y) => x.createdAt.localeCompare(y.createdAt)) : prev;
          });
        }
        return;
      }
      if (m.event === "message.sent") {
        const row = p as unknown as Row;
        if (!row?.id) return;
        let shared: ChatMessage["shared"] = null;
        if (row.shared) {
          shared = { available: false };
          if (row.shared_post_id) {
            const previews = await loadSharedPreviews({ ids: [row.shared_post_id] });
            if (previews.ok) shared = previews.data[row.shared_post_id] ?? { available: false };
          }
        }
        let imageUrl: string | null = null;
        if (row.media_path) {
          const signed = await signImages(thread.id, [row.media_path]);
          imageUrl = signed.ok ? (signed.data[row.media_path] ?? null) : null;
        }
        setItems((prev) => {
          if (prev.some((x) => x.id === row.id)) return prev;
          const quoted = row.reply_to_id ? prev.find((x) => x.id === row.reply_to_id) : undefined;
          const next: Item = {
            id: row.id,
            senderId: row.sender_id,
            body: row.body,
            imageUrl,
            imageWidth: row.media_width,
            imageHeight: row.media_height,
            createdAt: row.created_at,
            timeLabel: clockTime(row.created_at),
            edited: false,
            deleted: false,
            status: "sent",
            shared,
            replyTo: row.reply_to_id
              ? { id: row.reply_to_id, senderId: quoted?.senderId ?? null, excerpt: quoted ? excerptOf(quoted) : "Earlier message" }
              : null,
            reactions: [],
            pinned: false,
            link: null,
          };
          // My own message arriving before the send action answers: it replaces my pending copy (one bubble).
          const pending = row.sender_id === meId ? prev.findIndex((x) => x.status === "sending" && x.clientId && x.body === row.body) : -1;
          if (pending >= 0) return prev.map((x, i) => (i === pending ? { ...next, imageUrl: next.imageUrl ?? x.imageUrl, replyTo: x.replyTo ?? next.replyTo } : x));
          return [...prev, next];
        });
        setTyping((t) => Object.fromEntries(Object.entries(t).filter(([k]) => k !== row.sender_id)));
        scrollDown();
        if (row.sender_id !== meId) {
          void markThreadDelivered(thread.id);
          markRead();
        }
      } else if (m.event === "delivered") {
        const at = typeof p["at"] === "string" ? p["at"] : new Date().toISOString();
        setDeliveredAt(at);
      } else if (m.event === "request.accepted") {
        setRequestState("accepted");
        setRequestIncoming(false);
      } else if (m.event === "message.edited") {
        const id = typeof p["id"] === "string" ? p["id"] : null;
        if (id) setItems((prev) => prev.map((x) => (x.id === id ? { ...x, body: typeof p["body"] === "string" ? p["body"] : x.body, edited: true } : x)));
      } else if (m.event === "message.deleted") {
        const id = typeof p["id"] === "string" ? p["id"] : null;
        if (id) setItems((prev) => prev.map((x) => (x.id === id ? { ...x, body: "", deleted: true, imageUrl: null, link: null, shared: null } : x)));
      } else if (m.event === "message.removed") {
        // A share taken back with Undo (PRD 5.34) disappears as if never sent.
        const id = typeof p["id"] === "string" ? p["id"] : null;
        if (id) setItems((prev) => prev.filter((x) => x.id !== id));
      } else if (m.event === "reaction.changed") {
        const id = typeof p["message_id"] === "string" ? p["message_id"] : null;
        if (!id) return;
        const fresh = await loadReactions([id]);
        if (fresh.ok) setItems((prev) => prev.map((x) => (x.id === id ? { ...x, reactions: fresh.data[id] ?? [] } : x)));
      } else if (m.event === "pins.changed") {
        const fresh = await loadPins(thread.id);
        if (fresh.ok) {
          setPins(fresh.data);
          const pinned = new Set(fresh.data.map((x) => x.messageId));
          setItems((prev) => prev.map((x) => ({ ...x, pinned: pinned.has(x.id) })));
        }
      } else if (m.event === "read") {
        const fresh = await loadReceipt(thread.id);
        if (fresh.ok) setReceipt(fresh.data);
      } else if (m.event === "typing") {
        const who = typeof p["user_id"] === "string" ? p["user_id"] : null;
        if (!who || who === meId) return;
        setTyping((t) => ({ ...t, [who]: Date.now() + TYPING_SHOWN_MS }));
        setTimeout(() => setTyping((t) => (t[who] && t[who] <= Date.now() ? Object.fromEntries(Object.entries(t).filter(([k]) => k !== who)) : t)), TYPING_SHOWN_MS + 50);
      }
    });
    return () => {
      pingRef.current = null;
      stop();
    };
  }, [thread.id, meId, markRead, scrollDown]);

  const onTyping = useCallback(() => {
    const now = Date.now();
    if (now - lastTypingSent.current < TYPING_EVERY_MS) return;
    lastTypingSent.current = now;
    ping("typing");
  }, [ping]);

  // PRD 5.34: push is offered after a first meaningful action; sending a message is one.
  const [sentOne, setSentOne] = useState(false);

  async function send(body: string, image: File | null, quoted: ReplyTarget | null, clientId = crypto.randomUUID()) {
    const now = new Date().toISOString();
    setItems((prev) => [
      ...prev.filter((m) => m.clientId !== clientId),
      {
        id: clientId,
        clientId,
        senderId: meId,
        body,
        imageUrl: image ? URL.createObjectURL(image) : null,
        imageWidth: null,
        imageHeight: null,
        createdAt: now,
        // No delivered timestamp until the server confirms (UX-079).
        timeLabel: "",
        edited: false,
        deleted: false,
        replyTo: quoted,
        reactions: [],
        pinned: false,
        link: null,
        shared: null,
        status: "sending",
      },
    ]);
    scrollDown();
    const form = new FormData();
    form.set("threadId", thread.id);
    form.set("body", body);
    if (quoted) form.set("replyTo", quoted.id);
    if (image) form.set("image", image);
    const result =
      typeof navigator !== "undefined" && !navigator.onLine ? null : await sendMessage(form).catch(() => null);
    if (result?.ok) setSentOne(true);
    setItems((prev) => {
      if (!result?.ok) {
        return prev.map((m) => (m.clientId === clientId ? { ...m, status: "failed" as const, retry: { body, image, replyTo: quoted } } : m));
      }
      // Realtime may already have delivered the row: keep one copy.
      const delivered = prev.some((m) => m.id === result.data.id);
      return delivered
        ? prev.filter((m) => m.clientId !== clientId)
        : prev.map((m) =>
            m.clientId === clientId
              ? {
                  ...m,
                  id: result.data.id,
                  clientId: undefined,
                  status: "sent" as const,
                  createdAt: result.data.createdAt,
                  timeLabel: clockTime(result.data.createdAt),
                  imageUrl: result.data.imageUrl ?? m.imageUrl,
                }
              : m,
          );
    });
    return result;
  }

  function jumpTo(messageId: string): boolean {
    const el = document.getElementById(`m-${messageId}`);
    if (!el) return false;
    el.scrollIntoView({ block: "center" });
    setHighlight(messageId);
    setTimeout(() => setHighlight((h) => (h === messageId ? null : h)), 2_500);
    return true;
  }

  // A search result link (#m-<id>) opens the thread at that message.
  useEffect(() => {
    const target = window.location.hash.match(/^#m-([0-9a-f-]{36})$/)?.[1];
    if (!target) return;
    const frame = requestAnimationFrame(() => {
      const el = document.getElementById(`m-${target}`);
      if (!el) return;
      el.scrollIntoView({ block: "center" });
      setHighlight(target);
    });
    return () => cancelAnimationFrame(frame);
  }, []);

  const title =
    thread.type === "group" ? (
      thread.ventureId ? (
        <Link href={`/ventures/${thread.ventureId}` as Route} className="inline-flex min-h-7 items-center underline-offset-4 hover:underline">
          {thread.title}
        </Link>
      ) : (
        thread.title
      )
    ) : thread.type === "event" ? (
      thread.eventId ? (
        <Link href={`/events/${thread.eventId}` as Route} className="inline-flex min-h-7 items-center underline-offset-4 hover:underline">
          {thread.title}
        </Link>
      ) : (
        thread.title
      )
    ) : thread.type === "society" ? (
      thread.title
    ) : thread.username ? (
      <Link href={`/profile/${thread.username}` as Route} className="inline-flex min-h-7 items-center underline-offset-4 hover:underline">
        {thread.title}
      </Link>
    ) : (
      thread.title
    );

  const typingNames = Object.keys(typing)
    .map((id) => byId.get(id))
    .filter((p): p is ChatPerson => Boolean(p && !p.blocked))
    .map((p) => p.name.split(" ")[0]);
  const lastMine = [...items].reverse().find((m) => m.senderId === meId && m.status === "sent" && !m.deleted);
  const seenId = thread.type === "dm" && receipt && lastMine && receipt >= lastMine.createdAt ? lastMine.id : null;
  const deliveredId =
    thread.type === "dm" && !seenId && deliveredAt && lastMine && deliveredAt >= lastMine.createdAt ? lastMine.id : null;

  return (
    <section className="neu-card flex h-[100dvh] min-h-[400px] min-w-0 flex-col overflow-hidden rounded-none md:h-[calc(100dvh-9rem)] md:min-h-[420px] md:rounded-[var(--radius-card)]" aria-labelledby="thread-title">
      <header className="flex items-center justify-between gap-2 border-b border-border-muted px-3 py-3 sm:gap-3 sm:px-4">
        <div className="flex min-w-0 items-center gap-2 sm:gap-3">
          <Link href="/chat" className="inline-flex min-h-8 shrink-0 items-center text-body-sm text-text-secondary underline-offset-4 hover:underline md:hidden">
            All chats
          </Link>
          {thread.type === "event" ? (
            <CalendarBlank aria-hidden weight="bold" className="size-5 shrink-0 text-text-secondary" />
          ) : isRoom ? (
            <UsersThree aria-hidden weight="bold" className="size-5 shrink-0 text-text-secondary" />
          ) : null}
          <div className="min-w-0">
            <h2 id="thread-title" className="truncate text-h4">
              {title}
            </h2>
            {presenceText ? (
              <p className="text-caption text-text-secondary" data-testid="presence-status">
                {presenceText}
              </p>
            ) : null}
          </div>
        </div>
        <div className="flex shrink-0 items-center gap-1">
          <Button variant="ghost" size="sm" aria-pressed={searching} aria-label="Search this chat" onClick={() => setSearching((v) => !v)}>
            <MagnifyingGlass aria-hidden weight="bold" className="size-4" />
          </Button>
          <Button
            variant="ghost"
            size="sm"
            loading={mutePending}
            aria-pressed={muted}
            onClick={() =>
              startMuteTransition(async () => {
                const nextMuted = !muted;
                const result = await muteThread(thread.id, nextMuted ? 8760 : 0);
                if (result.ok) {
                  setMuted(nextMuted);
                  toast({
                    title: nextMuted
                      ? "Muted. You won't be notified about this chat. Unmute any time."
                      : "Unmuted. You'll be notified about new messages in this chat.",
                    tone: "info",
                  });
                  router.refresh();
                } else {
                  toast({ title: result.message, tone: "error" });
                }
              })
            }
          >
            {muted ? <BellSlash aria-hidden weight="bold" className="size-4" /> : <BellSimple aria-hidden weight="bold" className="size-4" />}
            {mutePending ? (muted ? "Unmuting…" : "Muting…") : muted ? "Unmute" : "Mute"}
          </Button>
          {thread.type === "event" ? (
            <Button
              variant="ghost"
              size="sm"
              loading={leavePending}
              data-testid="leave-event-chat"
              onClick={() =>
                startLeaveTransition(async () => {
                  const res = await leaveThread(thread.id);
                  if (res.ok) {
                    toast({ title: "Left event chat. Your registration stays active.", tone: "info" });
                    router.push("/chat");
                    router.refresh();
                  } else {
                    toast({ title: res.message, tone: "error" });
                  }
                })
              }
            >
              <SignOut aria-hidden weight="bold" className="size-4" />
              Leave
            </Button>
          ) : null}
        </div>
      </header>
      {sentOne ? (
        <div className="flex flex-col gap-2 border-b border-border-muted p-3">
          <PushOffer reason="Get new messages on your phone even when Skilient isn't open." />
          <IosInstallPrompt />
        </div>
      ) : null}

      {requestIncoming ? (
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-border-default bg-bg-subtle px-4 py-3 text-body-sm" data-testid="dm-request-banner">
          <p className="min-w-0 flex-1">
            <strong>Message request</strong> — {thread.title} wants to message you. They can&apos;t see if you&apos;ve read this or send images until you accept.
          </p>
          <div className="flex shrink-0 items-center gap-2">
            <Button
              type="button"
              size="sm"
              loading={requestPending}
              onClick={() =>
                startRequestTransition(async () => {
                  const res = await respondDmRequest(thread.id, true);
                  if (res.ok) {
                    setRequestState("accepted");
                    setRequestIncoming(false);
                    toast({ title: "Message request accepted.", tone: "success" });
                    router.refresh();
                  } else {
                    toast({ title: res.message, tone: "error" });
                  }
                })
              }
            >
              Accept
            </Button>
            <Button
              type="button"
              variant="secondary"
              size="sm"
              loading={requestPending}
              onClick={() =>
                startRequestTransition(async () => {
                  const res = await respondDmRequest(thread.id, false);
                  if (res.ok) {
                    toast({ title: "Message request declined.", tone: "info" });
                    router.push("/chat");
                    router.refresh();
                  } else {
                    toast({ title: res.message, tone: "error" });
                  }
                })
              }
            >
              Decline
            </Button>
          </div>
        </div>
      ) : pendingOutgoing ? (
        <p className="border-b border-border-muted bg-bg-subtle px-4 py-2 text-caption text-text-secondary" data-testid="dm-request-outgoing">
          Message request pending: you can send one text message until {thread.title} accepts.
        </p>
      ) : null}

      {firstUnreadIndex >= 0 && items[firstUnreadIndex] ? (
        <div className="flex items-center justify-between border-b border-border-muted bg-primary-subtle/40 px-4 py-1.5 text-caption">
          <span>{initialUnread} new {initialUnread === 1 ? "message" : "messages"}</span>
          <button
            type="button"
            onClick={() => jumpTo(items[firstUnreadIndex]!.id)}
            className="font-semibold underline underline-offset-4"
          >
            Jump to first unread
          </button>
        </div>
      ) : null}

      {searching ? <ThreadSearch threadId={thread.id} onPick={jumpTo} onClose={() => setSearching(false)} /> : null}

      {pins.length ? (
        <nav aria-label="Pinned messages" className="flex flex-col gap-1 border-b border-border-default bg-bg-subtle px-4 py-2" data-testid="pins">
          {pins.map((p) => (
            <button
              key={p.messageId}
              type="button"
              onClick={() => jumpTo(p.messageId)}
              className="flex min-h-7 items-center gap-2 text-left text-body-sm underline-offset-4 hover:underline"
            >
              <PushPin aria-hidden weight="fill" className="size-3.5 shrink-0 text-primary" />
              <span className="truncate">
                <span className="font-semibold">{p.senderId === meId ? "You" : (byId.get(p.senderId)?.name ?? "Former member")}:</span> {p.excerpt}
              </span>
            </button>
          ))}
        </nav>
      ) : null}

      {!online ? (
        <p role="status" className="flex items-center gap-2 bg-bg-subtle px-4 py-2 text-body-sm text-text-secondary" data-testid="reconnecting">
          <WifiSlash aria-hidden weight="bold" className="size-4" /> Reconnecting… new messages will appear when you&apos;re back.
        </p>
      ) : null}

      <ol ref={listRef} className="flex flex-1 flex-col gap-2 overflow-y-auto px-4 py-4" aria-live="polite" aria-label="Messages" data-testid="messages">
        {hasOlder ? (
          <li className="text-center text-caption text-text-secondary">Older messages aren&apos;t shown.</li>
        ) : null}
        {items.length === 0 ? (
          <li className="m-auto text-center text-body-sm text-text-secondary">No messages yet. Say hello.</li>
        ) : null}
        {items.map((m, i) => {
          const mine = m.senderId === meId;
          const person = byId.get(m.senderId);
          const prev = items[i - 1];
          const newDay = !prev || dateKey(prev.createdAt) !== dateKey(m.createdAt);
          const grouped = !newDay && prev?.senderId === m.senderId;
          const showName = isRoom && !mine && !grouped;
          const quotedName = m.replyTo ? (m.replyTo.senderId === meId ? "You" : (byId.get(m.replyTo.senderId ?? "")?.name ?? "Someone")) : null;
          return (
            <li
              key={m.clientId ?? m.id}
              id={`m-${m.id}`}
              className={cn(
                "flex w-full min-w-0 flex-col gap-0.5",
                grouped ? "mt-0" : "mt-1.5",
              )}
            >
              {newDay ? (
                <div className="my-2 flex items-center justify-center">
                  <span className="rounded-full bg-bg-subtle px-3 py-0.5 text-caption text-text-secondary" data-testid="date-separator">
                    {dateSeparatorLabel(m.createdAt)}
                  </span>
                </div>
              ) : null}
              {i === firstUnreadIndex ? (
                <div className="my-1 flex items-center gap-2 text-caption font-semibold text-primary" data-testid="unread-divider">
                  <span className="h-px flex-1 bg-primary/40" />
                  <span>{initialUnread} new {initialUnread === 1 ? "message" : "messages"}</span>
                  <span className="h-px flex-1 bg-primary/40" />
                </div>
              ) : null}
              <div
                className={cn(
                  "flex max-w-[85%] min-w-0 flex-col gap-0.5 rounded-lg transition-shadow",
                  mine ? "self-end items-end" : "self-start items-start",
                  highlight === m.id && "ring-2 ring-focus-ring ring-offset-2 ring-offset-bg-surface",
                )}
                data-testid="message"
                data-status={m.status}
              >
                {showName ? (
                  <span className="flex items-center gap-1.5 text-caption text-text-secondary">
                    {person && !person.blocked ? <Avatar name={person.name} src={person.avatarUrl} size="sm" className="size-5" /> : null}
                    {person ? person.name : "Former member"}
                  </span>
                ) : null}
                <MessageBubble
                  item={m}
                  mine={mine}
                  quotedName={quotedName}
                  seen={seenId === m.id}
                  delivered={deliveredId === m.id}
                  isLastMine={lastMine?.id === m.id}
                  canPin={canPin && isRoom}
                  canModerate={thread.canModerate && isRoom}
                  onJump={jumpTo}
                  onRetry={() => m.retry && void send(m.retry.body, m.retry.image, m.retry.replyTo, m.clientId)}
                  onDiscard={() => {
                    if (m.imageUrl?.startsWith("blob:")) URL.revokeObjectURL(m.imageUrl);
                    setItems((prev) => prev.filter((x) => (x.clientId ?? x.id) !== (m.clientId ?? m.id)));
                  }}
                  onReply={() => setReplyTo({ id: m.id, senderId: m.senderId, excerpt: excerptOf(m) })}
                  onReacted={(reactions) => {
                    setItems((prev) => prev.map((x) => (x.id === m.id ? { ...x, reactions } : x)));
                  }}
                  earlier={
                    mine
                      ? []
                      : items
                          .slice(Math.max(0, i - 10), i)
                          .filter((x) => x.status === "sent" && !x.deleted)
                          .map((x) => ({ id: x.id, sender: x.senderId === meId ? "You" : (byId.get(x.senderId)?.name ?? "Former member"), excerpt: excerptOf(x) }))
                  }
                  onPinned={(next) => {
                    setPins(next);
                    const pinned = new Set(next.map((p) => p.messageId));
                    setItems((prev) => prev.map((x) => ({ ...x, pinned: pinned.has(x.id) })));
                  }}
                  threadId={thread.id}
                />
              </div>
            </li>
          );
        })}
      </ol>

      <p className="min-h-5 px-4 text-caption text-text-secondary" aria-live="polite" data-testid="typing">
        {typingNames.length ? `${typingNames.join(", ")} ${typingNames.length === 1 ? "is" : "are"} typing…` : ""}
      </p>

      {partnerGone ? (
        // The other person deleted their account: the history stays, nobody is left to write to.
        <p className="neu-well m-4 p-3 text-body-sm text-text-secondary" data-testid="chat-closed">
          This account was deleted. You can still read the conversation, but new messages can&apos;t be sent.
        </p>
      ) : eventReadOnly ? (
        <p className="neu-well m-4 p-3 text-body-sm text-text-secondary" data-testid="chat-read-only">
          This event chat became read-only 7 days after the event ended. Past messages stay readable.
        </p>
      ) : (
        <Composer
          threadId={thread.id}
          allowImage={!pendingOutgoing}
          onSend={(body, image) => {
            const quoted = replyTo;
            setReplyTo(null);
            return send(body, image, quoted);
          }}
          onTyping={onTyping}
          replyTo={replyTo}
          replyName={replyTo ? (replyTo.senderId === meId ? "yourself" : (byId.get(replyTo.senderId ?? "")?.name ?? "someone")) : null}
          onCancelReply={() => setReplyTo(null)}
        />
      )}
    </section>
  );
}

function ThreadSearch({ threadId, onPick, onClose }: { threadId: string; onPick: (id: string) => boolean; onClose: () => void }) {
  const id = useId();
  const [q, setQ] = useState("");
  const [hits, setHits] = useState<ChatSearchHit[] | null>(null);
  const [note, setNote] = useState<string | null>(null);
  const seq = useRef(0);

  useEffect(() => {
    const query = q.trim();
    const run = ++seq.current;
    if (query.length < 2) return;
    const timer = setTimeout(async () => {
      const result = await searchChats(query, threadId);
      if (run !== seq.current) return;
      setHits(result.ok ? result.data : []);
      setNote(result.ok ? null : result.message);
    }, 250);
    return () => clearTimeout(timer);
  }, [q, threadId]);

  const shown = q.trim().length >= 2 ? hits : null;
  return (
    <div className="flex flex-col gap-2 border-b border-border-default px-4 py-3" role="search">
      <div className="flex items-center gap-2">
        <label htmlFor={id} className="sr-only">
          Search this chat
        </label>
        <Input id={id} type="search" autoFocus value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search this chat" className="flex-1" />
        <Button variant="ghost" size="sm" aria-label="Close search" onClick={onClose}>
          <X aria-hidden weight="bold" className="size-4" />
        </Button>
      </div>
      {note ? <FieldError>{note}</FieldError> : null}
      {shown ? (
        shown.length ? (
          <ul className="flex max-h-48 flex-col overflow-y-auto" data-testid="thread-search-results">
            {shown.map((h) => (
              <li key={h.messageId}>
                <button
                  type="button"
                  className="flex w-full min-h-8 flex-col items-start rounded-md px-2 py-1 text-left hover:bg-bg-subtle"
                  onClick={() => {
                    if (!onPick(h.messageId)) setNote("That message is older than what's loaded here.");
                  }}
                >
                  <span className="text-caption text-text-secondary">
                    {h.senderName} · {h.timeLabel}
                  </span>
                  <span className="line-clamp-2 text-body-sm">{h.excerpt}</span>
                </button>
              </li>
            ))}
          </ul>
        ) : (
          <p className="text-body-sm text-text-secondary">No messages match.</p>
        )
      ) : null}
    </div>
  );
}

function MessageBubble({
  item: m,
  mine,
  quotedName,
  seen,
  delivered,
  isLastMine,
  canPin,
  canModerate,
  threadId,
  onJump,
  onRetry,
  onDiscard,
  onReply,
  onReacted,
  onPinned,
  earlier,
}: {
  item: Item;
  mine: boolean;
  quotedName: string | null;
  seen: boolean;
  delivered: boolean;
  isLastMine: boolean;
  canPin: boolean;
  canModerate: boolean;
  threadId: string;
  onJump: (id: string) => boolean;
  onRetry: () => void;
  onDiscard: () => void;
  onReply: () => void;
  onReacted: (reactions: Reaction[]) => void;
  onPinned: (pins: ChatPin[]) => void;
  earlier: EarlierMessage[];
}) {
  const toast = useOptionalToast();
  const [editing, setEditing] = useState(false);
  const [picking, setPicking] = useState(false);
  const [customEmoji, setCustomEmoji] = useState("");
  const [text, setText] = useState(m.body);
  const [pendingDelete, setPendingDelete] = useState(false);
  const deleteTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const touchStartX = useRef<number | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  useEffect(() => {
    const id = m.id;
    return () => {
      if (deleteTimer.current) {
        clearTimeout(deleteTimer.current);
        deleteTimer.current = null;
        void deleteMessage(id);
      }
    };
  }, [m.id]);

  if (m.deleted || pendingDelete) {
    return <p className="rounded-lg bg-bg-subtle px-3 py-2 text-body-sm text-text-secondary italic">Message deleted</p>;
  }
  const react = (emoji: string) =>
    startTransition(async () => {
      setPicking(false);
      const result = await toggleReaction(m.id, emoji);
      if (result.ok) onReacted(result.data);
      else setError(result.message);
    });
  const sent = m.status === "sent";
  return (
    <>
      <div
        onDoubleClick={() => {
          if (sent && !editing) react("❤️");
        }}
        onTouchStart={(e) => {
          touchStartX.current = e.touches[0]?.clientX ?? null;
        }}
        onTouchEnd={(e) => {
          const start = touchStartX.current;
          touchStartX.current = null;
          const end = e.changedTouches[0]?.clientX ?? null;
          if (sent && start !== null && end !== null && Math.abs(end - start) > 48) {
            onReply();
          }
        }}
        className={cn("max-w-full min-w-0 rounded-[18px] px-3.5 py-2.5", mine ? "rounded-br-md bg-primary-subtle shadow-[var(--raised-s)]" : "rounded-bl-md bg-bg-surface shadow-[var(--raised-s)]", m.status === "failed" && "border border-error")}
      >
        {m.replyTo ? (
          <button
            type="button"
            onClick={() => onJump(m.replyTo!.id)}
            className="mb-1 flex min-h-7 w-full flex-col justify-center border-l-2 border-border-strong pl-2 text-left text-caption text-text-secondary"
            data-testid="reply-quote"
          >
            <span className="font-semibold">{quotedName}</span>
            <span className="line-clamp-2">{m.replyTo.excerpt}</span>
          </button>
        ) : null}
        {m.imageUrl ? (
          <ImageLightbox images={[{ url: m.imageUrl, width: m.imageWidth ?? 0, height: m.imageHeight ?? 0 }]} title="Photo in this chat" className="mb-1 w-fit">
            {/* eslint-disable-next-line @next/next/no-img-element -- signed URL from our private bucket, already sized */}
            <img src={m.imageUrl} alt="" width={m.imageWidth ?? undefined} height={m.imageHeight ?? undefined} className="max-h-72 max-w-full w-auto rounded-md object-contain" />
          </ImageLightbox>
        ) : null}
        {editing ? (
          <form method="post"
            className="flex flex-col gap-2"
            onSubmit={(e) => {
              e.preventDefault();
              startTransition(async () => {
                const result = await editMessage(m.id, text);
                if (result.ok) setEditing(false);
                else setError(result.message);
              });
            }}
          >
            <Textarea aria-label="Edit message" value={text} onChange={(e) => setText(e.target.value)} rows={2} maxLength={10000} />
            <div className="flex justify-end gap-1">
              <Button type="button" variant="ghost" size="sm" onClick={() => setEditing(false)}>
                Cancel
              </Button>
              <Button type="submit" size="sm" loading={pending}>
                {pending ? "Saving…" : "Save"}
              </Button>
            </div>
          </form>
        ) : m.body ? (
          <p className="text-body-sm break-words [overflow-wrap:anywhere] whitespace-pre-wrap">
            {linkify(m.body).map((part, i) =>
              part.kind === "link" ? (
                <a key={i} href={part.href} target="_blank" rel="noopener noreferrer nofollow ugc" className="break-all underline underline-offset-4">
                  {part.value}
                </a>
              ) : (
                <span key={i}>{part.value}</span>
              ),
            )}
          </p>
        ) : null}
        {m.shared ? <SharedPostCard shared={m.shared} /> : null}
        {m.link && !m.imageUrl && !editing && !m.shared ? <LinkPreview link={m.link} /> : null}
      </div>
      {m.reactions.length ? (
        <ul className="flex flex-wrap gap-1" aria-label="Reactions" data-testid="reactions">
          {m.reactions.map((r) => (
            <li key={r.emoji}>
              <button
                type="button"
                aria-pressed={r.mine}
                aria-label={`${r.emoji} ${r.count}${r.mine ? ", including you" : ""}`}
                onClick={() => react(r.emoji)}
                className={cn(
                  "inline-flex min-h-7 min-w-7 items-center justify-center gap-1 rounded-full border px-2 text-caption",
                  r.mine ? "border-primary bg-primary-subtle" : "border-border-default bg-bg-surface",
                )}
              >
                <span aria-hidden>{r.emoji}</span>
                <span aria-hidden>{r.count}</span>
              </button>
            </li>
          ))}
        </ul>
      ) : null}
      {picking ? (
        <div role="group" aria-label="Pick any emoji reaction" className="flex max-w-[280px] flex-wrap items-center gap-1 rounded-xl bg-bg-surface p-1.5 shadow-[var(--raised-m)]">
          {EXTENDED_REACTIONS.map((emoji) => (
            <button key={emoji} type="button" aria-label={`React ${emoji}`} onClick={() => react(emoji)} className="inline-flex size-8 items-center justify-center rounded-full hover:bg-bg-subtle">
              <span aria-hidden>{emoji}</span>
            </button>
          ))}
          <form
            method="post"
            className="flex w-full items-center gap-1 border-t border-border-muted pt-1"
            onSubmit={(e) => {
              e.preventDefault();
              const val = customEmoji.trim();
              if (isSingleEmoji(val)) {
                setCustomEmoji("");
                react(val);
              } else {
                setError("Enter any single emoji.");
              }
            }}
          >
            <Input
              aria-label="Custom emoji"
              value={customEmoji}
              onChange={(e) => setCustomEmoji(e.target.value)}
              placeholder="Any emoji…"
              maxLength={16}
              className="h-8 flex-1 text-caption"
            />
            <Button type="submit" size="sm" variant="ghost">
              Add
            </Button>
          </form>
        </div>
      ) : null}
      <div className="flex flex-wrap items-center gap-x-1 gap-y-1 text-caption text-text-secondary">
        {sent ? (
          <time dateTime={m.createdAt} className="inline-flex min-h-7 items-center px-1">
            {m.timeLabel}
          </time>
        ) : null}
        {sent && m.edited ? <span className="inline-flex min-h-7 items-center">· edited</span> : null}
        {sent && m.pinned ? (
          <span className="inline-flex min-h-7 items-center gap-0.5">
            · <PushPin aria-hidden weight="fill" className="size-3" /> pinned
          </span>
        ) : null}
        {sent && seen ? (
          <span className="inline-flex min-h-7 items-center" data-testid="seen">
            · Seen
          </span>
        ) : sent && delivered ? (
          <span className="inline-flex min-h-7 items-center" data-testid="delivered">
            · Delivered
          </span>
        ) : sent && mine && isLastMine ? (
          <span className="inline-flex min-h-7 items-center" data-testid="sent">
            · Sent
          </span>
        ) : null}
        {m.status === "sending" ? (
          <span role="status" data-testid="message-status" className="inline-flex min-h-7 items-center px-1">
            Sending…
          </span>
        ) : null}
        {m.status === "failed" ? (
          <>
            <span role="status" data-testid="message-status" className="inline-flex min-h-7 items-center px-1 text-text-error">
              Not sent yet
            </span>
            <button
              type="button"
              onClick={onRetry}
              className="inline-flex min-h-7 min-w-7 items-center justify-center gap-1 rounded-md px-2 font-medium text-text-primary underline underline-offset-4 hover:bg-bg-subtle"
            >
              <ArrowClockwise aria-hidden weight="bold" className="size-3.5" /> Retry
            </button>
            <button
              type="button"
              onClick={onDiscard}
              className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 text-text-secondary underline-offset-4 hover:bg-bg-subtle hover:text-text-primary hover:underline"
            >
              Discard
            </button>
          </>
        ) : null}
        {sent && !editing ? (
          <>
            <button
              type="button"
              className="inline-flex min-h-7 min-w-7 items-center justify-center gap-1 rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary"
              onClick={onReply}
            >
              <ArrowBendUpLeft aria-hidden weight="bold" className="size-3" /> Reply
            </button>
            <button
              type="button"
              aria-expanded={picking}
              className="inline-flex min-h-7 min-w-7 items-center justify-center gap-1 rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary"
              onClick={() => setPicking((v) => !v)}
            >
              <Smiley aria-hidden weight="bold" className="size-3" /> React
            </button>
            {m.body ? (
              <button
                type="button"
                className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary"
                onClick={() => {
                  void navigator.clipboard?.writeText(m.body);
                  toast({ title: "Copied message.", tone: "info" });
                }}
              >
                Copy
              </button>
            ) : null}
            {canPin ? (
              <button
                type="button"
                disabled={pending}
                className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary disabled:opacity-50"
                onClick={() =>
                  startTransition(async () => {
                    const result = await pinMessage(threadId, m.id, !m.pinned);
                    if (result.ok) onPinned(result.data);
                    else setError(result.message);
                  })
                }
              >
                {m.pinned ? "Unpin" : "Pin"}
              </button>
            ) : null}
          </>
        ) : null}
        {!mine && sent && !editing ? (
          <>
            <ReportButton
              targetType="message"
              targetId={m.id}
              earlier={earlier}
              compact
              className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary"
            />
            {canModerate ? (
              <>
                <button
                  type="button"
                  disabled={pending}
                  className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-error disabled:opacity-50"
                  onClick={() =>
                    startTransition(async () => {
                      const res = await moderateThread(threadId, "remove_message", { messageId: m.id });
                      if (res.ok) toast({ title: "Message removed.", tone: "info" });
                      else setError(res.message);
                    })
                  }
                >
                  Remove
                </button>
                <button
                  type="button"
                  disabled={pending}
                  className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary disabled:opacity-50"
                  onClick={() =>
                    startTransition(async () => {
                      const res = await moderateThread(threadId, "mute_member", { userId: m.senderId, hours: 24 });
                      if (res.ok) toast({ title: "Member muted in this chat for 24 hours.", tone: "info" });
                      else setError(res.message);
                    })
                  }
                >
                  Mute 24h
                </button>
              </>
            ) : null}
          </>
        ) : null}
        {mine && sent && !editing ? (
          <>
            {m.body ? (
              <button
                type="button"
                className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary"
                onClick={() => setEditing(true)}
              >
                Edit
              </button>
            ) : null}
            <button
              type="button"
              className="inline-flex min-h-7 min-w-7 items-center justify-center rounded-md px-2 hover:bg-bg-subtle hover:text-text-primary"
              onClick={() => {
                setError(null);
                setPendingDelete(true);
                deleteTimer.current = setTimeout(() => {
                  deleteTimer.current = null;
                  startTransition(async () => {
                    const result = await deleteMessage(m.id);
                    if (!result.ok) {
                      setPendingDelete(false);
                      setError(result.message);
                    }
                  });
                }, 4000);
                toast({
                  title: "Message deleted",
                  tone: "info",
                  duration: 4000,
                  undo: {
                    label: "Undo",
                    onUndo: () => {
                      if (deleteTimer.current) {
                        clearTimeout(deleteTimer.current);
                        deleteTimer.current = null;
                      }
                      setPendingDelete(false);
                    },
                  },
                });
              }}
            >
              Delete
            </button>
          </>
        ) : null}
      </div>
      {error ? <FieldError>{error}</FieldError> : null}
    </>
  );
}

function LinkPreview({ link }: { link: ChatLink }) {
  return (
    <a
      href={link.url}
      target="_blank"
      rel="noopener noreferrer nofollow ugc"
      className="mt-1 flex flex-col gap-0.5 rounded-md border border-border-default bg-bg-surface p-2 hover:border-border-strong"
      data-testid="chat-link-preview"
    >
      {link.siteName ? <span className="text-caption text-text-secondary">{link.siteName}</span> : null}
      <span className="line-clamp-2 text-body-sm font-semibold">{link.title ?? link.url}</span>
      {link.description ? <span className="line-clamp-2 text-caption text-text-secondary">{link.description}</span> : null}
    </a>
  );
}

function Composer({
  threadId,
  allowImage = true,
  onSend,
  onTyping,
  replyTo,
  replyName,
  onCancelReply,
}: {
  threadId: string;
  allowImage?: boolean;
  onSend: (body: string, image: File | null) => Promise<unknown>;
  onTyping: () => void;
  replyTo: ReplyTarget | null;
  replyName: string | null;
  onCancelReply: () => void;
}) {
  const id = useId();
  const draftKey = `skilient:draft:${threadId}`;
  const fileInput = useRef<HTMLInputElement>(null);
  const textRef = useRef<HTMLTextAreaElement>(null);
  const [text, setText] = useState(() => {
    if (typeof window === "undefined") return "";
    try {
      return window.localStorage.getItem(draftKey) ?? "";
    } catch {
      return "";
    }
  });
  const [image, setImage] = useState<{ file: File; url: string } | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [preparing, setPreparing] = useState(false);

  useEffect(() => {
    if (replyTo) textRef.current?.focus();
  }, [replyTo]);

  // Persist per-thread draft (scope 9.1).
  useEffect(() => {
    try {
      if (text) window.localStorage.setItem(draftKey, text);
      else window.localStorage.removeItem(draftKey);
    } catch {
      /* ignore storage errors */
    }
  }, [draftKey, text]);

  const attachFile = async (f: File) => {
    if (!allowImage) {
      setError("You can send images once your message request is accepted.");
      return;
    }
    setPreparing(true);
    try {
      const [prepared] = await prepareImages([], [f], 1);
      setImage({ file: prepared, url: URL.createObjectURL(prepared) });
    } catch (err) {
      setError(err instanceof Error ? err.message : "That image couldn't be added.");
    } finally {
      setPreparing(false);
      if (fileInput.current) fileInput.current.value = "";
    }
  };

  const submit = () => {
    const body = text;
    if (!body.trim() && !image) return;
    setText("");
    try {
      window.localStorage.removeItem(draftKey);
    } catch {
      /* ignore */
    }
    const img = image?.file ?? null;
    if (image) URL.revokeObjectURL(image.url);
    setImage(null);
    setError(null);
    void onSend(body, img);
  };

  return (
    <form method="post"
      className="flex flex-col gap-2 border-t border-border-muted p-3"
      onDragOver={(e) => {
        if (allowImage) e.preventDefault();
      }}
      onDrop={(e) => {
        if (!allowImage) return;
        const f = e.dataTransfer.files?.[0];
        if (f && f.type.startsWith("image/")) {
          e.preventDefault();
          void attachFile(f);
        }
      }}
      onSubmit={(e) => {
        e.preventDefault();
        submit();
      }}
    >
      {replyTo ? (
        <div className="flex items-start justify-between gap-2 rounded-md border-l-2 border-primary bg-bg-subtle px-3 py-2" data-testid="replying-to">
          <span className="min-w-0 text-caption">
            <span className="font-semibold">Replying to {replyName}</span>
            <span className="line-clamp-1 text-text-secondary">{replyTo.excerpt}</span>
          </span>
          <button type="button" aria-label="Cancel reply" onClick={onCancelReply} className="inline-flex size-7 items-center justify-center rounded-full hover:bg-bg-muted">
            <X aria-hidden weight="bold" className="size-3.5" />
          </button>
        </div>
      ) : null}
      {image ? (
        <div className="relative w-24">
          {/* eslint-disable-next-line @next/next/no-img-element -- local preview */}
          <img src={image.url} alt="" className="aspect-square w-24 rounded-md object-cover" />
          <button
            type="button"
            aria-label="Remove image"
            onClick={() => {
              URL.revokeObjectURL(image.url);
              setImage(null);
            }}
            className="absolute top-1 right-1 inline-flex size-7 items-center justify-center rounded-full bg-bg-page/90 focus-visible:outline-2 focus-visible:outline-focus-ring"
          >
            <X aria-hidden weight="bold" className="size-4" />
          </button>
        </div>
      ) : null}
      {error ? <FieldError>{error}</FieldError> : null}
      <div className="flex items-end gap-2">
        <input
          ref={fileInput}
          type="file"
          accept="image/jpeg,image/png,image/webp"
          className="sr-only"
          tabIndex={-1}
          aria-label="Attach an image"
          data-testid="chat-image"
          onChange={(e) => {
            const f = e.target.files?.[0];
            if (f) void attachFile(f);
          }}
        />
        {allowImage ? (
          <Button type="button" variant="ghost" size="sm" aria-label="Add an image" loading={preparing} onClick={() => fileInput.current?.click()}>
            <ImageSquare aria-hidden weight="bold" className="size-5" />
          </Button>
        ) : null}
        <label htmlFor={id} className="sr-only">
          Message
        </label>
        <Textarea
          ref={textRef}
          id={id}
          value={text}
          onChange={(e) => {
            setText(e.target.value);
            if (e.target.value) onTyping();
          }}
          onPaste={(e) => {
            if (!allowImage) return;
            const item = [...e.clipboardData.items].find((x) => x.type.startsWith("image/"));
            const f = item?.getAsFile();
            if (f) {
              e.preventDefault();
              void attachFile(f);
            }
          }}
          onKeyDown={(e) => {
            if (e.key === "Enter" && !e.shiftKey && !e.nativeEvent.isComposing) {
              e.preventDefault();
              submit();
            }
            if (e.key === "Escape" && replyTo) onCancelReply();
          }}
          rows={1}
          maxLength={10000}
          placeholder="Write a message"
          className="min-h-[44px] flex-1 resize-none"
        />
        <Button type="submit" aria-label="Send" disabled={preparing}>
          <PaperPlaneRight aria-hidden weight="bold" className="size-5" />
        </Button>
      </div>
    </form>
  );
}
