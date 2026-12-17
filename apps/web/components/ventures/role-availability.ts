/**
 * Clear role availability copy (UX-069): avoids ambiguous "1 of 1 place open"
 * by showing "1 place open" when empty, or "<left> open · <filled> of <slots> filled" when partially filled.
 */
export function formatRoleAvailability(slots: number, filled: number, ventureOpen: boolean): string {
  const left = Math.max(0, slots - filled);
  if (left === 0) return "Filled";
  if (!ventureOpen) return "Closed";
  const placeWord = left === 1 ? "place" : "places";
  if (filled === 0) return `${left} ${placeWord} open`;
  return `${left} ${placeWord} open · ${filled} of ${slots} filled`;
}
