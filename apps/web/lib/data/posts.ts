import "server-only";

import { cache } from "react";
import type { PostCard as ProtoCard } from "@skilient/contracts/content/v1/content_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import type { Tier } from "@/components/ui/tier-badge";
import { getTiers } from "@/lib/data/tiers";
import { eventTime, futureTime, shortTime } from "@/lib/format/time";
import { content, contentPublic } from "@/lib/services/content";
import { people, peoplePublic } from "@/lib/services/people";
import { blurDataUrl } from "@/lib/images/blur";
import { svc } from "@/lib/services/server";
import { publicImageUrl } from "@/lib/storage";

/** Work's service bound to this request (slice C owns a `lib/services/work.ts`; this file only needs two reads). */
const work = () => svc(WorkService);

/**
 * Posts (PRD 5.6, 5.28), from content (W13). Which posts come back, and what each card holds, is decided by
 * content (visibility, blocks, mutes, the feed's ranking); this only shapes cards for the page.
 */

export type PostType = "general" | "invite" | "announcement" | "event" | "poll" | "shipped";
export type PostAudience = "university" | "global";
export type FeedScope = "university" | "global";
export const FEED_FILTERS = ["all", "ventures", "events", "societies", "announcements", "shipped"] as const;
export type FeedFilter = (typeof FEED_FILTERS)[number];

export interface PostImage {
  url: string;
  width: number;
  height: number;
}

export interface PostEvent {
  startsAt: string;
  /** Formatted on the server (ICU differs between Node and browsers). */
  startsLabel: string;
  /** More than 6 hours after the start: RSVPs are closed. */
  past: boolean;
  place: string | null;
  url: string | null;
  going: number;
  interested: number;
  mine: "going" | "interested" | null;
}

export interface PostPoll {
  closesAt: string;
  closesLabel: string;
  closed: boolean;
  myVote: number | null;
  total: number;
  options: { position: number; label: string; votes: number | null }[];
}

export interface PostVenture {
  id: string;
  title: string;
  type: "project" | "startup";
  status: string;
  members: number;
  teamSize: number;
  isMember: boolean;
  myApplication: string | null;
  roles: { title: string; open: number }[];
  team: { name: string; username: string | null }[] | null;
}

export interface PostSociety {
  id: string;
  slug: string;
  name: string;
  logoUrl: string | null;
}

export interface PostCardData {
  id: string;
  type: PostType;
  audience: PostAudience;
  body: string;
  createdAt: string;
  /** "5m", "3h", "12 Sep, 14:30": formatted on the server. */
  timeLabel: string;
  editedAt: string | null;
  pinnedUntil: string | null;
  /** An announcement pinned right now. */
  pinned: boolean;
  /** tier: the author's tier badge from the last nightly run (PRD 5.17), if ranked. */
  author: { username: string | null; name: string; avatarUrl: string | null; tier?: Tier | null };
  isMine: boolean;
  canEdit: boolean;
  images: PostImage[];
  event: PostEvent | null;
  poll: PostPoll | null;
  /** Null when the linked venture is gone or no longer visible to you. */
  venture: PostVenture | null;
  /** A post made as a society by one of its officers (PRD 5.31): the byline is the society. */
  society: PostSociety | null;
  commentCount: number;
  link: PostLink | null;
  authorMuted: boolean;
  /** The reader's micro-survey strip; null on posts that aren't surveyed. */
  survey: PostSurvey | null;
  /** "12 people find this informative": only parts with 3+ ticks. */
  publicLine: { phrase: string; count: number }[];
}

export interface PostSurvey {
  question: string;
  myAnswer: boolean | null;
  canChange: boolean;
}

export interface PostLink {
  url: string;
  title: string | null;
  description: string | null;
  imageUrl: string | null;
  siteName: string | null;
}

function json<T>(text: string): T | null {
  if (!text) return null;
  try {
    return JSON.parse(text) as T;
  } catch {
    return null;
  }
}

