"use server";

import type { Route } from "next";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { isSingleEmoji } from "@/lib/chat/constants";
import { getPins, getThread, signChatImages, toReactions, type ChatMessage, type ChatPin, type Reaction } from "@/lib/data/chat";
import { clockTime, shortTime } from "@/lib/format/time";
import { storeImages } from "@/lib/images/store-images";
import { NO_SESSION, serviceAction } from "@/lib/services/action";
import { messaging } from "@/lib/services/messaging";
import { people } from "@/lib/services/people";
import { viewerId } from "@/lib/services/server";

/**
 * Chat (PRD 5.9, 5.28) through messaging (W13). Membership, blocks and the 30-a-minute limit are messaging's;
 * images are re-encoded here (EXIF/GPS stripped) and stored through media in the private chat-media bucket,
 * under the thread, and messaging checks each one is the sender's before it attaches it.
 */

const uuid = z.uuid();

/** Profile "Message": opens (or creates) the DM and goes there. */
export async function openDm(username: string): Promise<ActionResult> {
  const ctx = await actionContext("chat.open_dm");
  const parsed = z.string().trim().toLowerCase().regex(/^[a-z0-9_]{3,30}$/).safeParse(username);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That person doesn't exist.");
  }
  const result = await serviceAction(ctx, async () => (await (await messaging()).getOrCreateDm({ username: parsed.data })).threadId);
  if (!result.ok) return result;
  redirect(`/chat/${result.data}` as Route);
}

export interface SentMessage {
  id: string;
  createdAt: string;
  timeLabel: string;
  imageUrl: string | null;
}

export async function sendMessage(formData: FormData): Promise<ActionResult<SentMessage>> {
  const ctx = await actionContext("chat.send");
  const parsed = z
    .object({ thread: uuid, body: z.string().max(10_000, "Messages are up to 10,000 characters."), replyTo: uuid.nullable() })
    .safeParse({ thread: formData.get("threadId"), body: formData.get("body") ?? "", replyTo: formData.get("replyTo") || null });
  const image = formData.get("image");
  const file = image instanceof File && image.size > 0 ? image : null;
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Write a message.");
  }
  if (!parsed.data.body.trim() && !file) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Write a message or add an image.");
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return NO_SESSION;
  }
  const thread = parsed.data.thread;

  let media: { path: string; width: number; height: number } | null = null;
  if (file) {
    const stored = await storeImages([file], { bucket: "chat-media", folder: thread, max: 1 });
    if (!stored.ok) {
      ctx.done(stored.code === "upload_failed" ? "error" : "refused", { error_code: stored.code, user_id: userId });
      return fail(stored.code, stored.code === "upload_failed" ? "Couldn't send the image. Try again." : stored.message, { requestId: ctx.requestId });
    }
    media = stored.images[0]!;
  }
  return serviceAction(
    ctx,
    async () => {
      const sent = await (await messaging()).sendMessage({ threadId: thread, body: parsed.data.body, media: media ?? undefined, replyToId: parsed.data.replyTo ?? "" });
      const signed = media ? await signChatImages(thread, [media.path]).catch(() => new Map<string, string>()) : new Map<string, string>();
      const now = new Date().toISOString();
      return { id: sent.messageId, createdAt: now, timeLabel: clockTime(now), imageUrl: media ? (signed.get(media.path) ?? null) : null };
    },
    { wording: { chat_rate_limited: "You're sending messages too fast. Wait a moment." } },
  );
}

export async function editMessage(messageId: string, body: string): Promise<ActionResult> {
  const ctx = await actionContext("chat.edit");
  const parsed = z.object({ id: uuid, body: z.string().max(10_000) }).safeParse({ id: messageId, body });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Messages are up to 10,000 characters.");
  }
  return serviceAction(ctx, async () => {
    await (await messaging()).editMessage({ messageId: parsed.data.id, body: parsed.data.body });
    return null;
  });
}

export async function deleteMessage(messageId: string): Promise<ActionResult> {
  const ctx = await actionContext("chat.delete");
  if (!uuid.safeParse(messageId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That message doesn't exist.");
  }
  // The image goes when messaging's `message.deleted` reaches media; web removes nothing.
  return serviceAction(ctx, async () => {
    await (await messaging()).deleteMessage({ messageId });
    return null;
  });
}

/** Returns what is still unread in the reader's other chats (the Chat badge). */
export async function markThreadRead(threadId: string): Promise<ActionResult<number>> {
  const ctx = await actionContext("chat.read");
  if (!uuid.safeParse(threadId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That chat doesn't exist.");
  }
  return serviceAction(ctx, async () => (await (await messaging()).markThreadRead({ threadId })).unreadTotal);
}

export async function muteThread(threadId: string, hours: number): Promise<ActionResult> {
  const ctx = await actionContext("chat.mute");
  const parsed = z.object({ id: uuid, hours: z.number().int().min(0).max(8760) }).safeParse({ id: threadId, hours });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose how long to mute.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await messaging()).muteThread({ threadId: parsed.data.id, hours: parsed.data.hours });
      return null;
    },
    { revalidate: ["/chat"] },
  );
}

