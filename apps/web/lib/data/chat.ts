import "server-only";

import type { Message, Reaction as ProtoReaction, Thread } from "@skilient/contracts/messaging/v1/messaging_pb";
import { getSharedPreviews, type SharedPreview } from "@/lib/data/share";
import { clockTime, shortTime } from "@/lib/format/time";
import { messaging } from "@/lib/services/messaging";
import { people } from "@/lib/services/people";
import { reasonOf } from "@/lib/services/refusals";
import { publicImageUrl } from "@/lib/storage";

/**
 * Chat reads (PRD 5.9), from messaging (W13). Every read returns only threads the caller is in; images come
 * back as short-lived links messaging signs for the thread's members, because chat-media is private.
 */

export interface ThreadRow {
  id: string;
  type: "dm" | "group" | "event" | "society";
  title: string;
  username: string | null;
  avatarUrl: string | null;
  ventureId: string | null;
  eventId: string | null;
  societyId: string | null;
  readOnlyAfter: string | null;
  readOnly: boolean;
  canModerate: boolean;
  requestState: "" | "pending" | "accepted" | "declined";
  requestIncoming: boolean;
  pinnedAt: string | null;
  archivedAt: string | null;
  otherDeliveredAt: string | null;
  otherReadAt: string | null;
  otherId: string | null;
  lastMessage: string | null;
  lastSenderIsMe: boolean;
  timeLabel: string;
  unread: number;
  muted: boolean;
}

function toThread(t: Thread): ThreadRow {
  const type: ThreadRow["type"] =
    t.type === "group" || t.type === "event" || t.type === "society" ? t.type : "dm";
  const fallbackTitle =
    type === "group"
      ? "Venture chat"
      : type === "event"
        ? "Event chat"
        : type === "society"
          ? "Society chat"
          : "Deleted account";
  return {
    id: t.id,
    type,
    // The other member of a DM may have deleted their account: messaging never sends an empty title.
    title: t.title || fallbackTitle,
    username: t.username || null,
    avatarUrl: publicImageUrl("avatars", t.avatarPath || null),
    ventureId: t.ventureId || null,
    eventId: t.eventId || null,
    societyId: t.societyId || null,
    readOnlyAfter: t.readOnlyAfter || null,
    readOnly: type === "event" && Boolean(t.readOnlyAfter) && new Date(t.readOnlyAfter).getTime() <= Date.now(),
    canModerate: t.canModerate,
    requestState:
      t.requestState === "pending" || t.requestState === "accepted" || t.requestState === "declined" ? t.requestState : "",
    requestIncoming: t.requestIncoming,
    pinnedAt: t.pinnedAt || null,
    archivedAt: t.archivedAt || null,
    otherDeliveredAt: t.otherDeliveredAt || null,
    otherReadAt: t.otherReadAt || null,
    otherId: t.otherId || null,
    lastMessage: t.lastMessage || null,
    lastSenderIsMe: t.lastSenderIsMe,
    timeLabel: t.lastMessageAt ? shortTime(t.lastMessageAt) : "",
    unread: t.unread,
    muted: t.muted,
  };
}

export async function getThreads(): Promise<ThreadRow[]> {
  const r = await (await messaging()).myThreads({});
  return r.threads.map(toThread);
}

export interface ChatPerson {
  userId: string;
  name: string;
  username: string | null;
  avatarUrl: string | null;
  blocked: boolean;
  isMe: boolean;
}

export interface Reaction {
  emoji: string;
  count: number;
  mine: boolean;
}

export interface ChatLink {
  url: string;
  title: string | null;
  description: string | null;
  siteName: string | null;
}

export interface ChatMessage {
  id: string;
  senderId: string;
  body: string;
  imageUrl: string | null;
  imageWidth: number | null;
  imageHeight: number | null;
  createdAt: string;
  timeLabel: string;
  edited: boolean;
  deleted: boolean;
  replyTo: { id: string; senderId: string | null; excerpt: string } | null;
  reactions: Reaction[];
  pinned: boolean;
  link: ChatLink | null;
  /** A shared post (PRD 5.34), built for the reader; unavailable when they can't see it. */
  shared: SharedPreview | null;
}

export interface ChatPin {
  messageId: string;
  senderId: string;
  excerpt: string;
}

export interface ThreadView {
  thread: ThreadRow;
  people: ChatPerson[];
  messages: ChatMessage[];
  hasOlder: boolean;
  pins: ChatPin[];
  /** DMs with receipts on both sides: when the other person last read the thread. */
  receipt: string | null;
  /** The caller's own read-receipts setting. */
  readReceipts: boolean;
  /** The venture owner may pin in the team chat. */
  canPin: boolean;
}

