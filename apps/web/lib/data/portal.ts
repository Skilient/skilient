import "server-only";

import { unstable_rethrow } from "next/navigation";
import { cache } from "react";
import type { Portals } from "@/lib/auth/gate";
import type { Tier } from "@/components/ui/tier-badge";
import { pktDate } from "@/lib/format/time";
import type { TipId } from "@/lib/tips";
import { getMyScore } from "@/lib/data/ranking";
import { people } from "@/lib/services/people";

/**
 * Student portal reads (PRD 5.25, 5.27): the tour and tip state and the Home progress card (next step, to-do
 * count, getting-started checklist), from people (W13), answering only for the signed-in student.
 */

export interface TourState {
  started: boolean;
  step: number;
  completed: boolean;
  skipped: boolean;
}

/** One people call per request: UI state, tips seen and the tour's progress. */
const learnState = cache(async (tour: string) => (await people()).learnState({ tour }));

const orNull = (e: unknown) => {
  unstable_rethrow(e);
  return null;
};

export const getTourState = cache(async (tour: "student" | "faculty" | "recruiter" | "uni_admin"): Promise<TourState> => {
  const t = (await learnState(tour).catch(orNull))?.tour;
  return { started: t?.started === true, step: t?.step ?? 0, completed: t?.completed === true, skipped: t?.skipped === true };
});

export const getSeenTips = cache(async (): Promise<Set<string>> => new Set((await learnState("student").catch(orNull))?.tipsSeen ?? []));

export async function tipSeen(id: TipId): Promise<boolean> {
  return (await getSeenTips()).has(id);
}

export interface NextAction {
  key: string;
  title: string;
  body: string;
  href: string;
}

export interface TodoCounts {
  total: number;
  requests: number;
  applications: number;
  invites: number;
  confirm: number;
  endorse: number;
}

export interface ChecklistItem {
  key: string;
  label: string;
  href: string;
  done: boolean;
  points: number | null;
  note: string | null;
}

export interface ProgressCard {
  /** Dismissed for today (Pakistan time). */
  dismissed: boolean;
  scored: boolean;
  tier: Tier | null;
  points: number;
  action: NextAction;
  todo: TodoCounts;
  checklist: { items: ChecklistItem[]; done: number; total: number; dismissed: boolean };
}

const NO_TODO: TodoCounts = { total: 0, requests: 0, applications: 0, invites: 0, confirm: 0, endorse: 0 };

export const getNextBestAction = cache(async (): Promise<NextAction | null> => {
  const a = await (await people()).nextBestAction({}).catch(orNull);
  if (!a || !a.title) return null;
  return { key: a.key, title: a.title, body: a.body, href: a.href };
});

export const getProgressCard = cache(async (userId: string): Promise<ProgressCard> => {
  void userId;
  const p = await people();
  const [a, todo, list, state, score] = await Promise.all([p.nextBestAction({}), p.todoCounts({}).catch(orNull), p.gettingStarted({}).catch(orNull), learnState("student").catch(orNull), getMyScore()]);
  const ui = new Map((state?.ui ?? []).map((r) => [r.key, JSON.parse(r.valueJson || "null") as unknown]));
  const c = {
    items: (list?.items ?? []).map((i) => ({ key: i.key, label: i.label, href: i.href, done: i.done, points: i.hasPoints ? i.points : null, note: i.note || null })),
    done: list?.done ?? 0,
    total: list?.total ?? 0,
  };
  const t = todo ? { total: todo.total, requests: todo.requests, applications: todo.applications, invites: todo.invites, confirm: todo.confirm, endorse: todo.endorse } : {};
  return {
    dismissed: ui.get("progress_card_dismissed_on") === pktDate(),
    scored: score.scored,
    tier: score.scored ? score.tier : null,
    points: score.scored ? score.total : 0,
    action: { key: a.key, title: a.title, body: a.body, href: a.href },
    todo: { ...NO_TODO, ...t },
    checklist: { ...c, dismissed: ui.get("checklist_dismissed") === true },
  };
});

export const OPPORTUNITY_TABS = [
  { key: "for_you", label: "For you" },
  { key: "jobs", label: "Jobs" },
  { key: "contact_requests", label: "Contact requests" },
  { key: "applications", label: "Applications" },
  { key: "competitions", label: "Competitions and hackathons" },
  { key: "job_fairs", label: "Job fairs" },
  { key: "ideas", label: "Project ideas" },
] as const;
export type OpportunityTab = (typeof OPPORTUNITY_TABS)[number]["key"];

/** Tabs and item kinds that belong to a portal, hidden while it is closed (phase 14). */
const RECRUITER_TABS: readonly OpportunityTab[] = ["jobs", "contact_requests", "applications", "job_fairs"];
const UNIVERSITY_TABS: readonly OpportunityTab[] = ["job_fairs"];
const RECRUITER_KINDS = new Set(["job", "contact_request", "application", "job_fair", "fair"]);

/** The Opportunities tabs a student sees with these portals open. */
export function visibleOpportunityTabs(portals: Portals) {
  return OPPORTUNITY_TABS.filter(
    (t) => (portals.recruiter || !RECRUITER_TABS.includes(t.key)) && (portals.university || !UNIVERSITY_TABS.includes(t.key)),
  );
}

/** For you mixes kinds: drop the closed portals' items. */
export function visibleOpportunities<T extends { kind: string }>(items: T[], portals: Portals): T[] {
  return portals.recruiter && portals.university ? items : items.filter((o) => !RECRUITER_KINDS.has(o.kind));
}

export interface Opportunity {
  id: string;
  kind: string;
  title: string;
  orgName: string | null;
  detail: string | null;
  href: string;
  startsAt: string | null;
  /** Labelled "Sponsored" on the Jobs tab only. */
  sponsored: boolean;
}
