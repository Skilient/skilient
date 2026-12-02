/**
 * W13: which slice ports each spec to the new backend (tools/e2e-stack), and whether it has been ported.
 * `E2E_SLICE=a|b|c|d` runs one slice's files; CI runs the ported ones (`E2E_PORTED=1`) until W13 phase D, when
 * every spec is ported and this list stays only as the record of who owns what. Faculty portal specs are
 * skipped (decision 11 of 2026-11-22).
 */
export type Slice = "a" | "b" | "c" | "d";

export const SPEC_SLICES: Record<string, { slice: Slice; ported: boolean; faculty?: true }> = {
  // A: foundation (identity, people, the shell, auth, marketing, cross-cutting sweeps)
  "auth.spec.ts": { slice: "a", ported: true },
  "onboarding.spec.ts": { slice: "a", ported: false },
  "friends.spec.ts": { slice: "a", ported: false },
  "student-portal.spec.ts": { slice: "a", ported: false },
  "explore.spec.ts": { slice: "a", ported: false },
  "platform.spec.ts": { slice: "a", ported: false },
  "gallery.spec.ts": { slice: "a", ported: false },
  "marketing.spec.ts": { slice: "a", ported: false },
  "marketing-pages.spec.ts": { slice: "a", ported: false },
  "analytics.spec.ts": { slice: "a", ported: false },
  "portals.spec.ts": { slice: "a", ported: false },
  "new-look.spec.ts": { slice: "a", ported: false },
  "csp-sweep.spec.ts": { slice: "a", ported: false },
  "design-gates.spec.ts": { slice: "a", ported: false },
  // B: social and real-time (content, messaging, realtime, media, notify)
  "feed.spec.ts": { slice: "b", ported: false },
  "posts.spec.ts": { slice: "b", ported: false },
  "comments.spec.ts": { slice: "b", ported: false },
  "survey.spec.ts": { slice: "b", ported: false },
  "chat.spec.ts": { slice: "b", ported: false },
  "chat-extras.spec.ts": { slice: "b", ported: false },
  "notifications.spec.ts": { slice: "b", ported: false },
  "community.spec.ts": { slice: "b", ported: false },
  // C: proof and record (work, ranking, community, credentials)
  "ventures.spec.ts": { slice: "c", ported: false },
  "github.spec.ts": { slice: "c", ported: false },
  "endorsements.spec.ts": { slice: "c", ported: false },
  "credentials.spec.ts": { slice: "c", ported: false },
  "code-checks.spec.ts": { slice: "c", ported: false },
  "levels.spec.ts": { slice: "c", ported: false },
  "leaderboard.spec.ts": { slice: "c", ported: false },
  "ranking-ops.spec.ts": { slice: "c", ported: false },
  "growth.spec.ts": { slice: "c", ported: false },
  "societies.spec.ts": { slice: "c", ported: false },
  "record.spec.ts": { slice: "c", ported: false },
  "cv.spec.ts": { slice: "c", ported: false },
  "cv-keys.spec.ts": { slice: "c", ported: false },
  // D: portals, staff and money (market, trust, billing)
  "recruiter.spec.ts": { slice: "d", ported: false },
  "uni.spec.ts": { slice: "d", ported: false },
  "billing.spec.ts": { slice: "d", ported: false },
  "reports.spec.ts": { slice: "d", ported: false },
  "sanctions-appeals.spec.ts": { slice: "d", ported: false },
  "ops-shell.spec.ts": { slice: "d", ported: false },
  "ops-wrapup.spec.ts": { slice: "d", ported: false },
  "users-view-as.spec.ts": { slice: "d", ported: false },
  "config-metrics.spec.ts": { slice: "d", ported: false },
  "teacher.spec.ts": { slice: "d", ported: false, faculty: true },
};

/** The spec files this run should load (Playwright `testMatch`), from E2E_SLICE and E2E_PORTED. */
export function selectedSpecs(env: Record<string, string | undefined> = process.env): string[] {
  const slice = env.E2E_SLICE as Slice | undefined;
  const portedOnly = env.E2E_PORTED === "1";
  return Object.entries(SPEC_SLICES)
    .filter(([, s]) => !s.faculty && (!slice || s.slice === slice) && (!portedOnly || s.ported))
    .map(([file]) => `**/${file}`);
}
