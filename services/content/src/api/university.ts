import { create } from "@bufbuild/protobuf";
import type { ServiceImpl } from "@connectrpc/connect";
import * as C from "@skilient/contracts/content/v1/content_pb";
import { appendEvents, publishRealtime, uuidv7 } from "@skilient/platform";
import { z } from "zod";
import type { ApiDeps } from "../deps";
import { refused } from "../refusals";
import { parse, Uuid, write } from "./util";

/**
 * University announcements and hides (market, W11): market checked the seat, the targets, the category and the daily
 * limit; content keeps the post, its meta and targets (`uni_post_announcement`'s post half), ends it, lists the
 * university's for the portal, and tells market whether a post or comment is in the university's own feed. Market is
 * the only caller (authorize.ts).
 */
export function universityApi(deps: ApiDeps): Partial<ServiceImpl<typeof C.ContentService>> {
  const { sql } = deps;
  return {
    async postUniversityAnnouncement(req, ctx) {
      const a = parse(
        z.object({
          authorId: Uuid,
          universityId: Uuid,
          body: z.string().trim().min(1).max(2000),
          category: z.string().max(40),
          expiresDays: z.number().int().min(1).max(90),
          pinDays: z.number().int().min(0).max(7),
          departmentIds: z.array(Uuid).max(30),
          batches: z.array(z.number().int().min(1980).max(2100)).max(10),
        }),
        req,
      );
      return write(deps, ctx, C.PostUniversityAnnouncementRequestSchema, C.PostUniversityAnnouncementResponseSchema, req, async (tx) => {
        const id = uuidv7();
        await tx`
          insert into content.posts (id, author_id, university_id, audience, type, body, stage, pinned_until)
          values (${id}, ${a.authorId}, ${a.universityId}, 'university', 'announcement', ${a.body}, 'full',
                  case when ${a.pinDays} > 0 then now() + make_interval(days => ${a.pinDays}) end)`;
        await tx`insert into content.post_stats (post_id) values (${id})`;
        await tx`
          insert into content.announcement_meta (post_id, university_id, category, expires_at, created_by)
          values (${id}, ${a.universityId}, ${a.category || null}, now() + make_interval(days => ${a.expiresDays}), ${a.authorId})`;
        for (const d of a.departmentIds) await tx`insert into content.announcement_targets (post_id, department_id) values (${id}, ${d})`;
        for (const b of a.batches) await tx`insert into content.announcement_targets (post_id, batch_year) values (${id}, ${b})`;
        // One pinned announcement per university: a new pin unpins the others.
        if (a.pinDays > 0)
          await tx`
            update content.posts set pinned_until = null
             where university_id = ${a.universityId} and audience = 'university' and type = 'announcement' and pinned_until is not null and id <> ${id}`;
        await appendEvents(tx, [
          { type: "post.created", subjects: [id, a.authorId], payload: { post_id: id, author_id: a.authorId, type: "announcement", audience: "university", university_id: a.universityId, society_id: null, venture_id: null } },
        ]);
        await publishRealtime(tx, { topic: `feed:${a.universityId}`, event: "post.created", payload: { post_id: id, author_id: a.authorId } });
        return create(C.PostUniversityAnnouncementResponseSchema, { postId: id });
      });
    },
    async endUniversityAnnouncement(req, ctx) {
      const universityId = parse(Uuid, req.universityId);
      const postId = parse(Uuid, req.postId);
      return write(deps, ctx, C.EndUniversityAnnouncementRequestSchema, C.EndUniversityAnnouncementResponseSchema, req, async (tx) => {
        const r = await tx`update content.announcement_meta set expires_at = now() where post_id = ${postId} and university_id = ${universityId} and expires_at > now()`;
        if (r.count === 0) throw refused("no_such_post");
        await tx`update content.posts set pinned_until = null where id = ${postId}`;
        return create(C.EndUniversityAnnouncementResponseSchema, {});
      });
    },
    async universityAnnouncements(req) {
      const universityId = parse(Uuid, req.universityId);
      const ids = parse(z.array(Uuid).max(100), req.postIds);
      const [r] = await sql<{ v: unknown }[]>`
        select coalesce(jsonb_agg(jsonb_build_object(
                 'id', p.id, 'body', p.body, 'category', m.category, 'created_at', p.created_at, 'expires_at', m.expires_at,
                 'pinned_until', case when p.pinned_until > now() then p.pinned_until end, 'author_id', p.author_id, 'hidden', p.removed_at is not null,
                 'department_ids', coalesce((select jsonb_agg(t.department_id) from content.announcement_targets t where t.post_id = p.id and t.department_id is not null), '[]'::jsonb),
                 'batches', coalesce((select jsonb_agg(t.batch_year) from content.announcement_targets t where t.post_id = p.id and t.batch_year is not null), '[]'::jsonb))
                 order by p.created_at desc), '[]'::jsonb) as v
          from (select * from content.announcement_meta where university_id = ${universityId} and (cardinality(${ids}::uuid[]) = 0 or post_id = any(${ids}::uuid[]))
                 order by created_at desc limit 100) m
          join content.posts p on p.id = m.post_id`;
      return create(C.UniversityAnnouncementsResponseSchema, { json: JSON.stringify(r!.v) });
    },
    async universityHideTarget(req) {
      const universityId = parse(Uuid, req.universityId);
      const id = parse(Uuid, req.targetId);
      const type = parse(z.enum(["post", "comment"]), req.targetType);
      const [r] =
        type === "post"
          ? await sql<{ in_feed: boolean; hidden: boolean; author_id: string; post_id: string; snapshot: Record<string, unknown> }[]>`
              select (p.removed_at is null and p.audience = 'university' and p.university_id = ${universityId} and p.type <> 'announcement') as in_feed,
                     p.hidden_by_university_at is not null as hidden, p.author_id::text, p.id::text as post_id,
                     jsonb_build_object('body', p.body, 'type', p.type, 'audience', p.audience, 'author', '$name:' || p.author_id, 'author_username', '$username:' || p.author_id,
                                        'created_at', p.created_at, 'images', (select count(*) from content.post_media m where m.post_id = p.id)) as snapshot
                from content.posts p where p.id = ${id}`
          : await sql<{ in_feed: boolean; hidden: boolean; author_id: string; post_id: string; snapshot: Record<string, unknown> }[]>`
              select (c.deleted_at is null and p.audience = 'university' and p.university_id = ${universityId} and p.removed_at is null) as in_feed,
                     c.hidden_by_university_at is not null as hidden, c.author_id::text, c.post_id::text,
                     jsonb_build_object('body', c.body, 'post_id', c.post_id, 'author', '$name:' || c.author_id, 'author_username', '$username:' || c.author_id, 'created_at', c.created_at) as snapshot
                from content.post_comments c join content.posts p on p.id = c.post_id where c.id = ${id}`;
      if (!r) return create(C.UniversityHideTargetResponseSchema, { found: false });
      return create(C.UniversityHideTargetResponseSchema, { found: true, inFeed: r.in_feed, alreadyHidden: r.hidden, authorId: r.author_id, postId: r.post_id, snapshotJson: JSON.stringify(r.snapshot) });
    },
  };
}


