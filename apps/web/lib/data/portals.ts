import "server-only";
import { cache } from "react";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { DEFAULT_PORTALS, type Portals } from "@/lib/auth/gate";
import { svc } from "@/lib/services/server";

/**
 * Which portals are open (the `portals.enabled` flag, market's PortalsState). Student pages hide the parts of a
 * closed portal: jobs, contact requests, applications and recruiter visibility with the recruiter portal; job
 * fairs and university record viewers with the university portal. One read per request; a failed read keeps the
 * student-first default (closed).
 */
export const getPortals = cache(async (): Promise<Portals> => {
  try {
    const r = await (await svc(MarketService)).portalsState({});
    return { recruiter: r.recruiter, university: r.university, faculty: r.faculty };
  } catch {
    return DEFAULT_PORTALS;
  }
});
