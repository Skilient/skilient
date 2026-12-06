"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, ok, type ActionResult } from "@/lib/actions/result";
import { getFeed, listPosts, FEED_FILTERS, type PostPage } from "@/lib/data/posts";
import { storeImages } from "@/lib/images/store-images";
import { NO_SESSION, serviceAction } from "@/lib/services/action";
import { content } from "@/lib/services/content";
import { people } from "@/lib/services/people";
import { actionError, reasonOf } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";
import { publicImageUrl } from "@/lib/storage";
import type { MentionCandidate } from "@/lib/posts/mentions";

/**
 * Posts (PRD 5.6, 5.28) through content (W13). Content re-checks every limit and who may do what, so calling
 * these directly with bad input is refused either way. Images are re-encoded here (EXIF/GPS stripped) and
 * stored through media before the post is written; content checks each path with media and attaches it.
 */

const uuid = z.uuid();
const body = z.string().trim().min(1, "Write something first.").max(2000, "Keep it under 2,000 characters.");
const optionalBody = z.string().trim().max(2000, "Keep it under 2,000 characters.");

const postInput = z.discriminatedUnion("type", [
  z.object({ type: z.literal("general"), audience: z.enum(["university", "global"]), body: optionalBody, societyId: uuid.optional() }),
  z.object({ type: z.literal("invite"), audience: z.enum(["university", "global"]), body: optionalBody, ventureId: uuid }),
  z.object({ type: z.literal("announcement"), body, pinDays: z.number().int().min(0).max(7) }),
  z.object({
    type: z.literal("poll"),
    audience: z.enum(["university", "global"]),
    body,
    options: z.array(z.string().trim().min(1, "Fill in every option.").max(80)).min(2, "Add at least 2 options.").max(4, "Up to 4 options."),
    days: z.number().int().min(1).max(7),
    societyId: uuid.optional(),
  }),
]);
export type CreatePostInput = z.input<typeof postInput>;

export async function createPost(formData: FormData): Promise<ActionResult<{ id: string }>> {
  const ctx = await actionContext("posts.create");
  let raw: unknown;
  try {
    raw = JSON.parse(String(formData.get("data") ?? ""));
  } catch {
    raw = null;
  }
  const parsed = postInput.safeParse(raw);
  const files = formData.getAll("images").filter((f): f is File => f instanceof File && f.size > 0);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  const input = parsed.data;
  if (files.length && !["general", "invite"].includes(input.type)) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Images go on general and invite posts.");
  }
  if ((input.type === "general" || input.type === "invite") && input.body.length === 0 && files.length === 0) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Write something or add a photo to post.", {
      fields: { body: "Write something or add a photo to post." },
    });
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return NO_SESSION;
  }

  const stored = await storeImages(files);
  if (!stored.ok) {
    ctx.done(stored.code === "upload_failed" ? "error" : "refused", { error_code: stored.code, user_id: userId });
    return fail(stored.code, stored.message, { requestId: ctx.requestId });
  }

  return serviceAction(ctx, async () => {
    const r = await (await content()).createPost({
      type: input.type,
      audience: input.type === "announcement" ? "" : input.audience,
      body: input.body,
      media: stored.images,
      ventureId: input.type === "invite" ? input.ventureId : "",
      societyId: (input.type === "general" || input.type === "poll") && input.societyId ? input.societyId : "",
      poll: input.type === "poll" ? { options: input.options, days: input.days } : undefined,
      pinDays: input.type === "announcement" ? input.pinDays : 0,
    });
    return { id: r.postId };
  });
}

export async function editPost(postId: string, text: string): Promise<ActionResult> {
  const ctx = await actionContext("posts.edit");
  const parsed = z.object({ id: uuid, body }).safeParse({ id: postId, body: text });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Posts are 1 to 2,000 characters.", { fields: { body: "Posts are 1 to 2,000 characters." } });
  }
  return serviceAction(ctx, async () => {
    await (await content()).editPost({ postId: parsed.data.id, body: parsed.data.body });
    return null;
  });
}

export async function deletePost(postId: string): Promise<ActionResult> {
  const ctx = await actionContext("posts.delete");
  if (!uuid.safeParse(postId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That post doesn't exist.");
  }
  // The post's files go when content's `post.removed` reaches media; web removes nothing.
  return serviceAction(ctx, async () => {
    await (await content()).deletePost({ postId });
    return null;
  });
}

export async function votePoll(postId: string, position: number): Promise<ActionResult> {
  const ctx = await actionContext("posts.vote");
  const parsed = z.object({ id: uuid, position: z.number().int().min(1).max(4) }).safeParse({ id: postId, position });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Pick one of the options.");
  }
  return serviceAction(ctx, async () => {
    await (await content()).votePoll({ postId: parsed.data.id, position: parsed.data.position });
    return null;
  });
}

export async function rsvpEvent(postId: string, status: "going" | "interested" | null): Promise<ActionResult> {
  const ctx = await actionContext("posts.rsvp");
  const parsed = z.object({ id: uuid, status: z.enum(["going", "interested"]).nullable() }).safeParse({ id: postId, status });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose Going or Interested.");
  }
  return serviceAction(ctx, async () => {
    await (await content()).rsvpEvent({ postId: parsed.data.id, status: parsed.data.status ?? "" });
    return null;
  });
}

