"use server";

import { EmailChannel } from "@skilient/contracts/notify/v1/notify_pb";
import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { notify } from "@/lib/services/notify";

/**
 * Notifications (PRD 5.11): mark read and email preferences, through notify (W13). Notify acts on the token's
 * own rows only and refuses when nothing matches.
 */

export async function markNotificationRead(id: string): Promise<ActionResult> {
  const ctx = await actionContext("notifications.read");
  const parsed = z.uuid().safeParse(id);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That notification doesn't exist.");
  }
  return serviceAction(ctx, async () => {
    await (await notify()).markRead({ id: parsed.data });
    return null;
  });
}

/** Opening /notifications reads them all. The page isn't revalidated, so what was new stays marked until the next visit. */
export async function markAllNotificationsRead(): Promise<ActionResult<number>> {
  const ctx = await actionContext("notifications.read_all");
  return serviceAction(ctx, async () => (await (await notify()).markAllRead({})).count);
}

const prefInput = z.object({
  category: z.string().regex(/^[a-z_]{2,40}$/),
  channel: z.enum(["instant_email", "digest", "off"]),
});

const CHANNELS = { instant_email: EmailChannel.INSTANT_EMAIL, digest: EmailChannel.DIGEST, off: EmailChannel.OFF } as const;

export async function setNotificationPref(category: string, channel: string): Promise<ActionResult> {
  const ctx = await actionContext("notifications.pref");
  const parsed = prefInput.safeParse({ category, channel });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Choose instant email, daily digest or off.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await notify()).setPref({ category: parsed.data.category, channel: CHANNELS[parsed.data.channel] });
      return null;
    },
    { revalidate: ["/settings/notifications"] },
  );
}
