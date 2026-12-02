import "server-only";

import { cache } from "react";
import { dayLabel } from "@/lib/format/time";
import { CATEGORY_ORDER, type SkillCategory, type SkillStats } from "@/lib/skills/levels";
import { work } from "@/lib/services/work";

export interface ProfileSkill {
  id: string;
  name: string;
  category: SkillCategory;
  level: 1 | 2 | 3 | 4;
  lastUsedAt: string | null;
  /** "12 Sep 2026", formatted on the server. */
  lastUsedLabel: string | null;
  /** Endorsed by 2+ different teammates (PRD 5.16). */
  peerVerified: boolean;
  /** Mostly written with an AI coding agent, and no passed code check (decisions 2026-10-03). */
  aiAssisted: boolean;
  /** The owner's own counts; absent for everyone else (PRD 6: others see the level). */
  stats?: SkillStats & { repos: number; aiLines: number };
}

const byStrength = (a: ProfileSkill, b: ProfileSkill) =>
  b.level - a.level || (b.lastUsedAt ?? "").localeCompare(a.lastUsedAt ?? "") || a.name.localeCompare(b.name);

/**
 * A profile's skills at L1+, strongest first. Work decides who reads them; the owner also gets the counts
 * behind each level (MySkills), everyone else the level (SkillsOf).
 */
export const getProfileSkills = cache(async (userId: string, isOwner: boolean): Promise<ProfileSkill[]> => {
  const w = await work();
  if (isOwner) {
    const mine = await w.mySkills({});
    if (!mine.skills.length) return [];
    const meta = await catalogue(mine.skills.map((s) => s.skillId));
    return mine.skills
      .filter((s) => meta.has(s.skillId))
      .map((s) => ({
        id: s.skillId,
        name: meta.get(s.skillId)!.name,
        category: meta.get(s.skillId)!.category as SkillCategory,
        level: s.level as ProfileSkill["level"],
        lastUsedAt: s.lastUsedAt || null,
        lastUsedLabel: s.lastUsedAt ? dayLabel(s.lastUsedAt) : null,
        peerVerified: s.peerVerified,
        aiAssisted: s.aiAssisted,
        stats: { activeDays: s.activeDays, lines: s.lines, hits: s.hits, repos: s.repos, aiLines: s.aiLines },
      }))
      .sort(byStrength);
  }
  const r = await w.skillsOf({ userIds: [userId] });
  const rows = r.skills.filter((s) => s.level >= 1);
  if (!rows.length) return [];
  const meta = await catalogue(rows.map((s) => s.skillId));
  return rows
    .filter((s) => meta.has(s.skillId))
    .map((s) => ({
      id: s.skillId,
      name: meta.get(s.skillId)!.name,
      category: meta.get(s.skillId)!.category as SkillCategory,
      level: s.level as ProfileSkill["level"],
      lastUsedAt: null,
      lastUsedLabel: null,
      peerVerified: s.peerVerified,
      aiAssisted: s.aiAssisted,
    }))
    .sort(byStrength);
});

async function catalogue(ids: string[]): Promise<Map<string, { name: string; category: string }>> {
  const r = await (await work()).skillCatalogue({ skillIds: [...new Set(ids)] });
  return new Map(r.skills.map((s) => [s.id, { name: s.name, category: s.category }]));
}

export function groupByCategory(skills: ProfileSkill[]): { category: SkillCategory; skills: ProfileSkill[] }[] {
  return CATEGORY_ORDER.map((category) => ({ category, skills: skills.filter((s) => s.category === category) })).filter(
    (g) => g.skills.length,
  );
}

/** The signed-in owner's commits waiting for a trust reviewer ("some activity is being reviewed"). */
// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getHeldCount(_userId?: string): Promise<number> {
  return (await (await work()).mySkills({})).heldCommits;
}

/** The GitHub login shown on a profile (work shows it wherever the reader may see the full profile). */
export const getGithubLogin = cache(async (userId: string): Promise<string | null> => {
  const r = await (await work()).githubLoginOf({ userId }).catch(() => null);
  return r?.login || null;
});

/** The live taxonomy, for skill pickers (venture skills and roles). */
export const listTaxonomy = cache(async (): Promise<{ id: string; name: string; category: string }[]> => {
  const r = await (await work()).skillCatalogue({ skillIds: [] });
  return r.skills.map((s) => ({ id: s.id, name: s.name, category: s.category })).sort((a, b) => a.name.localeCompare(b.name));
});
