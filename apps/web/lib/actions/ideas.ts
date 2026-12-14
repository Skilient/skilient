"use server";

import { fail, type ActionResult } from "@/lib/actions/result";

/** Starting a venture from a project idea comes back with ideas in part 4 (docs/scope-2026-12-rework.md, section 6). */
export async function startVentureFromIdea(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return fail("not_now", "Project ideas aren't open yet.");
}
