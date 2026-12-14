import { create } from "@bufbuild/protobuf";
import type { ServiceImpl } from "@connectrpc/connect";
import {
  ContentService,
  CreatePostRequestSchema,
  CreatePostResponseSchema,
  DeletePostRequestSchema,
  DeletePostResponseSchema,
  EditPostRequestSchema,
  EditPostResponseSchema,
  QueueLinkPreviewsRequestSchema,
  QueueLinkPreviewsResponseSchema,
  RsvpEventRequestSchema,
  RsvpEventResponseSchema,
  VotePollRequestSchema,
  VotePollResponseSchema,
} from "@skilient/contracts/content/v1/content_pb";
import { callOf, GLOBAL_FEED } from "@skilient/platform";
import { z } from "zod";
import type { ApiDeps } from "../deps";
import { sanitizePublicCard, teaserLine } from "../domain/public-post";
import { cardRows, cards, publicPostRow } from "../store/cards";
import { canViewPost } from "../store/db";
import { urlHash } from "../domain/links/url";
import { queuePreview } from "../store/links";
import { createPost, deletePost, editPost, listPosts, pinnedAnnouncement, rsvpEvent, votePoll } from "../store/posts";
import { cardMessage, Ids, iso, meOf, onward, OptionalUuid, parse, restrictedOf, Uuid, write } from "./util";

const NewPost = z.object({
  type: z.string().max(20),
  audience: z.string().max(20),
  body: z.string().max(10_000),
  media: z.array(z.object({ path: z.string().max(200), width: z.number().int(), height: z.number().int() })).max(20),
  ventureId: OptionalUuid,
  societyId: OptionalUuid,
  event: z.object({ startsAt: z.string().max(60), place: z.string().max(500), url: z.string().max(1000) }).optional(),
  poll: z.object({ options: z.array(z.string().max(500)).max(20), days: z.number().int() }).optional(),
  pinDays: z.number().int(),
});

