import "server-only";

import { cache } from "react";
import { marketDoc } from "@/lib/services/market";

export const getBlockedCompanies = cache(async (): Promise<{ id: string; name: string; slug: string }[]> => marketDoc((m) => m.myBlockedCompanies({})));

export interface ProfileViewers {
  companies_30d: number;
  views_30d: number;
  names_visible: boolean;
  companies: { id: string; name: string; slug: string; last_at: string }[] | null;
}
export const getProfileViewers = async (): Promise<ProfileViewers> => marketDoc<ProfileViewers>((m) => m.myProfileViewers({}));

export interface RecruiterPrefs {
  availability: string[];
  city: string | null;
  remote_ok: boolean;
  recruiter_visible: boolean;
  looking_for: string[];
}
export const getRecruiterPrefs = async (): Promise<RecruiterPrefs> => marketDoc<RecruiterPrefs>((m) => m.myRecruiterPrefs({}));
