"use server";

import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { people } from "@/lib/services/people";

/**
 * Friends and blocks (PRD 5.8) through people (W13). Each action validates its input and calls one people
 * method, which works from the token's user, re-checks who may do what, and refuses when nothing changes.
 */

const username = z
  .string()
  .trim()
  .toLowerCase()
  .regex(/^[a-z0-9_]{3,30}$/, "Usernames are 3–30 letters, numbers or underscores.");
const requestId = z.uuid();

const REVALIDATE = ["/friends"];

function invalid(ctx: Awaited<ReturnType<typeof actionContext>>, message: string): ActionResult<never> {
  ctx.done("refused", { error_code: "invalid_input" });
  return fail("invalid_input", message, { fields: { username: message } });
}

export async function sendFriendRequest(rawUsername: string): Promise<ActionResult<{ status: "pending" | "accepted" }>> {
  const ctx = await actionContext("friends.send");
  const parsed = username.safeParse(rawUsername);
  if (!parsed.success) return invalid(ctx, parsed.error.issues[0]?.message ?? "Enter a username.");
  return serviceAction(
    ctx,
    async () => {
      const r = await (await people()).sendFriendRequest({ username: parsed.data });
      return { status: r.status === "accepted" ? ("accepted" as const) : ("pending" as const) };
    },
    { revalidate: REVALIDATE },
  );
}

export async function respondFriendRequest(id: string, accept: boolean): Promise<ActionResult> {
  const ctx = await actionContext(accept ? "friends.accept" : "friends.decline");
  const parsed = z.object({ id: requestId, accept: z.boolean() }).safeParse({ id, accept });
  if (!parsed.success) return invalid(ctx, "That request doesn't exist.");
  return serviceAction(ctx, async () => {
    await (await people()).respondFriendRequest({ requestId: parsed.data.id, accept: parsed.data.accept });
    return null;
  }, { revalidate: REVALIDATE });
}

/** Opening /friends: the requests stay to answer, the Friends badge clears. */
export async function markFriendRequestsSeen(): Promise<ActionResult> {
  const ctx = await actionContext("friends.seen");
  return serviceAction(ctx, async () => {
    await (await people()).markFriendRequestsSeen({});
    return null;
  });
}

export async function cancelFriendRequest(id: string): Promise<ActionResult> {
  const ctx = await actionContext("friends.cancel");
  const parsed = requestId.safeParse(id);
  if (!parsed.success) return invalid(ctx, "That request doesn't exist.");
  return serviceAction(ctx, async () => {
    await (await people()).cancelFriendRequest({ requestId: parsed.data });
    return null;
  }, { revalidate: REVALIDATE });
}

export async function unfriend(rawUsername: string): Promise<ActionResult> {
  const ctx = await actionContext("friends.unfriend");
  const parsed = username.safeParse(rawUsername);
  if (!parsed.success) return invalid(ctx, "That person doesn't exist.");
  return serviceAction(ctx, async () => {
    await (await people()).unfriend({ username: parsed.data });
    return null;
  }, { revalidate: REVALIDATE });
}

export async function blockUser(rawUsername: string): Promise<ActionResult> {
  const ctx = await actionContext("friends.block");
  const parsed = username.safeParse(rawUsername);
  if (!parsed.success) return invalid(ctx, "That person doesn't exist.");
  const result = await serviceAction(ctx, async () => {
    await (await people()).blockUser({ username: parsed.data });
    return null;
  }, { revalidate: REVALIDATE });
  if (!result.ok) return result;
  // The blocked profile is gone for the blocker too; the Blocked tab is where to undo it.
  redirect("/friends?tab=blocked");
}

export async function unblockUser(rawUsername: string): Promise<ActionResult> {
  const ctx = await actionContext("friends.unblock");
  const parsed = username.safeParse(rawUsername);
  if (!parsed.success) return invalid(ctx, "That person doesn't exist.");
  return serviceAction(ctx, async () => {
    await (await people()).unblockUser({ username: parsed.data });
    return null;
  }, { revalidate: REVALIDATE });
}
