import "server-only";

import { marketDoc } from "@/lib/services/market";
import type { TalentFilters } from "@/lib/recruit/constants";

export interface SavedSearches {
  entitled: boolean;
  items: { id: string; name: string; filters: TalentFilters; frequency: "daily" | "weekly"; last_run_at: string }[];
}
export const getSavedSearches = async (): Promise<SavedSearches> => marketDoc<SavedSearches>((m) => m.savedSearchesList({}));