function mapCard(r: ProtoCard, now: number): PostCardData {
  const e = r.event;
  const p = r.poll;
  const v = json<Record<string, unknown>>(r.ventureJson);
  const so = json<Record<string, string | null>>(r.societyJson);
  return {
    id: r.id,
    type: r.type as PostType,
    audience: r.audience as PostAudience,
    body: r.body,
    createdAt: r.createdAt,
    timeLabel: shortTime(r.createdAt, new Date(now)),
    editedAt: r.editedAt || null,
    pinnedUntil: r.pinnedUntil || null,
    pinned: Boolean(r.pinnedUntil) && new Date(r.pinnedUntil).getTime() > now,
    author: { username: r.authorUsername || null, name: r.authorName, avatarUrl: publicImageUrl("avatars", r.authorAvatarPath || null) },
    isMine: r.isMine,
    canEdit: r.canEdit,
    images: r.media.map((m) => ({ url: publicImageUrl("post-media", m.path) ?? "", width: m.width, height: m.height })),
    event: e
      ? {
          startsAt: e.startsAt,
          startsLabel: eventTime(e.startsAt),
          past: new Date(e.startsAt).getTime() < now - 6 * 3600 * 1000,
          place: e.place || null,
          url: e.url || null,
          going: e.going,
          interested: e.interested,
          mine: e.mine === "going" || e.mine === "interested" ? e.mine : null,
        }
      : null,
    poll: p
      ? {
          closesAt: p.closesAt,
          closesLabel: futureTime(p.closesAt),
          closed: p.closed,
          myVote: p.myVote > 0 ? p.myVote : null,
          total: p.total,
          // Content sends -1 where a count is hidden until the reader has voted or the poll has closed.
          options: p.options.map((o) => ({ position: o.position, label: o.label, votes: o.votes < 0 ? null : o.votes })),
        }
      : null,
    venture: v
      ? {
          id: String(v.id),
          title: String(v.title),
          type: v.type as PostVenture["type"],
          status: String(v.status),
          members: Number(v.members ?? 0),
          teamSize: Number(v.team_size ?? 0),
          isMember: Boolean(v.is_member),
          myApplication: (v.my_application as string | null) ?? null,
          roles: (v.roles ?? []) as PostVenture["roles"],
          team: (v.team ?? null) as PostVenture["team"],
        }
      : null,
    society: so ? { id: String(so.id), slug: String(so.slug), name: String(so.name), logoUrl: publicImageUrl("society-media", so.logo_path ?? null) } : null,
    commentCount: r.commentCount,
    link: r.link ? { url: r.link.url, title: r.link.title || null, description: r.link.description || null, imageUrl: r.link.imageUrl || null, siteName: r.link.siteName || null } : null,
    authorMuted: r.authorMuted,
    survey: null,
    publicLine: [],
  };
}

/** The tier badge for each card's author (one call for the page) and the reader's survey strip (one call). */
async function decorate(raw: ProtoCard[], now: number): Promise<PostCardData[]> {
  const cards = raw.map((r) => mapCard(r, now));
  if (!cards.length) return cards;
  const [tiers, surveys] = await Promise.all([
    getTiers(raw.map((r) => r.authorId)),
    // Assigns each reader's question the first time a post is shown (PRD 5.28), so the strip renders with the post.
    content().then((c) => c.surveyForPosts({ postIds: cards.map((c2) => c2.id) })),
  ]);
  raw.forEach((r, i) => {
    cards[i]!.author.tier = r.authorId ? (tiers.get(r.authorId) ?? null) : null;
  });
  const byPost = new Map(surveys.entries.map((s) => [s.postId, s]));
  for (const card of cards) {
    const s = byPost.get(card.id);
    if (!s) continue;
    card.publicLine = s.publicLine.filter((l) => l.dimension === "informative" || l.dimension === "interesting").map((l) => ({ phrase: l.phrase, count: l.count }));
    card.survey = s.questionId !== 0 && s.question ? { question: s.question, myAnswer: s.myAnswer === "" ? null : s.myAnswer === "yes", canChange: s.canChange } : null;
  }
  return cards;
}

export async function getPostCards(ids: string[]): Promise<PostCardData[]> {
  if (!ids.length) return [];
  const r = await (await content()).postCards({ postIds: ids });
  return decorate(r.cards, Date.now());
}

export interface PostPage {
  posts: PostCardData[];
  /** Pass back to load the next page; null at the end. */
  cursor: string | null;
}

export const PAGE_SIZE = 20;

/** Cursor = "<created_at>|<id>" of the last row. */
export function parseCursor(cursor: string | null | undefined): { before: string; beforeId: string } | null {
  if (!cursor) return null;
  const [before, beforeId] = cursor.split("|");
  if (!before || Number.isNaN(Date.parse(before)) || !/^[0-9a-f-]{36}$/.test(beforeId ?? "")) return null;
  return { before, beforeId };
}

