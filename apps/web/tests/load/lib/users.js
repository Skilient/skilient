/**
 * Pure JavaScript account naming & pairing helpers shared by k6 journeys and Vitest unit tests.
 * Zero Node (`node:*`) or k6-only imports so both k6 (goja) and Node/Vitest can import it directly.
 * Kept 100% identical to `apps/web/scripts/load/lib.mjs` (verified by tests/unit/load-test.test.ts).
 */

export const DEFAULT_LOAD_DOMAIN = "nutech.edu.pk";

const pad = (n, width = 5) => String(n).padStart(width, "0");

/** The n-th synthetic student email (1-based). */
export function userEmail(n, domain = DEFAULT_LOAD_DOMAIN) {
  return `load-${pad(n)}@${domain}`;
}

/** The n-th synthetic student username / handle (1-based). */
export function username(n) {
  return `load_${pad(n)}`;
}

/** The s-th officer account email (1-based; two per society). */
export function officerEmail(s, domain = DEFAULT_LOAD_DOMAIN) {
  return `load-officer-${pad(s, 2)}@${domain}`;
}

/** The s-th officer account username (1-based). */
export function officerUsername(s) {
  return `load_officer_${pad(s, 2)}`;
}

/** The k6 chat partner of student n: the student half the population away, so pairs never overlap. */
export function partnerOf(n, users) {
  const half = Math.floor(users / 2);
  return ((n - 1 + half) % users) + 1;
}
