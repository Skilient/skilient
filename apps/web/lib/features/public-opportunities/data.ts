import "server-only";

import type { JobStatus, JobType, Stage, TierKey } from "@/lib/recruit/constants";
import { marketDoc } from "@/lib/services/market";

export interface PublicJob {
  id: string;
  title: string;
  type: JobType;
  location: string | null;
  remote: boolean;
  salary_min: number;
  salary_max: number;
  currency: "PKR" | "USD";
  pay_period: "month" | "year";
  openings: number;
  deadline: string;
  description: string;
  status: JobStatus;
  min_tier: TierKey | null;
  requirements: { name: string; min_level: number }[];
  unmet: string[];
  org: { id: string; name: string; slug: string; city: string };
  application: { id: string; stage: Stage } | null;
  invited: boolean;
}
export const getPublicJob = async (id: string): Promise<PublicJob> => marketDoc<PublicJob>((m) => m.jobPublic({ jobId: id }));

export interface CompanyPage {
  id: string;
  slug: string;
  name: string;
  about: string | null;
  website: string;
  industry: string;
  size: string;
  city: string;
  locations: string[];
  status: string;
  is_member: boolean;
  blocked: boolean;
  roles: { id: string; title: string; type: JobType; location: string | null; remote: boolean; deadline: string }[];
}
export const getCompanyPage = async (slug: string): Promise<CompanyPage> => marketDoc<CompanyPage>((m) => m.companyPage({ slug: slug }));