/** Signed links for images that arrived live (messaging checks the reader is a member and the paths are the thread's). */
export async function signImages(threadId: string, paths: string[]): Promise<ActionResult<Record<string, string>>> {
  const ctx = await actionContext("chat.sign");
  const parsed = z
    .object({ thread: uuid, paths: z.array(z.string().regex(/^[0-9a-f-]{36}\/[0-9a-f-]{36}\.webp$/)).min(1).max(20) })
    .safeParse({ thread: threadId, paths });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Nothing to show.");
  }
  return serviceAction(ctx, async () => Object.fromEntries(await signChatImages(parsed.data.thread, parsed.data.paths)));
}

async function readReactions(ids: string[]): Promise<Record<string, Reaction[]>> {
  const r = await (await messaging()).reactionSummary({ messageIds: ids });
  return Object.fromEntries(r.messages.map((m) => [m.messageId, toReactions(m.reactions)]));
}

/** Adds, switches or takes back any single emoji reaction (part 5, Ahmed Q32); returns the message's reactions after. */
export async function toggleReaction(messageId: string, emoji: string): Promise<ActionResult<Reaction[]>> {
  const ctx = await actionContext("chat.react");
  const parsed = z.object({ id: uuid, emoji: z.string().refine(isSingleEmoji, "Pick a single emoji.") }).safeParse({ id: messageId, emoji });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Pick a single emoji.");
  }
  return serviceAction(ctx, async () => {
    await (await messaging()).toggleReaction({ messageId: parsed.data.id, emoji: parsed.data.emoji });
    return (await readReactions([parsed.data.id]))[parsed.data.id] ?? [];
  });
}

/** Fresh reactions after another member's change (the live ping). */
export async function loadReactions(messageIds: string[]): Promise<ActionResult<Record<string, Reaction[]>>> {
  const ctx = await actionContext("chat.reactions");
  const parsed = z.array(uuid).min(1).max(50).safeParse(messageIds);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Nothing to show.");
  }
  return serviceAction(ctx, () => readReactions(parsed.data));
}

/** Venture owner: pin or unpin a team-chat message (up to 3). Returns the pins after. */
export async function pinMessage(threadId: string, messageId: string, pin: boolean): Promise<ActionResult<ChatPin[]>> {
  const ctx = await actionContext("chat.pin");
  const parsed = z.object({ thread: uuid, id: uuid, pin: z.boolean() }).safeParse({ thread: threadId, id: messageId, pin });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That message doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await messaging()).pinMessage({ messageId: parsed.data.id, pin: parsed.data.pin });
    return getPins(parsed.data.thread);
  });
}

export async function loadPins(threadId: string): Promise<ActionResult<ChatPin[]>> {
  const ctx = await actionContext("chat.pins");
  if (!uuid.safeParse(threadId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That chat doesn't exist.");
  }
  return serviceAction(ctx, () => getPins(threadId));
}

/** The other person's read mark in a DM, only when both have receipts on (messaging checks). */
export async function loadReceipt(threadId: string): Promise<ActionResult<string | null>> {
  const ctx = await actionContext("chat.receipt");
  if (!uuid.safeParse(threadId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That chat doesn't exist.");
  }
  return serviceAction(ctx, async () => (await (await messaging()).dmReceipt({ threadId })).readAt || null);
}

export async function setReadReceipts(on: boolean): Promise<ActionResult> {
  const ctx = await actionContext("chat.read_receipts");
  if (typeof on !== "boolean") {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose on or off.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await people()).setReadReceipts({ on });
      return null;
    },
    { revalidate: ["/settings/chat"] },
  );
}

/** Updates Settings -> Chat preferences: who can message me, show active presence, and read receipts (part 5). */
export async function setChatPrefs(input: {
  dmPolicy?: "everyone" | "university" | "friends";
  showActive?: boolean;
  readReceipts?: boolean;
}): Promise<ActionResult> {
  const ctx = await actionContext("chat.prefs");
  const parsed = z
    .object({
      dmPolicy: z.enum(["everyone", "university", "friends"]).optional(),
      showActive: z.boolean().optional(),
      readReceipts: z.boolean().optional(),
    })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid chat setting.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await people()).setChatPrefs({
        dmPolicy: parsed.data.dmPolicy ?? "",
        ...(parsed.data.showActive === undefined ? {} : { showActive: parsed.data.showActive }),
        ...(parsed.data.readReceipts === undefined ? {} : { readReceipts: parsed.data.readReceipts }),
      });
      return null;
    },
    { revalidate: ["/settings/chat"] },
  );
}

