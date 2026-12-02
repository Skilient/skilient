import "server-only";

import type { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";

/**
 * The shape of every slice C action over a service call (CLAUDE.md "How to work" 3): Zod input, the user
 * from the verified token, one service method that re-checks the owner, role, ownership and every limit, a
 * typed result with today's wording, and one JSON log line with the request id. The user id never comes from
 * the browser.
 */
export async function proofAction<S extends z.ZodType, T = null>(opts: {
  name: string;
  schema: S;
  input: unknown;
  run: (v: z.output<S>, userId: string) => Promise<T>;
  revalidate?: string[];
  invalidMessage?: string;
  /** The input wraps the form values under this key (`{ id, v }`): inline errors name the form's own fields. */
  unwrap?: string;
  /** Page-specific wording for some reasons (reason -> message). */
  wording?: Record<string, string>;
}): Promise<ActionResult<T>> {
  const ctx = await actionContext(opts.name);
  const parsed = opts.schema.safeParse(opts.input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    const issues = parsed.error.issues.map((i) => (opts.unwrap && i.path[0] === opts.unwrap ? { ...i, path: i.path.slice(1) } : i));
    return fail("invalid_input", opts.invalidMessage ?? issues[0]?.message ?? "Check the highlighted fields.", { fields: fieldErrors(issues) });
  }
  return serviceAction(ctx, (userId) => opts.run(parsed.data, userId!), { revalidate: opts.revalidate, wording: opts.wording });
}
