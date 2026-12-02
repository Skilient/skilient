import "server-only";

import { cache } from "react";
import type { Tier } from "@/components/ui/tier-badge";
import { publicImageUrl } from "@/lib/storage";
import { createClient } from "@/lib/supabase/server";
import { people } from "@/lib/services/people";
import { reasonOf } from "@/lib/services/refusals";
import { getTiers } from "@/lib/data/tiers";
import { skillNames, type VentureRow, type VentureType } from "@/lib/data/ventures";

/**
 * Explore (PRD 5.10). Both searches run in their owning services (people; work for ventures, slice C): blocks,
 * visibility, the 2-character minimum and the rate limit are applied there; 20 results a page.
 */

export const EXPLORE_PAGE = 20;

export type Friendship = "friends" | "request_sent" | "request_received" | "none";

export interface PersonResult {
  userId: string;
  username: string;
  name: string;
  department: string | null;
  batch: number | null;
  university: string | null;
  avatarUrl: string | null;
  skills: string[];
  friendship: Friendship;
  /** Tier badge from the last nightly run (PRD 5.17), if ranked. */
  tier: Tier | null;
}

export interface ExploreFilters {
  q: string;
  department: string | null;
  batch: number | null;
  skill: string | null;
  university: string | null;
  from: number;
}

export type SearchOutcome<T> = { ok: true; rows: T[] } | { ok: false; reason: "rate_limited" };

/** Explore's people tab through people's SearchPeople (W13): blocks, visibility, the minimum and the rate limit are people's. */
export async function searchPeople(f: ExploreFilters): Promise<SearchOutcome<PersonResult>> {
  let reply;
  try {
    reply = await (await people()).searchPeople({ q: f.q, department: f.department ?? "", skill: f.skill ?? "", university: f.university ?? "", offset: f.from, batch: f.batch ?? 0 });
  } catch (error) {
    if (reasonOf(error, "people") === "search_rate_limited") return { ok: false, reason: "rate_limited" };
    throw error;
  }
  const tiers = await getTiers(reply.results.map((r) => r.person?.userId ?? ""));
  return {
    ok: true,
    rows: reply.results.map((r) => ({
      userId: r.person?.userId ?? "",
      username: r.person?.username ?? "",
      name: r.person?.fullName ?? "",
      department: r.person?.department || null,
      batch: r.person?.graduationYear || null,
      university: r.university || null,
      avatarUrl: publicImageUrl("avatars", r.person?.avatarPath || null),
      skills: r.skills,
      friendship: r.friendship as Friendship,
      tier: tiers.get(r.person?.userId ?? "") ?? null,
    })),
  };
}

export async function searchVentures(type: VentureType, f: ExploreFilters): Promise<SearchOutcome<VentureRow>> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("search_ventures", {
    p_q: f.q,
    p_type: type,
    p_skill: f.skill ?? undefined,
    p_university: f.university ?? undefined,
    p_offset: f.from,
  });
  if (error?.code === "54000") return { ok: false, reason: "rate_limited" };
  if (error) throw new Error(`search_ventures failed: ${error.code}`);
  const names = await skillNames((data ?? []).flatMap((v) => v.skill_ids));
  return {
    ok: true,
    rows: (data ?? []).map((v) => ({
      id: v.id,
      type: v.type,
      title: v.title,
      summary: v.summary,
      status: v.status,
      visibility: v.visibility,
      stage: v.stage,
      skills: v.skill_ids.filter((id) => names.has(id)).map((id) => ({ id, name: names.get(id)! })),
      universityName: v.university_name,
      owner: { username: v.owner_username, name: v.owner_name },
      members: v.members,
      teamSize: v.team_size,
      openSlots: v.open_slots,
      createdAt: v.created_at,
    })),
  };
}

/** Universities for the filter (people's ListUniversities). */
export const listUniversities = cache(async (): Promise<{ slug: string; name: string }[]> => {
  const r = await (await people()).listUniversities({ domain: "" });
  return r.universities.map((u) => ({ slug: u.slug, name: u.name }));
});
