import "server-only";

import { cardsFor } from "@/lib/data/person-cards";
import { ageLabel, dayLabel } from "@/lib/format/time";
import { people } from "@/lib/services/people";
import { ranking } from "@/lib/services/ranking";
import { work } from "@/lib/services/work";

/**
 * /ops ranking reads (PRD 5.13 anti-gaming, 5.26): ring and rapid-gain flags for trust reviewers, exam
 * periods for accounts staff. Every read is a ranking method that checks the role and the two-factor level;
 * names come from people and venture titles from work, in parallel.
 */

export type RankingFlagKind = "ring" | "rapid_gain" | "swap_ring" | "swap_repeat";
export type RankingFlagStatus = "open" | "cleared" | "upheld";

export interface RankingFlagRow {
  id: string;
  kind: RankingFlagKind;
  members: string[];
  gain: number | null;
  fromTotal: number | null;
  toTotal: number | null;
  endorsements: number;
  status: RankingFlagStatus;
  claimedBy: string | null;
  claimedByMe: boolean;
  age: string;
  reviewedLabel: string | null;
}

export async function getRankingFlagQueue(status: "open" | "reviewed"): Promise<RankingFlagRow[]> {
  const r = await (await ranking()).rankingFlagQueue({ status });
  const cards = await cardsFor(r.flags.flatMap((f) => [...f.memberIds, f.claimedBy]));
  return r.flags.map((f) => ({
    id: f.id,
    kind: f.kind as RankingFlagKind,
    members: f.memberIds.map((id) => cards.get(id)?.name ?? "A student"),
    gain: f.gain ?? null,
    fromTotal: f.fromTotal ?? null,
    toTotal: f.toTotal ?? null,
    endorsements: f.endorsements,
    status: f.status as RankingFlagStatus,
    claimedBy: f.claimedBy ? (cards.get(f.claimedBy)?.name ?? null) : null,
    claimedByMe: f.claimedByMe,
    age: ageLabel(f.createdAt),
    reviewedLabel: f.reviewedAt ? dayLabel(f.reviewedAt) : null,
  }));
}

type Points = Partial<Record<"work" | "skills" | "endorsements" | "credentials" | "momentum" | "adjustments" | "total", number>>;

export interface RankingFlagCase {
  id: string;
  kind: RankingFlagKind;
  status: RankingFlagStatus;
  age: string;
  reviewedLabel: string | null;
  reason: string | null;
  reviewer: string | null;
  claimedBy: string | null;
  claimedByMe: boolean;
  /** The reviewer is one of the flagged students: they may look but not decide. */
  isMember: boolean;
  members: { userId: string; name: string; username: string | null; university: string | null; total: number | null; tier: string | null }[];
  endorsements: {
    id: string;
    endorser: string;
    endorsee: string;
    skill: string;
    venture: string;
    ventureStatus: string;
    deliverables: number;
    hidden: boolean;
    dateLabel: string;
  }[];
  gain: {
    reason: "gain" | "completions";
    fromTotal: number;
    toTotal: number;
    gain: number;
    exempt: number;
    completions: number;
    from: Points;
    to: Points;
  } | null;
}

interface CaseJson {
  id: string;
  kind: RankingFlagKind;
  status: RankingFlagStatus;
  created_at: string;
  reviewed_at: string | null;
  reason: string | null;
  reviewed_by: string | null;
  claimed_by: string | null;
  claimed_by_me: boolean | null;
  is_member: boolean;
  detail: {
    reason?: "gain" | "completions";
    from_total?: number;
    to_total?: number;
    gain?: number;
    exempt?: number;
    completions?: number;
    from?: Points;
    to?: Points;
  };
  members: { user_id: string; university_id: string | null; total: number | null; tier: string | null }[];
  endorsements: {
    id: string;
    endorser_id: string;
    endorsee_id: string;
    skill_id: string;
    skill_label: string | null;
    venture_id: string | null;
    venture_status: string;
    deliverables: number;
    hidden: boolean;
    created_at: string;
  }[];
}