export async function listPosts(opts: {
  scope: FeedScope | "author";
  filter?: FeedFilter;
  cursor?: string | null;
  authorId?: string;
}): Promise<PostPage> {
  const c = parseCursor(opts.cursor);
  const svc = await content();
  const r = await svc.listPosts({
    scope: opts.scope,
    filter: opts.filter ?? "all",
    before: c?.before ?? "",
    beforeId: c?.beforeId ?? "",
    authorId: opts.authorId ?? "",
    limit: PAGE_SIZE,
  });
  const posts = await getPostCards(r.posts.map((x) => x.id));
  const last = r.posts[r.posts.length - 1];
  return { posts, cursor: r.posts.length === PAGE_SIZE && last ? `${last.createdAt}|${last.id}` : null };
}

export async function getPost(id: string): Promise<PostCardData | null> {
  if (!/^[0-9a-f-]{36}$/.test(id)) return null;
  const [card] = await getPostCards([id]);
  return card ?? null;
}

const PUBLIC_POST_UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export interface PublicComment {
  id: string;
  body: string;
  createdAt: string;
  timeLabel: string;
  author: { name: string; avatarUrl: string | null };
}

/** A university-only post as a signed-out visitor sees it (scope 10): who, when, the first line and a blur. */
export interface PublicTeaser {
  id: string;
  type: PostType;
  createdAt: string;
  timeLabel: string;
  author: { name: string; avatarUrl: string | null };
  universityName: string | null;
  firstLine: string;
  imageCount: number;
  /** A 24 px wide copy of the first image as a data URL (made on the server), or null when there is none. */
  blur: { dataUrl: string | null; width: number; height: number } | null;
  commentCount: number;
}

export type PublicPostView = { kind: "post"; post: PostCardData; comments: PublicComment[] } | { kind: "teaser"; teaser: PublicTeaser };

/**
 * A post for a signed-out visitor (/post/[id], its photo page and its Open Graph card): a global post in full with its
 * first three comments, a university-only post as a teaser, or null (the caller answers 404). Deduplicated per request.
 */
export const getPublicPost = cache(async (id: string): Promise<PublicPostView | null> => {
  if (!PUBLIC_POST_UUID.test(id)) return null;
  const r = await (await contentPublic()).publicPost({ postId: id });
  const now = Date.now();
  if (r.teaser) {
    const t = r.teaser;
    const [universityName, dataUrl] = await Promise.all([
      t.universityId ? universityNameOf(t.universityId) : Promise.resolve(null),
      t.imagePath ? blurDataUrl(publicImageUrl("post-media", t.imagePath)) : Promise.resolve(null),
    ]);
    return {
      kind: "teaser",
      teaser: {
        id: t.id,
        type: t.type as PostType,
        createdAt: t.createdAt,
        timeLabel: shortTime(t.createdAt, new Date(now)),
        author: { name: t.authorName, avatarUrl: publicImageUrl("avatars", t.authorAvatarPath || null) },
        universityName,
        firstLine: t.firstLine,
        imageCount: t.imageCount,
        blur: t.imagePath ? { dataUrl, width: t.imageWidth, height: t.imageHeight } : null,
        commentCount: t.commentCount,
      },
    };
  }
  if (!r.card) return null;
  const post = mapCard(r.card, now);
  post.publicLine = r.publicLine
    .filter((l) => l.dimension === "informative" || l.dimension === "interesting")
    .map((l) => ({ phrase: l.phrase, count: l.count }));
  return {
    kind: "post",
    post,
    comments: r.comments.map((c) => ({
      id: c.id,
      body: c.body,
      createdAt: c.createdAt,
      timeLabel: shortTime(c.createdAt, new Date(now)),
      author: { name: c.authorName, avatarUrl: publicImageUrl("avatars", c.authorAvatarPath || null) },
    })),
  };
});

const universityNameOf = async (id: string): Promise<string | null> => {
  const r = await (await peoplePublic()).listUniversities({ domain: "" }).catch(() => null);
  return r?.universities.find((u) => u.id === id)?.name ?? null;
};

