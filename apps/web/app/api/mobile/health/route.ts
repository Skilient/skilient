import { buildMobileHealth, extractRequestId, mobileJsonResponse } from "@/lib/services/mobile-gateway";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/**
 * Mobile gateway discovery & health endpoint.
 * Returns API version, normalized Realtime WebSocket URL, and public media CDN status.
 */
export async function GET(request: Request) {
  const requestId = extractRequestId(request.headers);
  return mobileJsonResponse(buildMobileHealth(), 200, requestId);
}
