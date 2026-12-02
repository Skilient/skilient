"use server";

import type { Route } from "next";
import { redirect } from "next/navigation";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { authorizeUrl, githubApp, installUrl } from "@/lib/github/config";
import { startGithubState } from "@/lib/github/state";
import { serviceAction } from "@/lib/services/action";
import { NO_SESSION_MESSAGE } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";
import { work } from "@/lib/services/work";

/**
 * Settings → GitHub and onboarding step 3 (PRD 5.5). Linking itself happens in /api/github/callback through
 * work's ConnectGithub; these actions only start it, resync, disconnect and exclude repositories, all under
 * the student's own token. Work holds the limits (10 connects and 5 resyncs an hour).
 */

const connectInput = z.object({ returnTo: z.enum(["onboarding", "settings"]) });

export async function startGithubConnect(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("github.connect");
  const parsed = connectInput.safeParse({ returnTo: formData.get("returnTo") });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Refresh the page and try again.");
  }
  const app = githubApp();
  if (!app) {
    ctx.done("refused", { error_code: "not_configured" });
    return fail("not_configured", "Connecting GitHub isn't available yet. Skip this step for now.");
  }
  const userId = await viewerId();
  if (!userId) {
    ctx.done("refused", { error_code: "no_session" });
    return fail("no_session", NO_SESSION_MESSAGE);
  }
  const state = await startGithubState(userId, parsed.data.returnTo);
  // Installed before (e.g. reconnecting after a revoke): authorise only, no install page.
  const overview = await (await work()).githubOverview({ withRepos: false }).catch(() => null);
  const flow = overview && (overview.connected || overview.login) ? "authorize" : "install";
  ctx.done("ok", { user_id: userId, flow });
  redirect((flow === "authorize" ? authorizeUrl(app, state) : installUrl(app, state)) as Route);
}

export async function resyncGithub(): Promise<ActionResult> {
  const ctx = await actionContext("github.resync");
  const result = await serviceAction(ctx, async () => (await (await work()).requestGithubResync({})).started, {
    revalidate: ["/settings/github"],
    wording: { rate_limited: "You can resync 5 times an hour. Try again later." },
  });
  if (!result.ok) return result;
  // Work answers `started: false` when there is no connection to sync.
  return result.data ? { ok: true, data: null } : fail("not_connected", "Connect GitHub first.");
}

export async function disconnectGithub(): Promise<ActionResult> {
  const ctx = await actionContext("github.disconnect");
  return serviceAction(
    ctx,
    async () => {
      await (await work()).disconnectGithub({});
      return null;
    },
    { revalidate: ["/settings/github"] },
  );
}

const excludeInput = z.object({
  repoId: z.coerce.number().int().positive(),
  excluded: z.enum(["true", "false"]).transform((v) => v === "true"),
});

export async function setRepoExcluded(formData: FormData): Promise<ActionResult> {
  const ctx = await actionContext("github.exclude_repo");
  const parsed = excludeInput.safeParse({ repoId: formData.get("repoId"), excluded: formData.get("excluded") });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Refresh the page and try again.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await work()).setRepoExcluded({ repoId: BigInt(parsed.data.repoId), excluded: parsed.data.excluded });
      return null;
    },
    { revalidate: ["/settings/github"] },
  );
}
