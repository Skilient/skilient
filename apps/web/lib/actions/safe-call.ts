"use client";

import type { ActionResult } from "./result";

function isNextControlFlowError(err: unknown): boolean {
  if (!err || typeof err !== "object" || !("digest" in err)) return false;
  const digest = (err as { digest?: unknown }).digest;
  return typeof digest === "string" && digest.startsWith("NEXT_");
}

export function isOffline(): boolean {
  return typeof navigator !== "undefined" && navigator.onLine === false;
}

/**
 * Runs a server action safely on the client: catches network / offline rejections so the
 * page never trips the error boundary and drops the user's draft (UX-007). Next.js control
 * flow errors (redirects / notFound) are re-thrown untouched.
 */
export async function safeAction<T>(
  run: () => Promise<ActionResult<T>>,
  options?: { offlineMessage?: string; networkMessage?: string },
): Promise<ActionResult<T>> {
  const offlineMsg = options?.offlineMessage ?? "You're offline. Your draft is saved here; try again when you're back.";
  const networkMsg = options?.networkMessage ?? "Couldn't reach Skilient. Your draft is still here — try again in a moment.";
  if (isOffline()) return { ok: false, code: "offline", message: offlineMsg };
  try {
    return await run();
  } catch (err) {
    if (isNextControlFlowError(err)) throw err;
    if (isOffline()) return { ok: false, code: "offline", message: offlineMsg };
    return { ok: false, code: "network_error", message: networkMsg };
  }
}
