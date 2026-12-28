import "server-only";

import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { DEFAULT_PORTALS, type Portals } from "@/lib/auth/gate";
import { bind } from "@/lib/services/transport";
import type { AppCall } from "./http";

/** `GET /api/app/config` (docs/mobile/gateway.md): what the app reads at start, before anyone signs in. */
const CACHE_SECONDS = 60;

let known: { portals: Portals; at: number } | null = null;

/** The portals flag, asked at most once a minute; a failed read is the student-first default, as on web's pages. */
async function portals(requestId: string): Promise<Portals> {
  if (known && Date.now() - known.at < CACHE_SECONDS * 1000) return known.portals;
  try {
    const r = await bind(MarketService, { requestId }).portalsState({});
    known = { portals: { recruiter: r.recruiter, university: r.university }, at: Date.now() };
    return known.portals;
  } catch {
    return DEFAULT_PORTALS;
  }
}

export async function config(call: AppCall): Promise<Response> {
  const minBuild = Number(process.env.APP_MIN_BUILD_ANDROID ?? 0);
  return Response.json(
    {
      realtime_url: process.env.NEXT_PUBLIC_REALTIME_URL || process.env.REALTIME_URL || "",
      media_url: process.env.NEXT_PUBLIC_MEDIA_URL ?? "",
      min_build: Number.isInteger(minBuild) && minBuild > 0 ? minBuild : 0,
      portals: await portals(call.requestId),
    },
    { headers: { "cache-control": `public, max-age=${CACHE_SECONDS}` } },
  );
}
