import "server-only";

import { marketDoc } from "@/lib/services/market";

export interface ApiSettings {
  entitled: boolean;
  tokens: { id: string; name: string; created_at: string; last_used_at: string | null; revoked_at: string | null }[];
  webhooks: {
    id: string;
    url: string;
    events: string[];
    active: boolean;
    failures: number;
    recent: { event: string; status: string; attempt: number; http: number | null; at: string }[];
  }[];
}
export const getApiSettings = async (): Promise<ApiSettings> => marketDoc<ApiSettings>((m) => m.apiSettings({}));
