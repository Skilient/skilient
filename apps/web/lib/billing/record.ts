import "server-only";

import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { bind } from "@/lib/services/transport";

/**
 * A refused or failed gateway webhook, counted for the "Payments" alert (docs/alerts.md). A webhook acts for no
 * user, so web calls trust as itself. Never throws.
 */
export async function recordWebhookFailure(kind: "billing_webhook_rejected" | "billing_webhook_error"): Promise<void> {
  try {
    await bind(TrustService, {}).recordServiceSignal({ kind, value: 1 });
  } catch {
    // The log line is the fallback record.
  }
}
