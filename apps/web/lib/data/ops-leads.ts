import "server-only";

import { marketDoc } from "@/lib/services/market";
import { people } from "@/lib/services/people";

/** University requests per domain for /ops/leads (PRD 5.1); accounts staff, checked in SQL. */
export interface UniversityRequestRow {
  domain: string;
  university_id: string | null;
  university: string | null;
  live: boolean;
  requests: number;
  confirmed: number;
  notified: number;
  latest: string;
}

export const getUniversityRequests = async (): Promise<UniversityRequestRow[]> =>
  (await (await people()).opsUniversityRequests({})).groups.map((g) => ({
    domain: g.domain,
    university_id: g.universityId || null,
    university: g.university || null,
    live: g.live,
    requests: g.requests,
    confirmed: g.confirmed,
    notified: g.notified,
    latest: g.latest,
  }));

/** "Talk to us" leads from /universities (PRD 5.1); accounts staff, checked in SQL. */
export interface SalesLeadRow {
  id: string;
  name: string;
  role: string;
  organisation: string;
  email: string;
  university_id: string | null;
  university: string | null;
  message: string;
  status: "new" | "contacted" | "won" | "lost";
  claimed_by: string | null;
  mine: boolean;
  staff_note: string | null;
  created_at: string;
}

export const getSalesLeads = () => marketDoc<SalesLeadRow[]>((m) => m.opsSalesLeads({}));
