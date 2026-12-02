import { loadDomainDirectory } from "@/lib/data/universities";
import { logger, requestIdFrom } from "@/lib/log";

export const dynamic = "force-dynamic";

/**
 * Public domain list (PRD 5.27): the signup form detects the university as the
 * student types. Keep this response fresh because live_at changes control signup.
 * The client deduplicates and refreshes requests, so CDN caching is unnecessary here.
 */
export async function GET(request: Request) {
  const started = performance.now();
  try {
    const directory = await loadDomainDirectory();
    logger.info("universities.domains", {
      request_id: requestIdFrom(request.headers),
      action: "GET /api/universities/domains",
      duration_ms: Math.round(performance.now() - started),
      outcome: "ok",
      domains: Object.keys(directory.domains).length,
    });
    return Response.json(directory, {
      headers: { "Cache-Control": "no-store" },
    });
  } catch (err) {
    logger.error("universities.domains", {
      request_id: requestIdFrom(request.headers),
      action: "GET /api/universities/domains",
      duration_ms: Math.round(performance.now() - started),
      outcome: "error",
      error_code: err instanceof Error ? err.message.slice(0, 120) : "unknown",
    });
    return Response.json({ error: "unavailable" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
