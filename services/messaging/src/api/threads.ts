import { create } from "@bufbuild/protobuf";
import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import {
  ArchiveThreadRequestSchema,
  ArchiveThreadResponseSchema,
  CloseThreadRequestSchema,
  CloseThreadResponseSchema,
  GetOrCreateDmRequestSchema,
  GetOrCreateDmResponseSchema,
  LeaveThreadRequestSchema,
  LeaveThreadResponseSchema,
  MarkThreadDeliveredRequestSchema,
  MarkThreadDeliveredResponseSchema,
  MarkThreadReadRequestSchema,
  MarkThreadReadResponseSchema,
  MessagingService,
  ModerateThreadRequestSchema,
  ModerateThreadResponseSchema,
  MuteThreadRequestSchema,
  MuteThreadResponseSchema,
  OpenContactThreadRequestSchema,
  OpenContactThreadResponseSchema,
  PinThreadRequestSchema,
  PinThreadResponseSchema,
  RespondDmRequestRequestSchema,
  RespondDmRequestResponseSchema,
} from "@skilient/contracts/messaging/v1/messaging_pb";
import { z } from "zod";
import type { ApiDeps } from "../deps";
import { refused } from "../refusals";
import { dmBlocked, isMember } from "../store/db";
import { archiveThread, closeThread, dmReceipt, eventChat, getOrCreateDm, leaveThread, markThreadDelivered, markThreadRead, moderateThread, muteThread, myThreads, openContactThread, pinThread, respondDmRequest, societyChat, threadPeople, unreadChatCount, ventureChat, type ThreadRow } from "../store/threads";
import { iso, meOf, onward, parse, Uuid, write } from "./util";

