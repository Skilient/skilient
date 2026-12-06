import { TipCard } from "@/components/learn/tip-card";
import { tipSeen } from "@/lib/data/portal";
import { getPortals } from "@/lib/data/portals";
import type { TipId } from "@/lib/tips";

/** Renders the tip card for a page until the student dismisses it (PRD 5.27). */
export async function FirstVisitTip({ id }: { id: TipId }) {
  const [seen, portals] = await Promise.all([tipSeen(id), getPortals()]);
  if (seen) return null;
  return <TipCard tipId={id} recruiterPortal={portals.recruiter} />;
}
