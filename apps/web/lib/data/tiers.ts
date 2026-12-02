import "server-only";

import { TIERS, type Tier } from "@/components/ui/tier-badge";
import { ranking } from "@/lib/services/ranking";

/**
 * Tier badges for a page of people (PRD 5.17): one TiersFor call for every card on the page. Only ranked
 * students have a tier; people blocked with the reader get none. Tiers come from the last nightly run, so
 * they don't move while someone scrolls.
 */
export async function getTiers(userIds: (string | null | undefined)[]): Promise<Map<string, Tier>> {
  const ids = [...new Set(userIds.filter((id): id is string => Boolean(id)))].slice(0, 200);
  if (!ids.length) return new Map();
  const r = await (await ranking()).tiersFor({ userIds: ids });
  const tiers = new Map<string, Tier>();
  for (const row of r.tiers) {
    if (row.tier && (TIERS as readonly string[]).includes(row.tier)) tiers.set(row.userId, row.tier as Tier);
  }
  return tiers;
}
