import "server-only";

import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { logger } from "@/lib/log";
import { svc } from "./server";

/** The notify service bound to this request. */
export const notify = () => svc(NotifyService);

export type TransactionalTemplate = "university_request" | "org_invite" | "uni_admin_invite" | "fair_invite";

/** Queues one of the four transactional emails through notify (W13 Q2); returns whether notify queued it for delivery. */
export async function sendTransactionalEmail(
  template: TransactionalTemplate,
  to: string,
  params: Record<string, string>,
  requestId?: string,
): Promise<boolean> {
  try {
    const res = await (await notify()).sendTransactional({ template, to, params });
    return res.queued;
  } catch (err) {
    logger.error("email.failed", {
      request_id: requestId,
      action: "email.send",
      outcome: "error",
      error_code: err instanceof Error ? err.message.slice(0, 60) : "unknown",
    });
    return false;
  }
}