/** Posts: create, edit, delete, vote, RSVP, cards, lists, pinned announcements; and the visibility batch read. */
export function postsApi(deps: ApiDeps): Partial<ServiceImpl<typeof ContentService>> {
  const { sql } = deps;
  return {
    async createPost(req, ctx) {
      const p = parse(NewPost, req);
      return write(deps, ctx, CreatePostRequestSchema, CreatePostResponseSchema, req, async (tx) => {
        const me = meOf(ctx);
        const postId = await createPost(
          tx,
          me,
          {
            type: p.type,
            audience: p.audience,
            body: p.body,
            media: p.media,
            venture_id: p.ventureId || null,
            society_id: p.societyId || null,
            event: p.event ? { starts_at: p.event.startsAt, place: p.event.place, url: p.event.url } : null,
            poll: p.poll ? { options: p.poll.options, days: p.poll.days } : null,
            pin_days: p.pinDays,
          },
          {
            restricted: restrictedOf(ctx),
            isStaff: async () => callOf(ctx).user?.aal === "aal2" && (await deps.identity.isStaff(me!, onward(ctx))),
            missing: (paths) => deps.media.missing(paths, onward(ctx)),
            caller: callOf(ctx).caller,
          },
        );
        return create(CreatePostResponseSchema, { postId });
      }).then((reply) => (deps.pools.clear(), reply));
    },
    async editPost(req, ctx) {
      const r = parse(z.object({ postId: Uuid, body: z.string().max(10_000) }), req);
      return write(deps, ctx, EditPostRequestSchema, EditPostResponseSchema, req, async (tx) => {
        await editPost(tx, meOf(ctx), r.postId, r.body);
        return create(EditPostResponseSchema);
      });
    },
    async deletePost(req, ctx) {
      const r = parse(z.object({ postId: Uuid }), req);
      return write(deps, ctx, DeletePostRequestSchema, DeletePostResponseSchema, req, async (tx) =>
        create(DeletePostResponseSchema, { mediaPaths: await deletePost(tx, meOf(ctx), r.postId) }),
      ).then((reply) => (deps.pools.clear(), reply));
    },
    async votePoll(req, ctx) {
      const r = parse(z.object({ postId: Uuid, position: z.number().int().min(-32768).max(32767) }), req);
      return write(deps, ctx, VotePollRequestSchema, VotePollResponseSchema, req, async (tx) => {
        await votePoll(tx, meOf(ctx), r.postId, r.position, restrictedOf(ctx));
        return create(VotePollResponseSchema);
      });
    },
    async rsvpEvent(req, ctx) {
      const r = parse(z.object({ postId: Uuid, status: z.enum(["", "going", "interested"]) }), req);
      return write(deps, ctx, RsvpEventRequestSchema, RsvpEventResponseSchema, req, async (tx) => {
        await rsvpEvent(tx, meOf(ctx), r.postId, r.status === "" ? null : r.status, restrictedOf(ctx));
        return create(RsvpEventResponseSchema);
      });
    },
    async postCards(req, ctx) {
      const ids = parse(Ids(50), req.postIds);
      const me = meOf(ctx);
      return { cards: (await cards(deps, await cardRows(sql, me, ids), me, onward(ctx))).map(cardMessage) };
    },
    async publicPost(req, ctx) {
      const r = parse(z.object({ postId: Uuid }), req);
      const c = await deps.config();
      const row = await publicPostRow(sql, r.postId, c["survey.public_min"]);
      if (!row) return { publicLine: [], comments: [] };
      // One people call names the author and the commenters.
      const names = deps.people.cards([...new Set([row.card.author_id, ...row.comments.map((x) => x.author_id)])], onward(ctx));
      if (row.card.audience !== "global") {
        // A university-only post: a teaser (scope 10), never the full text or an image path for the browser.
        const author = (await names).get(row.card.author_id);
        const [first] = row.card.media;
        return {
          publicLine: [],
          comments: [],
          teaser: {
            id: row.card.id,
            type: row.card.type,
            createdAt: iso(row.card.created_at),
            authorName: author?.fullName ?? "",
            authorAvatarPath: row.card.author_visible ? (author?.avatarPath ?? "") : "",
            universityId: row.university_id ?? "",
            firstLine: teaserLine(row.card.body),
            imagePath: first?.path ?? "",
            imageWidth: first?.width ?? 0,
            imageHeight: first?.height ?? 0,
            imageCount: row.card.media.length,
            commentCount: row.card.comment_count,
          },
        };
      }
      const [card] = await cards(deps, [row.card], null, onward(ctx), names);
      if (!card) return { publicLine: [], comments: [] };
      const people = await names;
      return {
        card: cardMessage(sanitizePublicCard(card)),
        publicLine: Object.entries(row.public_line)
          .sort(([a], [b]) => a.localeCompare(b))
          .map(([dimension, v]) => ({ dimension, count: v.count, phrase: v.phrase })),
        comments: row.comments.map((x) => {
          const a = people.get(x.author_id);
          return { id: x.id, body: x.body, createdAt: iso(x.created_at), authorName: a?.fullName ?? "", authorAvatarPath: x.author_visible ? (a?.avatarPath ?? "") : "" };
        }),
      };
    },
    async listPosts(req, ctx) {
      const r = parse(
        z.object({
          scope: z.string().max(20),
          filter: z.string().max(20),
          before: z.union([z.literal(""), z.iso.datetime({ offset: true })]),
          beforeId: OptionalUuid,
          authorId: OptionalUuid,
          limit: z.number().int(),
        }),
        req,
      );
      const rows = await listPosts(sql, meOf(ctx), {
        scope: r.scope,
        filter: r.filter,
        before: r.before || null,
        beforeId: r.beforeId || null,
        author: r.authorId || null,
        limit: r.limit === 0 ? null : r.limit,
      });
      return { posts: rows.map((x) => ({ id: x.id, createdAt: x.created_at })) };
    },
    async pinnedAnnouncement(_req, ctx) {
      return { postId: (await pinnedAnnouncement(sql, meOf(ctx), false)) ?? "" };
    },
    async pinnedUniversityAnnouncement(_req, ctx) {
      return { postId: (await pinnedAnnouncement(sql, meOf(ctx), true)) ?? "" };
    },
    async linkPreviews(req) {
      const urls = parse(z.array(z.string().max(2000)).max(100), req.urls);
      if (urls.length === 0) return { previews: [] };
      const rows = await sql<{ url: string; title: string | null; description: string | null; image_url: string | null; site_name: string | null }[]>`
        select url, title, description, image_url, site_name from content.link_previews
         where url_hash = any(${urls.map(urlHash)}::text[]) and status = 'ok'`;
      return {
        previews: rows.map((r) => ({ url: r.url, title: r.title ?? "", description: r.description ?? "", imageUrl: r.image_url ?? "", siteName: r.site_name ?? "" })),
      };
    },
    async queueLinkPreviews(req, ctx) {
      const urls = parse(z.array(z.string().regex(/^https?:\/\/\S+$/).max(2000)).max(10), req.urls);
      return write(deps, ctx, QueueLinkPreviewsRequestSchema, QueueLinkPreviewsResponseSchema, req, async (tx) => {
        for (const url of new Set(urls)) await queuePreview(tx, url);
        return create(QueueLinkPreviewsResponseSchema);
      });
    },
    async canListenFeed(req) {
      const r = parse(z.object({ userId: Uuid, feedId: Uuid }), req);
      const [m] = await sql<{ ok: boolean }[]>`
        select ${r.feedId}::uuid = ${GLOBAL_FEED}::uuid or university_id = ${r.feedId}::uuid as ok from content.members where user_id = ${r.userId}`;
      return { allowed: m?.ok ?? false };
    },
    async visiblePosts(req) {
      const r = parse(z.object({ viewerId: OptionalUuid, postIds: Ids(100) }), req);
      const viewer = r.viewerId || null;
      const rows = await sql<{ id: string; author_id: string; visible: boolean }[]>`
        select p.id::text, p.author_id::text, ${canViewPost(sql, viewer)} as visible
          from content.posts p where p.id = any(${r.postIds}::uuid[])`;
      return { posts: rows.map((x) => ({ postId: x.id, authorId: x.author_id, visible: x.visible })) };
    },
    // notify's comment, reply and mention notices (W9): the first 120 characters, as add_comment snapshotted them.
    async commentExcerpts(req) {
      const ids = parse(Ids(200), req.commentIds);
      const rows = await sql<{ id: string; post_id: string; excerpt: string }[]>`
        select id::text, post_id::text, left(body, 120) as excerpt from content.post_comments where id = any(${ids}::uuid[]) and deleted_at is null`;
      return { comments: rows.map((x) => ({ commentId: x.id, postId: x.post_id, excerpt: x.excerpt })) };
    },
    // trust's SubmitReport (W10): can_report and report_snapshot for posts and comments. Names are trust's to fill.
    async reportTargets(req) {
      const r = parse(z.object({ viewerId: z.uuid(), targets: z.array(z.object({ type: z.enum(["post", "comment"]), id: z.uuid() })).max(50) }), req);
      const posts = r.targets.filter((t) => t.type === "post").map((t) => t.id);
      const comments = r.targets.filter((t) => t.type === "comment").map((t) => t.id);
      const rows = await sql<{ type: string; id: string; reportable: boolean; author_id: string; snapshot: Record<string, unknown> }[]>`
        select 'post' as type, p.id::text, ${canViewPost(sql, r.viewerId)} as reportable, p.author_id::text,
               jsonb_build_object('body', p.body, 'type', p.type, 'audience', p.audience, 'author', '$name:' || p.author_id,
                                  'author_username', '$username:' || p.author_id, 'created_at', p.created_at,
                                  'images', (select count(*) from content.post_media m where m.post_id = p.id)) as snapshot
          from content.posts p where p.id = any(${posts}::uuid[])
        union all
        select 'comment', c.id::text, c.deleted_at is null and exists (select 1 from content.posts p where p.id = c.post_id and ${canViewPost(sql, r.viewerId)}),
               c.author_id::text,
               jsonb_build_object('body', c.body, 'post_id', c.post_id, 'author', '$name:' || c.author_id,
                                  'author_username', '$username:' || c.author_id, 'created_at', c.created_at)
          from content.post_comments c where c.id = any(${comments}::uuid[])`;
      return {
        facts: rows.map((x) => ({ type: x.type, id: x.id, reportable: x.reportable, ownerId: x.author_id, authorId: x.author_id, snapshotJson: JSON.stringify(x.snapshot) })),
      };
    },
  };
}
