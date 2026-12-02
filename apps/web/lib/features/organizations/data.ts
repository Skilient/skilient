import "server-only";

import { cache } from "react";
import type { OrgRole, OrgStatus } from "@/lib/recruit/constants";
import { billing } from "@/lib/services/billing";
import { doc } from "@/lib/services/doc";
import { marketDoc } from "@/lib/services/market";

export interface MyOrg {
  id: string;
  slug: string;
  name: string;
  domain: string;
  status: OrgStatus;
  status_reason: string | null;
  role: OrgRole;
  member_status: "active" | "inactive";
  website: string;
  industry: string;
  size: string;
  city: string;
  about: string | null;
  locations: string[];
  linkedin_url: string | null;
}

/** The signed-in recruiter's organisation, or null when they haven't set one up (or joined). */
export const getMyOrg = cache(async (): Promise<MyOrg | null> => marketDoc<MyOrg | null>((m) => m.myOrg({})));

export interface OrgInvite {
  id: string;
  org_name: string;
  role: OrgRole;
  expires_at: string;
}
export const getMyOrgInvites = async (): Promise<OrgInvite[]> => marketDoc<OrgInvite[]>((m) => m.myOrgInvites({}));

export interface OrgPlan {
  seats_limit: number | null;
  seats_used: number;
  contact_credits_limit: number | null;
  contact_credits_used: number;
  active_posts_limit: number | null;
  entitlements: Record<string, boolean>;
}
export const getOrgPlan = async (): Promise<OrgPlan> => billing().then(async (b) => doc<OrgPlan>((await b.orgPlan({})).json));

export interface OrgMembers {
  seats_limit: number | null;
  seats_used: number;
  members: { user_id: string; name: string; email: string; role: OrgRole; status: "active" | "inactive"; joined_at: string }[];
  invites: { id: string; email: string; role: OrgRole; expires_at: string; state: "pending" | "accepted" | "revoked" | "expired" }[];
}
export const getOrgMembers = async (): Promise<OrgMembers> => marketDoc<OrgMembers>((m) => m.orgMembersList({}));
