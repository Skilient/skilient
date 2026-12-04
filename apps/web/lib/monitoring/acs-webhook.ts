import { createHash, createHmac, timingSafeEqual } from "node:crypto";
import type { EmailSignal } from "./brevo-webhook";

/**
 * Azure Communication Services Event Grid delivery report webhook
 * (deploy/modules/communication.bicep, decisions 2026-11-28 W10, W14 hand-off).
 *
 * Event Grid pushes an array of EventGridSchema envelopes to `POST /api/webhooks/email?key=<secret>`:
 *   1. `Microsoft.EventGrid.SubscriptionValidationEvent` -> echo `{ validationResponse: data.validationCode }`.
 *   2. `Microsoft.Communication.EmailDeliveryReportReceived` -> map `data.status` to `email_delivered`
 *      or `email_bounced`, hash the report id with HMAC-SHA256 (zero PII retained), and call trust's
 *      `RecordEmailSignal`.
 */
const BOUNCED_STATUSES = new Set(["Failed", "Bounced", "FilteredSpam", "Quarantined", "Suppressed"]);

export function verifyEmailWebhookKey(provided: string | null, secret: string): boolean {
  if (!provided || secret.length < 32) return false;
  return timingSafeEqual(
    createHash("sha256").update(provided).digest(),
    createHash("sha256").update(secret).digest(),
  );
}

export interface AcsWebhookResult {
  status: number;
  outcome: "ok" | "refused" | "ignored";
  validationResponse?: string;
  recorded: number;
}

export async function handleAcsEmailWebhook(opts: {
  rawBody: string;
  queryKey: string | null;
  secret: string | undefined;
  record: (signal: EmailSignal, eventKey: string) => Promise<void>;
}): Promise<AcsWebhookResult> {
  if (!opts.secret) return { status: 404, outcome: "refused", recorded: 0 };
  if (!verifyEmailWebhookKey(opts.queryKey, opts.secret)) return { status: 401, outcome: "refused", recorded: 0 };

  let parsed: unknown;
  try {
    parsed = JSON.parse(opts.rawBody);
  } catch {
    return { status: 400, outcome: "refused", recorded: 0 };
  }
  if (!Array.isArray(parsed) || parsed.length === 0 || parsed.length > 100) {
    return { status: 400, outcome: "refused", recorded: 0 };
  }

  // Subscription validation handshake (Event Grid sends a single-element array on setup).
  const first = parsed[0] as Record<string, unknown> | undefined;
  if (first && first.eventType === "Microsoft.EventGrid.SubscriptionValidationEvent") {
    const data = first.data as Record<string, unknown> | undefined;
    const code = typeof data?.validationCode === "string" ? data.validationCode : "";
    if (!code || code.length > 200) return { status: 400, outcome: "refused", recorded: 0 };
    return { status: 200, outcome: "ok", validationResponse: code, recorded: 0 };
  }

  let recorded = 0;
  for (const raw of parsed) {
    if (!raw || typeof raw !== "object" || Array.isArray(raw)) {
      return { status: 400, outcome: "refused", recorded };
    }
    const ev = raw as Record<string, unknown>;
    if (ev.eventType !== "Microsoft.Communication.EmailDeliveryReportReceived") continue;
    const data = ev.data as Record<string, unknown> | undefined;
    if (!data || typeof data !== "object") return { status: 400, outcome: "refused", recorded };

    const status = typeof data.status === "string" ? data.status : "";
    const signal: EmailSignal | undefined =
      status === "Delivered" ? "email_delivered" : BOUNCED_STATUSES.has(status) ? "email_bounced" : undefined;
    if (!signal) continue;

    const reportId =
      typeof ev.id === "string" && ev.id.length > 0 && ev.id.length <= 200
        ? ev.id
        : typeof data.messageId === "string" && data.messageId.length > 0 && data.messageId.length <= 200
          ? `${data.messageId}:${status}`
          : null;
    if (!reportId) return { status: 400, outcome: "refused", recorded };

    // Keyed HMAC over signal + reportId only (never recipient email or content).
    const eventKey = createHmac("sha256", opts.secret).update(JSON.stringify(["acs", signal, reportId])).digest("hex");
    await opts.record(signal, eventKey);
    recorded++;
  }

  return { status: 200, outcome: recorded > 0 ? "ok" : "ignored", recorded };
}
