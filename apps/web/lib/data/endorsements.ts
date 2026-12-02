import "server-only";

import { dayLabel } from "@/lib/format/time";
import { cardsFor } from "@/lib/data/person-cards";
import { work } from "@/lib/services/work";

/**
 * Endorsement reads (PRD 5.16). endorsements_for() decides who sees a profile's
 * endorsements and which endorser details show; endorse_options() builds the endorse sheet.
 */

export interface Endorsement {
  id: string;
  endorser: { id: string; name: string; username: string | null; avatarUrl: string | null };
  venture: { id: string; title: string } | null;
  note: string | null;
  hasEvidence: boolean;
  hidden: boolean;
  dateLabel: string;
  /** A teacher's endorsement (weight 1.5, PRD 5.21); formerFaculty once their role was removed. */
  faculty: boolean;
  formerFaculty: boolean;
}

export interface SkillEndorsements {
  skillId: string;
  skillName: string;
  /** Different teammates whose endorsement shows (hidden ones don't count). */
  endorsers: number;
  /** A teacher endorsed this skill: it counts as peer-verified on its own. */
  faculty: boolean;
  items: Endorsement[];
}

export async function getEndorsements(userId: string): Promise<SkillEndorsements[]> {
  const r = await (await work()).endorsementsFor({ userId });
  const cards = await cardsFor(r.endorsements.map((e) => e.endorserId));
  const bySkill = new Map<string, SkillEndorsements>();
  for (const e of r.endorsements) {
    const group = bySkill.get(e.skillId) ?? { skillId: e.skillId, skillName: e.skillName, endorsers: 0, faculty: false, items: [] };
    const c = cards.get(e.endorserId);
    group.items.push({
      id: e.id,
      endorser: {
        id: e.endorserId,
        name: c?.name ?? "A teammate",
        username: e.endorserVisible ? (c?.username ?? null) : null,
        avatarUrl: e.endorserVisible ? (c?.avatarUrl ?? null) : null,
      },
      venture: e.ventureId && e.ventureTitle ? { id: e.ventureId, title: e.ventureTitle } : null,
      note: e.note || null,
      hasEvidence: e.hasEvidence,
      hidden: e.hidden,
      dateLabel: dayLabel(e.createdAt),
      faculty: e.endorserKind === "teacher",
      formerFaculty: false,
    });
    bySkill.set(e.skillId, group);
  }
  for (const group of bySkill.values()) {
    group.endorsers = new Set(group.items.filter((i) => !i.hidden).map((i) => i.endorser.id)).size;
    group.faculty = group.items.some((i) => i.faculty && !i.hidden);
  }
  return [...bySkill.values()].sort((a, b) => b.endorsers - a.endorsers || a.skillName.localeCompare(b.skillName));
}

type Kind = "code" | "design" | "research" | "docs" | "management" | "other";

export interface EndorseTeammate {
  userId: string;
  name: string;
  avatarUrl: string | null;
  skills: { id: string; name: string; fromVenture: boolean }[];
  given: string[];
  /** Their entries in this venture, each with the skills it shows (evidence must match the skill). */
  evidence: { id: string; description: string; kind: Kind; github: boolean; peerVerified: boolean; skills: string[] }[];
}

export interface EndorseOptions {
  teammates: EndorseTeammate[];
  monthLeft: number;
}

export async function getEndorseOptions(ventureId: string): Promise<EndorseOptions> {
  const r = await (await work()).endorseOptions({ ventureId });
  const rows = (JSON.parse(r.teammatesJson || "[]") as {
    user_id: string;
    profile_visible: boolean;
    skills: { id: string; name: string; from_venture: boolean }[] | null;
    given: string[] | null;
    evidence: { id: string; description: string; kind: Kind; source: string; peer_verified: boolean; skills: string[] | null }[] | null;
  }[]);
  const cards = await cardsFor(rows.map((t) => t.user_id));
  return {
    monthLeft: r.monthLeft,
    teammates: rows.map((t) => ({
      userId: t.user_id,
      name: cards.get(t.user_id)?.name ?? "A teammate",
      avatarUrl: t.profile_visible ? (cards.get(t.user_id)?.avatarUrl ?? null) : null,
      skills: (t.skills ?? []).map((s) => ({ id: s.id, name: s.name, fromVenture: s.from_venture })),
      given: t.given ?? [],
      evidence: (t.evidence ?? []).map((e) => ({
        id: e.id,
        description: e.description,
        kind: e.kind,
        github: e.source === "github",
        peerVerified: e.peer_verified,
        skills: e.skills ?? [],
      })),
    })),
  };
}
