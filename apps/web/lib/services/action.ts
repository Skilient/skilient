import "server-only";

import type { Route } from "next";
import { revalidatePath } from "next/cache";
import type { ActionContext } from "@/lib/actions/context";
import { fail, ok, type ActionResult } from "@/lib/actions/result";
import { actionError, NO_SESSION_MESSAGE, translate } from "./refusals";
import { viewerId } from "./server";

/**
 * Server actions over service calls (replaces lib/actions/rpc.ts `signedIn` + `call`): the owning service
 * re-checks the caller, ownership and limits, so a successful call is the write check. Refusals come back
 * with today's wording; anything else is a generic error with the request id. One log line per action.
 */
export const NO_SESSION = fail("no_session", NO_SESSION_MESSAGE);

export interface ServiceActionOptions {
  /** Paths to revalidate after a successful call. */
  revalidate?: string[];
  /** Page-specific wording for some reasons (reason -> message). */
  wording?: Record<string, string>;
  /** Allow a signed-out caller (public forms). */
  anonymous?: boolean;
}

export async function serviceAction<T>(
  ctx: ActionContext,
  run: (userId: string | null) => Promise<T>,
  options: ServiceActionOptions = {},
): Promise<ActionResult<T>> {
  const userId = await viewerId();
  if (!userId && !options.anonymous) {
    ctx.done("refused", { error_code: "no_session" });
    return NO_SESSION;
  }
  try {
    const data = await run(userId);
    ctx.done("ok", userId ? { user_id: userId } : {});
    for (const path of options.revalidate ?? []) revalidatePath(path as Route);
    return ok(data);
  } catch (error) {
    const t = translate(error, "web", options.wording);
    ctx.done(t.refused ? "refused" : "error", { error_code: t.code, ...(userId ? { user_id: userId } : {}) });
    return actionError(error, ctx.requestId, "web", options.wording);
  }
}
