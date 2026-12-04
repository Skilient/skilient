import { NextResponse, type NextRequest } from "next/server";
import { logger, requestIdFrom } from "@/lib/log";
import { handleAcsEmailWebhook, verifyEmailWebhookKey } from "@/lib/monitoring/acs-webhook";
import { newRequestId } from "@/lib/request-id";
import { bind } from "@/lib/services/transport";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";

export const dynamic = "force-dynamic";

/** Azure Communication Services Event Grid email delivery reports -> trust.RecordEmailSignal. */
export async function POST(request: NextRequest) {
  const started = performance.now();
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const secret = process.env.EMAIL_WEBHOOK_SECRET;
  if (!secret) return NextResponse.json({ ok: false }, { status: 404 });

  const queryKey = request.nextUrl.searchParams.get("key");
  if (!verifyEmailWebhookKey(queryKey, secret)) return NextResponse.json({ ok: false }, { status: 401 });

  const reader = request.body?.getReader();
  const chunks: Uint8Array[] = [];
  let size = 0;
  if (reader) {
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > 128 * 1024) {
        await reader.cancel();
        return NextResponse.json({ ok: false }, { status: 413 });
      }
      chunks.push(value);
    }
  }
  const rawBody = Buffer.concat(chunks).toString("utf8");
  const result = await handleAcsEmailWebhook({
    rawBody,
    queryKey,
    secret,
    record: async (signal, eventKey) => {
      await bind(TrustService, { requestId }).recordEmailSignal({ eventKey, kind: signal });
    },
  }).catch(() => ({ status: 500, outcome: "error" as const, recorded: 0, validationResponse: undefined }));

  logger[result.outcome === "refused" ? "warn" : result.outcome === "error" ? "error" : "info"]("acs.email.webhook", {
    request_id: requestId,
    action: "POST /api/webhooks/email",
    duration_ms: Math.round(performance.now() - started),
    outcome: result.outcome === "ignored" ? "ok" : result.outcome,
    status: result.status,
    recorded: result.recorded,
  });

  if (result.validationResponse) {
    return NextResponse.json({ validationResponse: result.validationResponse }, { status: 200 });
  }
  return NextResponse.json({ ok: result.status === 200, recorded: result.recorded }, { status: result.status });
}
