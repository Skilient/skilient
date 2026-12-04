import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    // Each file that touches the database starts its own Postgres; more at once than this exhausts memory
    // on a laptop with the testcontainers reaper off (decision 2026-11-25).
    maxWorkers: 3,
    projects: [
      { test: { name: "unit", include: ["test/unit/**/*.test.ts"] } },
      { test: { name: "refusal", include: ["test/refusal/**/*.test.ts"], testTimeout: 60_000, hookTimeout: 120_000 } },
      { test: { name: "import", include: ["test/import/**/*.test.ts"], testTimeout: 90_000, hookTimeout: 180_000 } },
      { test: { name: "budget", include: ["test/budget/**/*.test.ts"], testTimeout: 120_000, hookTimeout: 180_000 } },
      { test: { name: "contract", include: ["test/contract/**/*.test.ts"], testTimeout: 60_000, hookTimeout: 180_000 } },
      // Service-level journeys mirroring the leaderboard and score specs, and the hand-offs other services left for W6.
      { test: { name: "journeys", include: ["test/journeys/**/*.test.ts"], testTimeout: 90_000, hookTimeout: 180_000 } },
      // The goldens, and the W6 done-when: the nightly run reproduces docs/ranking-reference.md from ranking's own schema.
      { test: { name: "golden", include: ["test/golden/**/*.test.ts"], testTimeout: 120_000, hookTimeout: 120_000 } },
    ],
  },
});
