import "server-only";

import { cache } from "react";
import type { LookingFor, Visibility } from "@/lib/profile/options";
import { people } from "@/lib/services/people";
import { reasonOf } from "@/lib/services/refusals";
import { viewerId } from "@/lib/services/server";
import { publicImageUrl } from "@/lib/storage";

export interface ProfileView {
  userId: string;
  username: string;
  fullName: string;
  universityName: string | null;
  department: string | null;
  programme: string | null;
  graduationYear: number | null;
  campus: string | null;
  bio: string | null;
  avatarUrl: string | null;
  coverUrl: string | null;
  visibility: Visibility;
  lookingFor: LookingFor[];
  isOwner: boolean;
}

export interface ProfileCard {
  userId: string;
  username: string;
  fullName: string;
  department: string | null;
  graduationYear: number | null;
  visibility: Visibility | null;
}

export type ProfileLookup =
  | { kind: "full"; profile: ProfileView }
  | { kind: "card"; card: ProfileCard }
  | { kind: "not-found" }
  | { kind: "rate-limited" };

/**
 * PRD 5.4 read path through people (W13): people decides what the viewer may see (the full profile, the
 * restricted card, or nothing) and counts the 300 profile views a day (PRD 10 anti-scraping). Exact username
 * lookups only. Cached per request so the layout and tabs share one read.
 */
export const getProfile = cache(async (rawUsername: string): Promise<ProfileLookup> => {
  const username = rawUsername.toLowerCase();
  if (!/^[a-z0-9_]{3,30}$/.test(username)) return { kind: "not-found" };
  if (!(await viewerId())) return { kind: "not-found" };
  let reply;
  try {
    reply = await (await people()).getProfile({ username });
  } catch (error) {
    if (reasonOf(error, "people") === "profile_views_limited") return { kind: "rate-limited" };
    throw error;
  }
  const r = reply.result;
  if (r.case === "full") {
    const p = r.value;
    return {
      kind: "full",
      profile: {
        userId: p.userId,
        username: p.username,
        fullName: p.fullName,
        universityName: p.universityName || null,
        department: p.department || null,
        programme: p.programme || null,
        graduationYear: p.graduationYear || null,
        campus: p.campus || null,
        bio: p.bio || null,
        avatarUrl: publicImageUrl("avatars", p.avatarPath || null),
        coverUrl: publicImageUrl("covers", p.coverPath || null),
        visibility: p.visibility as Visibility,
        lookingFor: p.lookingFor as LookingFor[],
        isOwner: p.isOwner,
      },
    };
  }
  if (r.case === "card") {
    const c = r.value;
    return {
      kind: "card",
      card: {
        userId: c.userId,
        username: c.username,
        fullName: c.fullName,
        department: c.department || null,
        graduationYear: c.graduationYear || null,
        visibility: (c.visibility as Visibility) || null,
      },
    };
  }
  return { kind: "not-found" };
});

export interface Classmate {
  username: string;
  fullName: string;
  department: string | null;
  graduationYear: number | null;
  avatarUrl: string | null;
}

/** Onboarding step 6: people at your university in your department and batch (people's Classmates). */
export async function getClassmates(limit = 12): Promise<Classmate[]> {
  if (!(await viewerId())) return [];
  const reply = await (await people()).classmates({ limit });
  return reply.people.map((p) => ({
    username: p.username,
    fullName: p.fullName,
    department: p.department || null,
    graduationYear: p.graduationYear || null,
    avatarUrl: publicImageUrl("avatars", p.avatarPath || null),
  }));
}
