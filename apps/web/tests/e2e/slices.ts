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
  "onboarding.spec.ts": { slice: "a", ported: true },
  "friends.spec.ts": { slice: "a", ported: true },
  "student-portal.spec.ts": { slice: "a", ported: true },
  "explore.spec.ts": { slice: "a", ported: true },
  "platform.spec.ts": { slice: "a", ported: true },
  "gallery.spec.ts": { slice: "a", ported: true },
  "marketing.spec.ts": { slice: "a", ported: true },
  "marketing-pages.spec.ts": { slice: "a", ported: true },
  "analytics.spec.ts": { slice: "a", ported: true },
  "portals.spec.ts": { slice: "a", ported: true },
  "new-look.spec.ts": { slice: "a", ported: true },
  "csp-sweep.spec.ts": { slice: "a", ported: true },
  "design-gates.spec.ts": { slice: "a", ported: true },
  // B: social and real-time (content, messaging, realtime, media, notify)
  "feed.spec.ts": { slice: "b", ported: true },
  "posts.spec.ts": { slice: "b", ported: true },
  "comments.spec.ts": { slice: "b", ported: true },
  "survey.spec.ts": { slice: "b", ported: true },
  "chat.spec.ts": { slice: "b", ported: true },
  "chat-extras.spec.ts": { slice: "b", ported: true },
  "notifications.spec.ts": { slice: "b", ported: true },
  "community.spec.ts": { slice: "b", ported: true },
  // C: proof and record (work, ranking, community, credentials)
  "ventures.spec.ts": { slice: "c", ported: true },
  "github.spec.ts": { slice: "c", ported: true },
  "endorsements.spec.ts": { slice: "c", ported: true },
  "credentials.spec.ts": { slice: "c", ported: true },
  "code-checks.spec.ts": { slice: "c", ported: true },
  "levels.spec.ts": { slice: "c", ported: true },
  "leaderboard.spec.ts": { slice: "c", ported: true },
  "ranking-ops.spec.ts": { slice: "c", ported: true },
  "growth.spec.ts": { slice: "c", ported: true },
  "societies.spec.ts": { slice: "c", ported: true },
  "record.spec.ts": { slice: "c", ported: true },
  "cv.spec.ts": { slice: "c", ported: true },
  "cv-keys.spec.ts": { slice: "c", ported: true },
  // D: portals, staff and money (market, trust, billing)
  "recruiter.spec.ts": { slice: "d", ported: true },
  "uni.spec.ts": { slice: "d", ported: true },
  "billing.spec.ts": { slice: "d", ported: true },
  "reports.spec.ts": { slice: "d", ported: true },
  "sanctions-appeals.spec.ts": { slice: "d", ported: true },
  "ops-shell.spec.ts": { slice: "d", ported: true },
  "ops-wrapup.spec.ts": { slice: "d", ported: true },
  "users-view-as.spec.ts": { slice: "d", ported: true },
  "config-metrics.spec.ts": { slice: "d", ported: true },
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