/** Accept or decline an incoming DM message request (part 5). */
export async function respondDmRequest(threadId: string, accept: boolean): Promise<ActionResult> {
  const ctx = await actionContext("chat.respond_request");
  if (!uuid.safeParse(threadId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That request doesn't exist.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await messaging()).respondDmRequest({ threadId, accept });
      return null;
    },
    { revalidate: ["/chat", `/chat/${threadId}`] },
  );
}

/** Mark messages delivered for the viewer (part 5). */
export async function markThreadDelivered(threadId: string): Promise<ActionResult> {
  const ctx = await actionContext("chat.delivered");
  if (!uuid.safeParse(threadId).success) return fail("invalid_input", "That chat doesn't exist.");
  return serviceAction(ctx, async () => {
    await (await messaging()).markThreadDelivered({ threadId });
    return null;
  });
}

/** Pin (up to 3) or unpin a chat in the inbox (part 5). */
export async function pinThread(threadId: string, pin: boolean): Promise<ActionResult> {
  const ctx = await actionContext("chat.pin_thread");
  if (!uuid.safeParse(threadId).success) return fail("invalid_input", "That chat doesn't exist.");
  return serviceAction(
    ctx,
    async () => {
      await (await messaging()).pinThread({ threadId, pin });
      return null;
    },
    { revalidate: ["/chat"] },
  );
}

/** Archive or unarchive a chat in the inbox (part 5). */
export async function archiveThread(threadId: string, archive: boolean): Promise<ActionResult> {
  const ctx = await actionContext("chat.archive_thread");
  if (!uuid.safeParse(threadId).success) return fail("invalid_input", "That chat doesn't exist.");
  return serviceAction(
    ctx,
    async () => {
      await (await messaging()).archiveThread({ threadId, archive });
      return null;
    },
    { revalidate: ["/chat"] },
  );
}

export interface ChatSearchHit {
  messageId: string;
  threadId: string;
  threadTitle: string;
  senderName: string;
  excerpt: string;
  timeLabel: string;
}

/** Search your chats, or one thread (whole words and prefixes, newest first, up to 30). */
export async function searchChats(query: string, threadId?: string): Promise<ActionResult<ChatSearchHit[]>> {
  const ctx = await actionContext("chat.search");
  const parsed = z.object({ q: z.string().trim().min(2).max(100), thread: uuid.optional() }).safeParse({ q: query, thread: threadId });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Type at least 2 letters.");
  }
  return serviceAction(ctx, async () => {
    const r = await (await messaging()).searchChats({ q: parsed.data.q, threadId: parsed.data.thread ?? "" });
    return r.hits.map((h) => ({
      messageId: h.messageId,
      threadId: h.threadId,
      threadTitle: h.threadTitle,
      senderName: h.senderName,
      excerpt: h.excerpt,
      timeLabel: shortTime(h.createdAt),
    }));
  });
}

/** The thread's newest messages, for a tab catching up after its live subscription starts (W13). */
export async function loadLatestMessages(threadId: string): Promise<ActionResult<ChatMessage[]>> {
  const ctx = await actionContext("chat.latest");
  if (!/^[0-9a-f-]{36}$/.test(threadId)) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That chat doesn't exist.");
  }
  return serviceAction(ctx, async () => (await getThread(threadId))?.messages ?? []);
}

/** Leave an event chat (keeps event registration intact). */
export async function leaveThread(threadId: string): Promise<ActionResult> {
  const ctx = await actionContext("chat.leave");
  if (!uuid.safeParse(threadId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That chat doesn't exist.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await messaging()).leaveThread({ threadId });
      return null;
    },
    { revalidate: ["/chat"] },
  );
}

/** Event host or society officer moderation in event/society chats. */
export async function moderateThread(
  threadId: string,
  action: "remove_message" | "mute_member" | "unmute_member",
  opts: { messageId?: string; userId?: string; hours?: number },
): Promise<ActionResult> {
  const ctx = await actionContext("chat.moderate");
  const parsed = z
    .object({
      threadId: uuid,
      action: z.enum(["remove_message", "mute_member", "unmute_member"]),
      messageId: uuid.optional(),
      userId: uuid.optional(),
      hours: z.number().int().min(0).max(8760).optional(),
    })
    .safeParse({ threadId, action, ...opts });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid moderation request.");
  }
  return serviceAction(ctx, async () => {
    await (await messaging()).moderateThread({
      threadId: parsed.data.threadId,
      action: parsed.data.action,
      messageId: parsed.data.messageId ?? "",
      userId: parsed.data.userId ?? "",
      hours: parsed.data.hours ?? 0,
    });
    return null;
  });
}
