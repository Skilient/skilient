"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import { getSharedPreviews, type SharedPreview } from "@/lib/data/share";
import { OPENING_CATEGORIES } from "@/lib/openings/constants";
import { serviceAction } from "@/lib/services/action";
import { market } from "@/lib/services/market";
import { messaging } from "@/lib/services/messaging";
import { notify } from "@/lib/services/notify";
import { people } from "@/lib/services/people";
import { publicImageUrl } from "@/lib/storage";

/**
 * Phase 18 (PRD 5.34): Openings seen, share-to-chat, people you may know and web push. Every action:
 * Zod input, getUser(), one SQL function that re-checks the caller (thread membership, can_view_post,
 * blocks, limits), a typed result and a JSON log line with the request id. Nothing trusts a user id.
 */

const uuid = z.uuid();
const username = z.string().trim().toLowerCase().regex(/^[a-z0-9_]{3,30}$/, "That username isn't valid.");

// ---------------------------------------------------------------------------
// Openings
// ---------------------------------------------------------------------------

export async function markOpeningsSeen(input: unknown) {
  return rpcAction({
    name: "openings.seen",
    schema: z.object({ category: z.enum(["overview", ...OPENING_CATEGORIES]) }),
    input,
    run: async (v) => {
      await (await market()).markOpeningsSeen({ category: v.category });
    },
  });
}

// ---------------------------------------------------------------------------
// Share-to-chat
// ---------------------------------------------------------------------------

export interface ShareTarget {
  id: string;
  type: "dm" | "group";
  title: string;
  avatarUrl: string | null;
}

export async function loadShareTargets(input: { q?: string }): Promise<ActionResult<ShareTarget[]>> {
  const ctx = await actionContext("share.targets");
  const parsed = z.object({ q: z.string().trim().max(80).optional() }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Search is up to 80 characters.");
  }
  const result = await serviceAction(
    ctx,
    async () => {
      const r = await (await messaging()).shareTargets({ q: parsed.data.q ?? "" });
      return r.targets.map((t): ShareTarget => ({ id: t.id, type: t.type === "group" ? "group" : "dm", title: t.title || "Chat", avatarUrl: publicImageUrl("avatars", t.avatarPath || null) }));
    },
    {},
  );
  return result.ok ? result : result.code === "unavailable" ? fail("unavailable", "Couldn't load your chats. Try again.", { requestId: ctx.requestId }) : result;
}

/** One service call from a validated input: the shape of today's rpcAction, over messaging. */
async function shareAction<S extends z.ZodType, T>(name: string, schema: S, input: unknown, run: (v: z.output<S>) => Promise<T>): Promise<ActionResult<T>> {
  const ctx = await actionContext(name);
  const parsed = schema.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  return serviceAction(ctx, () => run(parsed.data));
}

export async function sharePost(input: unknown): Promise<ActionResult<string[]>> {
  return shareAction(
    "share.post",
    z.object({
      postId: uuid,
      threads: z.array(uuid).min(1, "Pick a chat.").max(5, "Share to up to 5 chats at once."),
      note: z.string().max(1000, "Notes are up to 1,000 characters.").optional(),
    }),
    input,
    async (v) => (await (await messaging()).sharePost({ postId: v.postId, threadIds: v.threads, note: v.note ?? "" })).messageIds,
  );
}

export async function undoShare(input: unknown): Promise<ActionResult<number>> {
  return shareAction("share.undo", z.object({ messages: z.array(uuid).min(1).max(5) }), input, async (v) => (await (await messaging()).undoShare({ messageIds: v.messages })).removed);
}

/** A shared post's card for the reader, when a share arrives over Realtime. */
export async function loadSharedPreviews(input: { ids: string[] }): Promise<ActionResult<Record<string, SharedPreview>>> {
  const ctx = await actionContext("share.previews");
  const parsed = z.object({ ids: z.array(uuid).max(20) }).safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That post isn't valid.");
  }
  const result = await serviceAction(ctx, async () => Object.fromEntries(await getSharedPreviews(parsed.data.ids)));
  return result.ok || result.code !== "unavailable" ? result : fail("unavailable", "Couldn't load the shared post.", { requestId: ctx.requestId });
}

// ---------------------------------------------------------------------------
// People you may know
// ---------------------------------------------------------------------------

export async function dismissSuggestion(input: unknown): Promise<ActionResult> {
  return shareAction("pymk.dismiss", z.object({ username }), input, async (v) => {
    await (await people()).dismissSuggestion({ username: v.username });
    return null;
  });
}

// ---------------------------------------------------------------------------
// Web push
// ---------------------------------------------------------------------------

const b64url = (min: number, max: number) => z.string().regex(new RegExp(`^[A-Za-z0-9_-]{${min},${max}}$`), "That subscription isn't valid.");

export async function getPushKey(): Promise<ActionResult<string>> {
  const ctx = await actionContext("push.key");
  const result = await serviceAction(ctx, async () => (await (await notify()).pushPublicKey({})).publicKey);
  if (result.ok && !result.data) return fail("not_configured", "Phone notifications aren't set up yet.");
  return result;
}

const PUSH_REVALIDATE = { revalidate: ["/settings/notifications"] };

async function pushAction<S extends z.ZodType>(name: string, schema: S, input: unknown, run: (v: z.output<S>) => Promise<void>): Promise<ActionResult> {
  const ctx = await actionContext(name);
  const parsed = schema.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check the highlighted fields.", { fields: fieldErrors(parsed.error.issues) });
  }
  return serviceAction(
    ctx,
    async () => {
      await run(parsed.data);
      return null;
    },
    PUSH_REVALIDATE,
  );
}

export async function savePushSubscription(input: unknown): Promise<ActionResult> {
  return pushAction(
    "push.subscribe",
    z.object({
      endpoint: z.url({ protocol: /^https$/ }).max(1000),
      p256dh: b64url(80, 100),
      auth: b64url(16, 30),
      userAgent: z.string().max(200).optional(),
    }),
    input,
    async (v) => void (await (await notify()).savePushSubscription({ endpoint: v.endpoint, p256dh: v.p256dh, auth: v.auth, userAgent: v.userAgent ?? "" })),
  );
}

export async function deletePushSubscription(input: unknown): Promise<ActionResult> {
  // A null endpoint takes this account's every device off push (sign out everywhere).
  return pushAction("push.unsubscribe", z.object({ endpoint: z.url().max(1000).nullable() }), input, async (v) => void (await (await notify()).deletePushSubscription({ endpoint: v.endpoint ?? "" })));
}

export async function setPushPref(input: unknown): Promise<ActionResult> {
  return pushAction(
    "push.pref",
    z.object({ category: z.string().regex(/^[a-z_]{2,40}$/), on: z.boolean() }),
    input,
    async (v) => void (await (await notify()).setPushPref({ category: v.category, on: v.on })),
  );
}
