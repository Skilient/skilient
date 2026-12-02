import { NextResponse, type NextRequest } from "next/server";
import { recordWebhookFailure } from "@/lib/billing/record";
import { logger, requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { bind } from "@/lib/services/transport";

export const dynamic = "force-dynamic";

/**
 * Billing webhooks (PRD 4b.12): /api/billing/webhook/simulated | safepay | paddle. Web only forwards the raw body
 * and the headers: billing verifies the signature (and a timestamp within 5 minutes) with the gateway's adapter,
 * stores each event once (gateway + event id unique) and queues it. A webhook acts for no user, so web calls
 * billing as itself, and answers with the status billing chose.
 */
export async function POST(request: NextRequest, ctx: RouteContext<"/api/billing/webhook/[gateway]">) {
  const started = performance.now();
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const { gateway } = await ctx.params;
  const raw = new Uint8Array(await request.arrayBuffer());
  if (raw.byteLength > 256 * 1024) return NextResponse.json({ ok: false }, { status: 413 });
  const headers: Record<string, string> = {};
  request.headers.forEach((value, key) => {
    headers[key.toLowerCase()] = value;
  });
  let result: { status: number; outcome: string; errorCode: string; stored: number; duplicates: number };
  try {
    result = await bind(BillingService, { requestId }).recordGatewayEvent({ gateway, rawBody: raw, headersJson: JSON.stringify(headers) });
  } catch {
    result = { status: 500, outcome: "error", errorCode: "billing_unavailable", stored: 0, duplicates: 0 };
  }
  logger[result.outcome === "error" ? "error" : result.outcome === "refused" ? "warn" : "info"]("billing.webhook", {
    request_id: requestId,
    action: "POST /api/billing/webhook",
    duration_ms: Math.round(performance.now() - started),
    outcome: result.outcome === "refused" ? "refused" : result.outcome === "error" ? "error" : "ok",
    gateway,
    error_code: result.errorCode || undefined,
    stored: result.stored,
    duplicates: result.duplicates,
  });
  // Signature, timestamp and storage failures feed the payments alert; unknown or disabled gateways are just noise.
  if (result.outcome === "error") await recordWebhookFailure("billing_webhook_error");
  else if (result.outcome === "refused" && result.errorCode !== "unknown_gateway" && result.errorCode !== "gateway_disabled") {
    await recordWebhookFailure("billing_webhook_rejected");
  }
  return NextResponse.json({ ok: result.status === 200 }, { status: result.status });
}