export async function getRankingFlagCase(id: string): Promise<RankingFlagCase | null> {
  if (!/^[0-9a-f-]{36}$/i.test(id)) return null;
  const r = await (await ranking()).rankingFlagCase({ id });
  if (!r.found || !r.caseJson) return null;
  const c = JSON.parse(r.caseJson) as CaseJson;
  const d = c.detail ?? {};
  const ventureIds = [...new Set(c.endorsements.map((e) => e.venture_id).filter((v): v is string => Boolean(v)))];
  const [cards, titles] = await Promise.all([
    cardsFor([...c.members.map((m) => m.user_id), ...c.endorsements.flatMap((e) => [e.endorser_id, e.endorsee_id]), c.reviewed_by, c.claimed_by]),
    ventureIds.length ? (await work()).ventureTitles({ ventureIds }) : null,
  ]);
  const venture = new Map((titles?.ventures ?? []).map((v) => [v.ventureId, v.title]));
  const nameOf = (userId: string | null) => (userId ? (cards.get(userId)?.name ?? null) : null);
  return {
    id: c.id,
    kind: c.kind,
    status: c.status,
    age: ageLabel(c.created_at),
    reviewedLabel: c.reviewed_at ? dayLabel(c.reviewed_at) : null,
    reason: c.reason,
    reviewer: nameOf(c.reviewed_by),
    claimedBy: nameOf(c.claimed_by),
    claimedByMe: c.claimed_by_me ?? false,
    isMember: c.is_member,
    members: c.members.map((m) => ({
      userId: m.user_id,
      name: nameOf(m.user_id) ?? "A student",
      username: cards.get(m.user_id)?.username ?? null,
      university: cards.get(m.user_id)?.university ?? null,
      total: m.total,
      tier: m.tier,
    })),
    endorsements: c.endorsements.map((e) => ({
      id: e.id,
      endorser: nameOf(e.endorser_id) ?? "A student",
      endorsee: nameOf(e.endorsee_id) ?? "A student",
      skill: e.skill_label ?? e.skill_id,
      venture: (e.venture_id && venture.get(e.venture_id)) || "A venture",
      ventureStatus: e.venture_status,
      deliverables: e.deliverables,
      hidden: e.hidden,
      dateLabel: dayLabel(e.created_at),
    })),
    gain:
      c.kind === "rapid_gain"
        ? {
            reason: d.reason ?? "gain",
            fromTotal: Number(d.from_total ?? 0),
            toTotal: Number(d.to_total ?? 0),
            gain: Number(d.gain ?? 0),
            exempt: Number(d.exempt ?? 0),
            completions: Number(d.completions ?? 0),
            from: d.from ?? {},
            to: d.to ?? {},
          }
        : null,
  };
}

export interface ExamPeriodRow {
  id: string;
  university: string;
  startsLabel: string;
  endsLabel: string;
  days: number;
  reason: string;
  addedBy: string | null;
  addedLabel: string;
  /** Today (PKT) falls inside it. */
  current: boolean;
  past: boolean;
}

const DAY_MS = 86_400_000;

/** Today's date in Pakistan as YYYY-MM-DD (exam periods are PKT calendar days). */
export function todayPkt(now = new Date()): string {
  return new Date(now.getTime() + 5 * 3_600_000).toISOString().slice(0, 10);
}

export async function getExamPeriods(): Promise<ExamPeriodRow[]> {
  const [r, unis] = await Promise.all([(await ranking()).examPeriodList({}), getUniversityOptions()]);
  const cards = await cardsFor(r.periods.map((p) => p.createdBy));
  const uniName = new Map(unis.map((u) => [u.id, u.name]));
  const today = todayPkt();
  return r.periods.map((p) => ({
    id: p.id,
    university: uniName.get(p.universityId) ?? "A university",
    startsLabel: dayLabel(p.startsOn),
    endsLabel: dayLabel(p.endsOn),
    days: Math.round((Date.parse(p.endsOn) - Date.parse(p.startsOn)) / DAY_MS) + 1,
    reason: p.reason,
    addedBy: p.createdBy ? (cards.get(p.createdBy)?.name ?? null) : null,
    addedLabel: dayLabel(p.createdAt),
    current: p.startsOn <= today && today <= p.endsOn,
    past: p.endsOn < today,
  }));
}

/** Every university on the HEC list, for the exam-period picker. */
export async function getUniversityOptions(): Promise<{ id: string; name: string }[]> {
  const r = await (await people()).listUniversities({});
  return r.universities.map((u) => ({ id: u.id, name: u.name })).sort((a, b) => a.name.localeCompare(b.name));
}