/** Next page for infinite scroll (reads only; content decides what comes back). */
export async function loadMorePosts(scope: string, filter: string, cursor: string, authorId?: string): Promise<ActionResult<PostPage>> {
  const ctx = await actionContext("posts.page");
  const parsed = z
    .object({
      scope: z.enum(["university", "global", "author"]),
      filter: z.enum(FEED_FILTERS),
      cursor: z.string().max(120),
      authorId: uuid.optional(),
    })
    .safeParse({ scope, filter, cursor, authorId });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Refresh the page to load more.");
  }
  return serviceAction(ctx, async () => {
    const { scope, filter, cursor, authorId } = parsed.data;
    return scope === "author" ? await listPosts({ scope, filter, cursor, authorId }) : await getFeed(scope, filter, cursor);
  });
}

// ---------------------------------------------------------------------------
// Comments, hides and mutes (slice 4)
// ---------------------------------------------------------------------------

export async function addComment(postId: string, parentId: string | null, text: string): Promise<ActionResult<{ id: string }>> {
  const ctx = await actionContext("comments.add");
  const parsed = z
    .object({ post: uuid, parent: uuid.nullable(), body: z.string().trim().min(1, "Write a comment.").max(1000, "Keep it under 1,000 characters.") })
    .safeParse({ post: postId, parent: parentId, body: text });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Comments are 1 to 1,000 characters.", { fields: { body: "Comments are 1 to 1,000 characters." } });
  }
  return serviceAction(ctx, async () => {
    const r = await (await content()).addComment({ postId: parsed.data.post, parentId: parsed.data.parent ?? "", body: parsed.data.body });
    return { id: r.commentId };
  });
}

export async function deleteComment(commentId: string): Promise<ActionResult> {
  const ctx = await actionContext("comments.delete");
  if (!uuid.safeParse(commentId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That comment doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await content()).deleteComment({ commentId });
    return null;
  });
}

export async function pinComment(commentId: string, pin: boolean): Promise<ActionResult> {
  const ctx = await actionContext("comments.pin");
  if (!uuid.safeParse(commentId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That comment doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await content()).pinComment({ commentId, pin: pin === true });
    return null;
  });
}

export async function hidePost(postId: string, hide: boolean): Promise<ActionResult> {
  const ctx = await actionContext(hide ? "posts.hide" : "posts.unhide");
  if (!uuid.safeParse(postId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That post doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await content()).hidePost({ postId, hide: hide === true });
    return null;
  });
}

export async function muteUser(username: string, mute: boolean): Promise<ActionResult> {
  const ctx = await actionContext(mute ? "users.mute" : "users.unmute");
  const parsed = z.string().trim().toLowerCase().regex(/^[a-z0-9_]{3,30}$/).safeParse(username);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That person doesn't exist.");
  }
  // No revalidation: refreshing the feed would drop the card before its Undo notice shows.
  return serviceAction(ctx, async () => {
    await (await people()).muteUser({ username: parsed.data, mute: mute === true });
    return null;
  });
}

/** Friends list for @-mention autocomplete in comments (UX-085). */
export async function loadMentionFriends(): Promise<ActionResult<MentionCandidate[]>> {
  const ctx = await actionContext("comments.mention_friends");
  return serviceAction(ctx, async () => {
    const r = await (await people()).listFriends({});
    return r.friends
      .map((f) => ({
        username: f.person?.username ?? "",
        name: f.person?.fullName ?? "",
        avatarUrl: publicImageUrl("avatars", f.person?.avatarPath || null),
        source: "friend" as const,
      }))
      .filter((f) => f.username.length > 0);
  });
}

// ---------------------------------------------------------------------------
// Micro-survey and qualified views (slice 5)
// ---------------------------------------------------------------------------

/** Qualified views (>= 60% on screen for >= 1.5 s), batched by the client every 10 s. */
export async function recordViews(postIds: string[]): Promise<ActionResult<number>> {
  const ctx = await actionContext("posts.views");
  const parsed = z.array(uuid).min(1).max(100).safeParse(postIds);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Nothing to record.");
  }
  return serviceAction(ctx, async () => (await (await content()).recordViews({ postIds: [...new Set(parsed.data)] })).recorded);
}

export async function answerSurvey(postId: string, answer: boolean, latencyMs: number): Promise<ActionResult> {
  const ctx = await actionContext("survey.answer");
  const parsed = z
    .object({ id: uuid, answer: z.boolean(), latency: z.number().int().min(0).max(86_400_000) })
    .safeParse({ id: postId, answer, latency: Math.round(latencyMs) });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Answer yes or no.");
  }
  return serviceAction(ctx, async () => {
    await (await content()).answerSurvey({ postId: parsed.data.id, answer: parsed.data.answer, latencyMs: parsed.data.latency });
    return null;
  });
}

export interface InsightRow {
  dimension: string;
  label: string;
  ticks: number;
  crosses: number;
  weightedRate: number | null;
}

/** Paid (PRD 5.28): the author's full breakdown. Content refuses without the entitlement (`insights_paid`). */
export async function getPostInsights(postId: string): Promise<ActionResult<InsightRow[]>> {
  const ctx = await actionContext("survey.insights");
  if (!uuid.safeParse(postId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That post doesn't exist.");
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return NO_SESSION;
  }
  try {
    const r = await (await content()).postInsights({ postId });
    ctx.done("ok", { user_id: userId });
    return ok(r.rows.map((x) => ({ dimension: x.dimension, label: x.label, ticks: x.ticks, crosses: x.crosses, weightedRate: x.weightedRate < 0 ? null : x.weightedRate })));
  } catch (error) {
    if (reasonOf(error, "content") === "insights_paid") {
      ctx.done("refused", { error_code: "upgrade", user_id: userId });
      return fail("upgrade", "Post insights come with Student Pro.");
    }
    ctx.done("error", { error_code: "insights_failed", user_id: userId });
    return actionError(error, ctx.requestId, "content");
  }
}