export const toReactions = (value: readonly ProtoReaction[]): Reaction[] => value.map((r) => ({ emoji: r.emoji, count: r.count, mine: r.mine }));

function toLink(m: Message): ChatLink | null {
  const l = m.link;
  return l?.url ? { url: l.url, title: l.title || null, description: l.description || null, siteName: l.siteName || null } : null;
}

export async function getPins(threadId: string): Promise<ChatPin[]> {
  const r = await (await messaging()).threadPins({ threadId });
  return r.pins.map((p) => ({ messageId: p.messageId, senderId: p.senderId, excerpt: p.excerpt }));
}

const PAGE = 50;

/** Signed links for chat images of one thread (messaging checks the reader is a member and the paths are the thread's). */
export async function signChatImages(threadId: string, paths: string[]): Promise<Map<string, string>> {
  if (!paths.length) return new Map();
  const r = await (await messaging()).imageLinks({ threadId, paths });
  return new Map(r.links.map((l) => [l.path, l.url]));
}

/** One thread for /chat/[id], or null when the caller isn't in it (or the DM is closed). */
export async function getThread(id: string, before: string | null = null): Promise<ThreadView | null> {
  if (!/^[0-9a-f-]{36}$/.test(id)) return null;
  const m = await messaging();
  const found = await m.getThread({ threadId: id }).catch((e: unknown) => {
    if (reasonOf(e, "messaging") === "not_in_chat") return null;
    throw e;
  });
  if (!found?.thread) return null;
  const row = toThread(found.thread);
  const [crew, msgs, receipt, me, pins] = await Promise.all([
    m.threadPeople({ threadId: id }),
    m.threadMessages({ threadId: id, before: before ?? "", limit: PAGE }),
    m.dmReceipt({ threadId: id }),
    (await people()).getMyProfile({}),
    row.type !== "dm" ? getPins(id) : Promise.resolve([]),
  ]);
  if (!crew.people.length) return null;
  const rows = msgs.messages;
  const [signed, previews] = await Promise.all([
    signChatImages(id, rows.map((x) => x.media?.path).filter((p): p is string => Boolean(p))),
    getSharedPreviews(rows.map((x) => x.sharedPostId).filter(Boolean)),
  ]);
  return {
    thread: row,
    people: crew.people.map((p) => ({
      userId: p.userId,
      name: p.name,
      username: p.username || null,
      avatarUrl: publicImageUrl("avatars", p.avatarPath || null),
      blocked: p.blocked,
      isMe: p.isMe,
    })),
    messages: rows
      .map(
        (x): ChatMessage => ({
          id: x.id,
          senderId: x.senderId,
          body: x.body,
          imageUrl: x.media ? (signed.get(x.media.path) ?? null) : null,
          imageWidth: x.media?.width ?? null,
          imageHeight: x.media?.height ?? null,
          createdAt: x.createdAt,
          timeLabel: clockTime(x.createdAt),
          edited: x.editedAt !== "",
          deleted: x.deleted,
          replyTo: x.replyToId ? { id: x.replyToId, senderId: x.replySenderId || null, excerpt: x.replyExcerpt || "Earlier message" } : null,
          reactions: toReactions(x.reactions),
          pinned: x.pinned,
          link: toLink(x),
          shared: x.shared ? ((x.sharedPostId ? previews.get(x.sharedPostId) : null) ?? { available: false as const }) : null,
        }),
      )
      .reverse(),
    hasOlder: rows.length === PAGE,
    pins,
    receipt: receipt.readAt || null,
    readReceipts: me.readReceipts,
    canPin: found.canPin,
  };
}

export async function getVentureChatId(ventureId: string): Promise<string | null> {
  const r = await (await messaging()).ventureChat({ ventureId });
  return r.threadId || null;
}

export async function getEventChatId(eventId: string): Promise<string | null> {
  const r = await (await messaging()).eventChat({ eventId });
  return r.threadId || null;
}

export async function getSocietyChatId(societyId: string): Promise<string | null> {
  const r = await (await messaging()).societyChat({ societyId });
  return r.threadId || null;
}

export async function getUnreadChatCount(): Promise<number> {
  return (await (await messaging()).unreadChatCount({})).count;
}

export type DmPolicy = "everyone" | "university" | "friends";

export async function getChatSettings(): Promise<{ readReceipts: boolean; dmPolicy: DmPolicy; showActive: boolean }> {
  const p = await (await people()).getMyProfile({});
  const dmPolicy: DmPolicy = p.dmPolicy === "everyone" || p.dmPolicy === "friends" ? p.dmPolicy : "university";
  return { readReceipts: p.readReceipts, dmPolicy, showActive: p.showActive };
}
