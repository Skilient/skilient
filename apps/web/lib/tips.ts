/**
 * First-visit tip cards (PRD 5.27): two lines on what a page is for, with "Show me more"
 * expanding inline. Ids match public.tips_seen's check constraint. Client-safe.
 */
export const TIP_IDS = ["opportunities", "venture", "cv", "score", "privacy", "swaps", "paths", "credentials"] as const;
export type TipId = (typeof TIP_IDS)[number];

export const TIPS: Record<TipId, { title: string; body: string; more: string }> = {
  opportunities: {
    title: "How Openings works",
    body: "Each card shows its newest opening. Matches for your proved skills come first. Nothing is ordered by payment.",
    more: "Venture roles, inductions, events, project ideas, path squares and Skill swap teachers each have a card. This week updates nightly.",
  },
  venture: {
    title: "What a venture is",
    body: "A venture is a project you build with a team. Log your work and a teammate confirms it.",
    more: "Finished ventures count most toward your rank. Teammates can endorse each other's skills once the work is done.",
  },
  cv: {
    title: "Your verified CV",
    body: "Everything on it is checked and signed, so anyone can verify it wasn't edited. You pick which sections to show.",
    more: "Each version has a code anyone can check on the verify page. Share links open your newest version and revoke immediately.",
  },
  score: {
    title: "How your score works",
    body: "Only you see your points. Others see your tier and rank, never the number.",
    more: "Proof (verified work, skills, endorsements, credentials) never fades. Momentum fades when you're inactive. See your evidence below.",
  },
  privacy: {
    title: "Your privacy controls",
    body: "You decide who sees your profile and whether you appear on leaderboards.",
    more: "Changes apply right away. Blocking someone hides you from each other everywhere, and you can undo it here.",
  },
  swaps: {
    title: "How Skill swap works",
    body: "Add skills you want to learn to find seniors, or offer any skill proved at L2 (authored code) or higher.",
    more: "After each session, the learner confirms the time spent. Confirmed hours become a Taught entry on the teacher's Record.",
  },
  paths: {
    title: "How paths work",
    body: "Paths show the skills seniors proved for a role, in order. Follow a path to turn each square into a task.",
    more: "Open any square to see what it needs and start a proof task. Finished tasks count toward your skill levels.",
  },
  credentials: {
    title: "How credentials work",
    body: "Upload a PDF or clear photo of a course or exam certificate. A Skilient reviewer checks it first.",
    more: "Your file stays private to you and the reviewer. Certificates from recognised issuers count 1.5x toward your score.",
  },
};

/** Portal-aware wording for first-visit tips (UX-046): mentions recruiters only while the recruiter portal is open. */
export function tipFor(id: TipId, portals?: { recruiter: boolean }): { title: string; body: string; more: string } {
  const base = TIPS[id];
  if (!portals?.recruiter) return base;
  if (id === "cv") {
    return {
      ...base,
      body: "Everything on it is checked and signed, so a recruiter can confirm it wasn't edited. You choose which sections to show.",
    };
  }
  if (id === "privacy") {
    return {
      ...base,
      body: "You decide who sees your profile, whether recruiters can find you and whether you appear on leaderboards.",
    };
  }
  return base;
}
