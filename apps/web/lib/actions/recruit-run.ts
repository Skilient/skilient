import "server-only";

import type { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, fieldErrors, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";

/**
 * The shape of every portal and staff action (CLAUDE.md "How to work" 3): Zod input for inline messages, one
 * service method that re-checks the account, role, ownership and every limit (and a paid action's plan:
 * a missing entitlement comes back as `payment_required`, which opens the upgrade sheet), a typed result,
 * and one JSON log line with the request id. The user id never comes from the browser.
 */
export async function rpcAction<S extends z.ZodType, T = null>(opts: {
  name: string;
  schema: S;
  input: unknown;
  /** The service call. Return nothing for a command that answers with no data. */
  run: (v: z.output<S>) => Promise<NoInfer<T> | void>;
  revalidate?: string[];
  invalidMessage?: string;
  /** The input wraps the form values under this key (`{ id, v }`): inline errors name the form's own fields. */
  unwrap?: string;
  /** A paid action (lib/billing/registry.ts): the key the owning service checks. Kept here as the registry's marker. */
  entitlement?: string;
  /** Page-specific wording for some refusal reasons. */
  wording?: Record<string, string>;
}): Promise<ActionResult<T>> {
  const ctx = await actionContext(opts.name);
  const parsed = opts.schema.safeParse(opts.input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    const issues = parsed.error.issues.map((i) => (opts.unwrap && i.path[0] === opts.unwrap ? { ...i, path: i.path.slice(1) } : i));
    return fail("invalid_input", opts.invalidMessage ?? issues[0]?.message ?? "Check the highlighted fields.", { fields: fieldErrors(issues) });
  }
  return serviceAction(ctx, async () => ((await opts.run(parsed.data)) ?? null) as T, { revalidate: opts.revalidate ?? [], wording: opts.wording });
}
