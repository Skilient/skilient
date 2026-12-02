import "server-only";

import { dayLabel } from "@/lib/format/time";
import { skillNames } from "@/lib/data/ventures";
import { cardsFor } from "@/lib/data/person-cards";
import { work } from "@/lib/services/work";

/**
 * Reads behind /me/skills and /me/work (PRD 5.25): what the student has claimed but not yet
 * proved, and the work they did and the endorsements they gave. Existing tables only.
 */

export interface ClaimedSkill {
  id: string;
  name: string;
}

/** L0: skills the student named themselves. They carry no points and only the owner sees them. */
// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getClaimedSkills(_userId?: string): Promise<ClaimedSkill[]> {
  const r = await (await work()).claimedSkills({});
  const names = await skillNames(r.skillIds);
  return r.skillIds.map((id) => ({ id, name: names.get(id) ?? id })).sort((a, b) => a.name.localeCompare(b.name));
}

export interface MyContribution {
  id: string;
  ventureId: string;
  ventureTitle: string;
  kind: string;
  description: string;
  peerVerified: boolean;
  fromGithub: boolean;
  confirmations: number;
  dateLabel: string;
}

// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getMyContributions(_userId?: string): Promise<MyContribution[]> {
  const r = await (await work()).myContributions({});
  return r.contributions.map((c) => ({
    id: c.id,
    ventureId: c.ventureId,
    ventureTitle: r.ventureTitles[c.ventureId] ?? "A venture",
    kind: c.kind || "other",
    description: c.description,
    peerVerified: c.verified,
    fromGithub: c.source === "github",
    confirmations: c.confirmations,
    dateLabel: c.createdAt ? dayLabel(c.createdAt) : "",
  }));
}

export interface GivenEndorsement {
  id: string;
  endorseeName: string;
  endorseeUsername: string | null;
  skillName: string;
  ventureTitle: string | null;
  dateLabel: string;
}

// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getEndorsementsGiven(_userId?: string): Promise<GivenEndorsement[]> {
  const r = await (await work()).endorsementsGiven({});
  if (!r.endorsements.length) return [];
  const [cards, skills, titles] = await Promise.all([
    cardsFor(r.endorsements.map((e) => e.endorseeId)),
    skillNames(r.endorsements.map((e) => e.skillId)),
    r.endorsements.some((e) => e.ventureId) ? (await work()).ventureTitles({ ventureIds: [...new Set(r.endorsements.map((e) => e.ventureId).filter(Boolean))] }) : null,
  ]);
  const title = new Map((titles?.ventures ?? []).map((v) => [v.ventureId, v.title]));
  return r.endorsements.map((e) => ({
    id: e.id,
    endorseeName: cards.get(e.endorseeId)?.name ?? "A teammate",
    endorseeUsername: cards.get(e.endorseeId)?.username ?? null,
    skillName: skills.get(e.skillId) ?? e.skillId,
    ventureTitle: title.get(e.ventureId) ?? null,
    dateLabel: dayLabel(e.createdAt),
  }));
}