/** Threads: DMs, the chat list, the badge, team chats, people, mute, read marks; and market's contact DMs. */
export function threadsApi(deps: ApiDeps): Partial<ServiceImpl<typeof MessagingService>> {
  const { sql } = deps;
  /** The chat-list rows as messages: names and avatars from people (one batch call), team chat titles from work (one), org labels from market (one). */
  const threadMessages = async (rows: ThreadRow[], ctx: HandlerContext) => {
    const others = [...new Set(rows.map((r) => r.other_id).filter((x): x is string => x !== null))];
    const ventures = [...new Set(rows.map((r) => r.venture_id).filter((x): x is string => x !== null))];
    const orgIds = [...new Set(rows.map((r) => r.org_id).filter((x): x is string => x !== null))];
    const [people, titles, orgs] = await Promise.all([
      others.length ? deps.people.cards(others, onward(ctx)) : Promise.resolve(new Map()),
      ventures.length ? deps.ventures.titles(ventures, onward(ctx)) : Promise.resolve(new Map<string, string>()),
      orgIds.length && deps.orgs ? deps.orgs.names(orgIds, onward(ctx)).catch(() => new Map<string, string>()) : Promise.resolve(new Map<string, string>()),
    ]);
    return rows.map((r) => {
      const o = r.other_id ? people.get(r.other_id) : undefined;
      const orgName = r.org_id ? orgs.get(r.org_id) : undefined;
      const personName = o?.fullName ?? "Deleted account";
      return {
        id: r.id,
        type: r.type,
        title:
          r.type === "group"
            ? (titles.get(r.venture_id!) ?? "Venture chat")
            : r.type === "event"
              ? (r.title ?? "Event chat")
              : r.type === "society"
                ? (r.title ?? "Society chat")
                : orgName
                  ? `${personName} · ${orgName}`
                  : personName,
        username: r.other_visible ? (o?.username ?? "") : "",
        avatarPath: r.other_visible ? (o?.avatarPath ?? "") : "",
        ventureId: r.venture_id ?? "",
        lastMessage: r.last_message ?? "",
        lastMessageAt: iso(r.last_message_at),
        lastSenderIsMe: r.last_sender_is_me ?? false,
        unread: r.unread,
        muted: r.muted,
        eventId: r.event_id ?? "",
        societyId: r.society_id ?? "",
        readOnlyAfter: iso(r.read_only_after),
        canModerate: r.can_moderate,
        requestState: r.request_state || "",
        requestIncoming: r.request_incoming,
        pinnedAt: iso(r.pinned_at),
        archivedAt: iso(r.archived_at),
        otherDeliveredAt: iso(r.other_delivered_at),
        otherReadAt: iso(r.other_read_at),
        otherId: r.other_id ?? "",
      };
    });
  };
  return {
    async getOrCreateDm(req, ctx) {
      const username = parse(z.string().max(64), req.username).trim().toLowerCase();
      // The username's id from people, once, before the transaction.
      const other = meOf(ctx) && username ? ((await deps.people.resolve([username], onward(ctx))).get(username) ?? null) : null;
      return write(deps, ctx, GetOrCreateDmRequestSchema, GetOrCreateDmResponseSchema, req, async (tx) =>
        create(GetOrCreateDmResponseSchema, { threadId: await getOrCreateDm(tx, meOf(ctx), other) }),
      );
    },
    async myThreads(_req, ctx) {
      return { threads: await threadMessages(await myThreads(sql, meOf(ctx)), ctx) };
    },
    async getThread(req, ctx) {
      const me = meOf(ctx);
      const threadId = parse(Uuid, req.threadId);
      const [row] = await myThreads(sql, me, threadId);
      if (!row) throw refused("not_in_chat");
      const [thread] = await threadMessages([row], ctx);
      return { thread, canPin: row.can_pin };
    },
    async unreadChatCount(_req, ctx) {
      return { count: await unreadChatCount(sql, meOf(ctx)) };
    },
    async ventureChat(req, ctx) {
      return { threadId: (await ventureChat(sql, meOf(ctx), parse(Uuid, req.ventureId))) ?? "" };
    },
    async eventChat(req, ctx) {
      return { threadId: (await eventChat(sql, meOf(ctx), parse(Uuid, req.eventId))) ?? "" };
    },
    async societyChat(req, ctx) {
      return { threadId: (await societyChat(sql, meOf(ctx), parse(Uuid, req.societyId))) ?? "" };
    },
    async leaveThread(req, ctx) {
      const threadId = parse(Uuid, req.threadId);
      return write(deps, ctx, LeaveThreadRequestSchema, LeaveThreadResponseSchema, req, async (tx) => {
        await leaveThread(tx, meOf(ctx), threadId);
        return create(LeaveThreadResponseSchema);
      });
    },
    async moderateThread(req, ctx) {
      const p = parse(
        z.object({
          threadId: Uuid,
          action: z.enum(["remove_message", "mute_member", "unmute_member"]),
          messageId: z.union([z.literal(""), Uuid]),
          userId: z.union([z.literal(""), Uuid]),
          hours: z.number().int().min(0).max(87600),
        }),
        req,
      );
      return write(deps, ctx, ModerateThreadRequestSchema, ModerateThreadResponseSchema, req, async (tx) => {
        await moderateThread(tx, meOf(ctx), p.threadId, p.action, {
          messageId: p.messageId || undefined,
          userId: p.userId || undefined,
          hours: p.hours || undefined,
        });
        return create(ModerateThreadResponseSchema);
      });
    },
    async respondDmRequest(req, ctx) {
      const p = parse(z.object({ threadId: Uuid, accept: z.boolean() }), req);
      return write(deps, ctx, RespondDmRequestRequestSchema, RespondDmRequestResponseSchema, req, async (tx) => {
        await respondDmRequest(tx, meOf(ctx), p.threadId, p.accept);
        return create(RespondDmRequestResponseSchema);
      });
    },
    async markThreadDelivered(req, ctx) {
      const threadId = parse(Uuid, req.threadId);
      return write(deps, ctx, MarkThreadDeliveredRequestSchema, MarkThreadDeliveredResponseSchema, req, async (tx) => {
        await markThreadDelivered(tx, meOf(ctx), threadId);
        return create(MarkThreadDeliveredResponseSchema);
      });
    },
    async pinThread(req, ctx) {
      const p = parse(z.object({ threadId: Uuid, pin: z.boolean() }), req);
      return write(deps, ctx, PinThreadRequestSchema, PinThreadResponseSchema, req, async (tx) => {
        await pinThread(tx, meOf(ctx), p.threadId, p.pin);
        return create(PinThreadResponseSchema);
      });
    },
    async archiveThread(req, ctx) {
      const p = parse(z.object({ threadId: Uuid, archive: z.boolean() }), req);
      return write(deps, ctx, ArchiveThreadRequestSchema, ArchiveThreadResponseSchema, req, async (tx) => {
        await archiveThread(tx, meOf(ctx), p.threadId, p.archive);
        return create(ArchiveThreadResponseSchema);
      });
    },
    async threadPeople(req, ctx) {
      const me = meOf(ctx);
      const rows = await threadPeople(sql, me, parse(Uuid, req.threadId));
      const people = rows.length ? await deps.people.cards(rows.map((r) => r.user_id), onward(ctx)) : new Map();
      return {
        people: rows
          .map((r) => {
            const p = people.get(r.user_id);
            return {
              userId: r.user_id,
              name: r.blocked ? "Blocked member" : (p?.fullName ?? ""),
              username: r.visible ? (p?.username ?? "") : "",
              avatarPath: r.visible ? (p?.avatarPath ?? "") : "",
              blocked: r.blocked,
              isMe: r.is_me,
            };
          })
          .sort((a, b) => (people.get(a.userId)?.fullName ?? "").localeCompare(people.get(b.userId)?.fullName ?? "")),
      };
    },
    async muteThread(req, ctx) {
      const r = parse(z.object({ threadId: Uuid, hours: z.number().int() }), req);
      return write(deps, ctx, MuteThreadRequestSchema, MuteThreadResponseSchema, req, async (tx) => {
        await muteThread(tx, meOf(ctx), r.threadId, r.hours);
        return create(MuteThreadResponseSchema);
      });
    },
    async markThreadRead(req, ctx) {
      const threadId = parse(Uuid, req.threadId);
      return write(deps, ctx, MarkThreadReadRequestSchema, MarkThreadReadResponseSchema, req, async (tx) => {
        return create(MarkThreadReadResponseSchema, { unreadTotal: await markThreadRead(tx, meOf(ctx), threadId) });
      });
    },
    async dmReceipt(req, ctx) {
      return { readAt: iso(await dmReceipt(sql, meOf(ctx), parse(Uuid, req.threadId))) };
    },
    async canListen(req) {
      const r = parse(z.object({ userId: Uuid, threadId: Uuid }), req);
      const [row] = await sql<{ ok: boolean }[]>`select ${isMember(sql, r.userId, "t.id")} as ok from messaging.threads t where t.id = ${r.threadId}`;
      return { allowed: row?.ok ?? false };
    },
    // notify's chat notices (W9): what notify_chat_message snapshotted, and a team chat's venture.
    async messageExcerpts(req) {
      const ids = parse(z.array(Uuid).max(200), req.messageIds);
      const rows = await sql<{ id: string; thread_id: string; excerpt: string; venture_id: string | null }[]>`
        select m.id::text, m.thread_id::text,
               case when m.body <> '' then left(m.body, 120) when m.shared then 'Shared a post' else 'Sent an image' end as excerpt,
               t.venture_id::text
          from messaging.messages m join messaging.threads t on t.id = m.thread_id
         where m.id = any(${ids}::uuid[]) and m.deleted_at is null`;
      return { messages: rows.map((m) => ({ messageId: m.id, threadId: m.thread_id, excerpt: m.excerpt, ventureId: m.venture_id ?? "" })) };
    },
    // trust's SubmitReport (W10): can_report and report_snapshot for a message, and the earlier messages of the same
    // chat to copy as context (sent before it, not deleted). Bodies go to trust only, never to a browser.
    async reportTargets(req) {
      const r = parse(z.object({ viewerId: Uuid, targets: z.array(z.object({ type: z.literal("message"), id: Uuid })).max(1), contextIds: z.array(Uuid).max(10) }), req);
      const target = r.targets[0];
      if (!target) return { facts: [], messages: [] };
      const [m] = await sql<{ id: string; thread_id: string; sender_id: string; reportable: boolean; snapshot: Record<string, unknown>; created_at: Date }[]>`
        select m.id::text, m.thread_id::text, m.sender_id::text, m.created_at,
               m.deleted_at is null and ${isMember(sql, r.viewerId, "m.thread_id")} and not ${dmBlocked(sql, r.viewerId, "m.thread_id")} as reportable,
               jsonb_build_object('body', m.body, 'thread_type', t.type, 'author', '$name:' || m.sender_id, 'author_username', '$username:' || m.sender_id,
                                  'created_at', m.created_at, 'had_image', m.media_path is not null) as snapshot
          from messaging.messages m join messaging.threads t on t.id = m.thread_id where m.id = ${target.id}`;
      if (!m) return { facts: [], messages: [] };
      const ctx = await sql<{ id: string; sender_id: string; body: string; had_image: boolean; created_at: Date }[]>`
        select x.id::text, x.sender_id::text, x.body, x.media_path is not null as had_image, x.created_at
          from messaging.messages x
         where x.id = ${m.id} or (x.id = any(${r.contextIds}::uuid[]) and x.thread_id = ${m.thread_id} and x.created_at < ${m.created_at} and x.deleted_at is null)`;
      return {
        facts: [{ type: "message", id: m.id, reportable: m.reportable, ownerId: m.sender_id, authorId: m.sender_id, snapshotJson: JSON.stringify(m.snapshot) }],
        messages: ctx.map((x) => ({ messageId: x.id, senderId: x.sender_id, body: x.body, hadImage: x.had_image, sentAt: iso(x.created_at), isReported: x.id === m.id })),
      };
    },
    async openContactThread(req, ctx) {
      const r = parse(z.object({ studentId: Uuid, recruiterId: Uuid, orgId: Uuid, openingMessage: z.string().max(1000), openingSentAt: z.union([z.literal(""), z.iso.datetime({ offset: true })]) }), req);
      const opening = r.openingMessage && r.openingSentAt ? { body: r.openingMessage, at: new Date(r.openingSentAt) } : null;
      if (r.studentId === r.recruiterId) throw refused("self_message");
      return write(deps, ctx, OpenContactThreadRequestSchema, OpenContactThreadResponseSchema, req, async (tx) =>
        create(OpenContactThreadResponseSchema, { threadId: await openContactThread(tx, r.studentId, r.recruiterId, r.orgId, opening) }),
      );
    },
    async closeThread(req, ctx) {
      const threadId = parse(Uuid, req.threadId);
      return write(deps, ctx, CloseThreadRequestSchema, CloseThreadResponseSchema, req, async (tx) => {
        await closeThread(tx, threadId);
        return create(CloseThreadResponseSchema);
      });
    },
  };
}
