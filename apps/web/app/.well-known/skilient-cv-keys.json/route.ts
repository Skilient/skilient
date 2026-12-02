import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { logger, requestIdFrom } from "@/lib/log";
import { bind } from "@/lib/services/transport";

export const dynamic = "force-dynamic";

/**
 * The public keys that sign verified CVs (PRD 5.18), retired ones included so every CV ever issued can still
 * be checked. Credentials renders the document; the read needs no sign-in, so no cookies are touched.
 */
export async function GET(request: Request) {
  const requestId = requestIdFrom(request.headers);
  try {
    const r = await bind(CredentialsService, { requestId }).publicKeys({});
    return new Response(r.document, { headers: { "Content-Type": "application/json", "Cache-Control": "public, max-age=300" } });
  } catch (error) {
    logger.error("cv.keys", {
      request_id: requestId,
      action: "GET /.well-known/skilient-cv-keys.json",
      outcome: "error",
      error_code: error instanceof Error ? error.message : "unknown",
    });
    return Response.json({ error: "unavailable" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
