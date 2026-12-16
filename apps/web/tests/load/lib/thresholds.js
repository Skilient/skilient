/**
 * k6 performance thresholds for W15 (Azure Load Testing).
 *
 * Pure JS module (zero k6-only imports) so Vitest unit tests import and verify it directly.
 *
 * Two threshold profiles (selected via `LOAD_THRESHOLDS`):
 *   - `prd` (default): PRD 10 launch gates (real-user p75 unless noted, plus correctness invariants).
 *   - `strict`: W15 Azure backend server budgets from `docs/azure/prd.md` (measured in-region at p95).
 *   - `none`: disables threshold gating (exploratory / soak runs).
 */

const BASE_RELIABILITY = Object.freeze({
  // "Launch requires all targets met with no errors above 0.1%."
  http_req_failed: ["rate<0.001"],
  checks: ["rate>0.999"],
});

const CORRECTNESS_GATES = Object.freeze({
  // Correctness under load: no event confirms more seats than it has, and no ticket checks in twice.
  oversold: ["count==0"],
  double_checkin: ["count==0"],
});

/** Browser Core Web Vitals & PDF export gates (enabled when `vitals: true` or `mode: "vitals"`). */
const VITALS_THRESHOLDS = Object.freeze({
  // CV or Record PDF <= 10 s p95 (both PRD 10 and docs/azure/prd.md).
  pdf_ready: ["p(95)<10000"],
  // Core Web Vitals on Lighthouse mobile profile (k6 browser, "vitals" scenario).
  browser_web_vital_lcp: ["p(75)<2500"],
  browser_web_vital_inp: ["p(75)<200"],
  browser_web_vital_cls: ["p(75)<0.1"],
});

/** PRD 10 launch gates (API + realtime + correctness). */
const PRD_API_THRESHOLDS = Object.freeze({
  ...BASE_RELIABILITY,
  // Server response (TTFB) from Pakistan <= 600 ms p75.
  page_data: ["p(75)<600"],
  // Feed first page visible <= 1.5 s p75.
  feed_first_page: ["p(75)<1500"],
  // Next feed page <= 400 ms p75.
  feed_next_page: ["p(75)<400"],
  // Survey tick/cross saved <= 500 ms p75.
  survey_saved: ["p(75)<500"],
  // Chat message delivered <= 1 s p95 (send -> recipient realtime frame).
  chat_delivered: ["p(95)<1000"],
  // Search results <= 300 ms p95.
  search_results: ["p(95)<300"],
  // Notification badge update <= 2 s p75 (comment -> notify consumer -> realtime badge frame).
  badge_update: ["p(75)<2000"],
  // Derived: Openings and My Record first view, same as feed first page (1.5 s p75).
  openings_ready: ["p(75)<1500"],
  record_ready: ["p(75)<1500"],
  // Derived: event registration and check-in scan writes, same as survey save (500 ms p75).
  event_registered: ["p(75)<500"],
  event_checked_in: ["p(75)<500"],
  ...CORRECTNESS_GATES,
});

/**
 * W15 Azure server p95 budgets from `docs/azure/prd.md` ("Performance budgets"):
 *   - Server response (web + services): p95 < 250 ms (`page_data`)
 *   - Feed, first page (feed data):     p95 < 120 ms (`feed_first_page`)
 *   - Feed, next page:                  p95 < 60 ms  (`feed_next_page`)
 *   - Survey tick or cross:             p95 < 40 ms  (`survey_saved`)
 *   - Chat message delivered:           p95 < 150 ms (`chat_delivered`)
 *   - Search results:                   p95 < 80 ms  (`search_results`)
 *   - Notification badge update:        p95 < 500 ms (`badge_update`)
 *   - Event check-in scan:              p95 < 60 ms  (`event_checked_in`)
 *   - CV or Record PDF:                 p95 < 10000 ms (`pdf_ready`, when vitals enabled)
 */
const STRICT_API_THRESHOLDS = Object.freeze({
  ...BASE_RELIABILITY,
  page_data: ["p(95)<250"],
  feed_first_page: ["p(95)<120"],
  feed_next_page: ["p(95)<60"],
  survey_saved: ["p(95)<40"],
  chat_delivered: ["p(95)<150"],
  search_results: ["p(95)<80"],
  badge_update: ["p(95)<500"],
  // Page reads inherit the 250 ms server response p95 budget.
  openings_ready: ["p(95)<250"],
  record_ready: ["p(95)<250"],
  // Registration under ticket row lock inherits the 250 ms server response p95 budget.
  event_registered: ["p(95)<250"],
  event_checked_in: ["p(95)<60"],
  ...CORRECTNESS_GATES,
});

export const PROFILES = Object.freeze({
  prd: PRD_API_THRESHOLDS,
  strict: STRICT_API_THRESHOLDS,
  vitals: VITALS_THRESHOLDS,
});

export const THRESHOLD_PROFILES = PROFILES;

function cloneThresholds(obj) {
  const out = {};
  for (const [key, rules] of Object.entries(obj)) {
    out[key] = [...rules];
  }
  return out;
}

/**
 * Returns a fresh k6 `thresholds` object for the requested profile, mode, and vitals flag.
 *
 * @param {object} [opts]
 * @param {"prd"|"strict"|"relaxed"|"none"} [opts.profile="prd"]
 * @param {boolean} [opts.vitals=false]
 * @param {"api"|"vitals"|"all"} [opts.mode="api"]
 * @returns {Record<string, string[]>}
 */
export function thresholdsFor({ profile = "prd", vitals = false, mode = "api" } = {}) {
  const normalized = String(profile || "prd").trim().toLowerCase();
  if (normalized === "none") return {};

  const resolvedProfile = normalized === "relaxed" ? "prd" : normalized;
  if (resolvedProfile !== "prd" && resolvedProfile !== "strict") {
    throw new Error(`Unknown LOAD_THRESHOLDS profile "${profile}" (expected "prd", "strict", or "none")`);
  }

  const normalizedMode = String(mode || "api").trim().toLowerCase();
  if (normalizedMode !== "api" && normalizedMode !== "vitals" && normalizedMode !== "all") {
    throw new Error(`Unknown LOAD_MODE "${mode}" (expected "api", "vitals", or "all")`);
  }

  if (normalizedMode === "vitals") {
    return cloneThresholds({
      ...BASE_RELIABILITY,
      ...VITALS_THRESHOLDS,
    });
  }

  const apiBase = resolvedProfile === "strict" ? STRICT_API_THRESHOLDS : PRD_API_THRESHOLDS;
  const includeVitals = Boolean(vitals) || normalizedMode === "all";
  return cloneThresholds(includeVitals ? { ...apiBase, ...VITALS_THRESHOLDS } : apiBase);
}

/**
 * Default full PRD 10 thresholds map (API + vitals + correctness), preserved for backwards
 * compatibility with existing unit tests.
 */
export const THRESHOLDS = thresholdsFor({ profile: "prd", vitals: true, mode: "api" });
