import { invokeMobileRpc, mobileJsonResponse } from "@/lib/services/mobile-gateway";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/**
 * Stateless Bearer-authenticated Mobile RPC Gateway.
 * Validates (service, method) against MOBILE_RPC_ALLOWLIST, enforces Bearer auth for protected RPCs,
 * converts Proto3 JSON via @bufbuild/protobuf v2, and forwards calls via server-side bind().
 */
export async function POST(
  request: Request,
  context: { params: Promise<{ service: string; method: string }> },
) {
  const { service, method } = await context.params;
  const rawBody = await request.text().catch(() => "");
  const result = await invokeMobileRpc({
    service,
    method,
    rawBody,
    headers: request.headers,
  });
  return mobileJsonResponse(result.body, result.status, result.requestId);
}