/** Ventures the caller owns that can take an invite post (work's list of the caller's own ventures). */
export async function getInvitableVentures(userId: string): Promise<{ id: string; title: string; visibility: string }[]> {
  const r = await (await work()).profileVentures({ userId });
  // Work's profile list carries no visibility: content's CreatePost refuses an unlisted venture with its own message,
  // and the composer's "Global Feed" choice is decided by the refusal (see decisions 2026-12-02, slice B).
  return r.ventures.filter((v) => v.isOwner && (v.status === "recruiting" || v.status === "in_progress")).map((v) => ({ id: v.id, title: v.title, visibility: "public" }));
}

export interface CommentItem {
  id: string;
  parentId: string | null;
  body: string;
  pinned: boolean;
  deleted: boolean;
  createdAt: string;
  timeLabel: string;
  author: { username: string | null; name: string | null; avatarUrl: string | null };
  isMine: boolean;
  canDelete: boolean;
}

/** A post's comments in display order (pinned, then oldest; replies under their parent). */
export async function getComments(postId: string): Promise<CommentItem[]> {
  const r = await (await content()).postComments({ postId });
  return r.comments.map((c) => ({
    id: c.id,
    parentId: c.parentId || null,
    body: c.body,
    pinned: c.pinned,
    deleted: c.deleted,
    createdAt: c.createdAt,
    timeLabel: shortTime(c.createdAt),
    author: { username: c.authorUsername || null, name: c.authorName || null, avatarUrl: publicImageUrl("avatars", c.authorAvatarPath || null) },
    isMine: c.isMine,
    canDelete: c.canDelete,
  }));
}

export async function getMutes(): Promise<{ username: string; fullName: string }[]> {
  const r = await (await people()).listMutes({});
  return r.muted.map((m) => ({ username: m.username, fullName: m.fullName }));
}

/** One page of the ranked feed (content's FeedPage with the cards, one call). Cursor is content's; null = fresh ranking. */
export async function getFeed(scope: FeedScope, filter: FeedFilter, cursor: string | null = null): Promise<PostPage> {
  const r = await (await content()).feedPage({ audience: scope, filter, cursor: cursor ?? "", limit: PAGE_SIZE, withCards: true });
  // Cards come back in rank order; keep content's order if a card is missing.
  const byId = new Map(r.cards.map((c) => [c.id, c]));
  const ordered = r.items.map((i) => byId.get(i.postId)).filter((c): c is ProtoCard => Boolean(c));
  return { posts: await decorate(ordered, Date.now()), cursor: r.nextCursor || null };
}

export async function getPinnedAnnouncement(): Promise<PostCardData | null> {
  const r = await (await content()).pinnedAnnouncement({});
  if (!r.postId) return null;
  const [card] = await getPostCards([r.postId]);
  return card ?? null;
}

export interface FollowedUpdate {
  id: string;
  ventureId: string;
  ventureTitle: string;
  body: string;
  createdAt: string;
  authorName: string;
  authorUsername: string | null;
  images: PostImage[];
}

/** Updates from ventures you follow (last 7 days), shown unscored after the ranked posts (work's FollowedVentureUpdates + people's cards). */
export async function getFollowedUpdates(): Promise<FollowedUpdate[]> {
  const r = await (await work()).followedVentureUpdates({});
  if (!r.updates.length) return [];
  const authors = [...new Set(r.updates.map((u) => u.authorId).filter(Boolean))];
  const cards = authors.length ? await (await people()).profileCards({ userIds: authors }) : { users: [] };
  const byId = new Map(cards.users.map((u) => [u.userId, u]));
  return r.updates.slice(0, 10).map((u) => {
    const a = byId.get(u.authorId);
    return {
      id: u.id,
      ventureId: u.ventureId,
      ventureTitle: u.ventureTitle,
      body: u.body,
      createdAt: u.createdAt,
      authorName: a?.fullName ?? "",
      authorUsername: a?.username || null,
      images: u.media.map((m) => ({ url: publicImageUrl("post-media", m.path) ?? "", width: m.width, height: m.height })),
    };
  });
}

/** The caller's own university's pinned announcement (phase 9), shown above the platform pin. */
export async function getPinnedUniversityAnnouncement(): Promise<PostCardData | null> {
  const r = await (await content()).pinnedUniversityAnnouncement({});
  if (!r.postId) return null;
  const [card] = await getPostCards([r.postId]);
  return card ?? null;
}
