import { toCsv } from "@/lib/uni/csv";

const pktDateTime = new Intl.DateTimeFormat("en-GB", {
  day: "numeric",
  month: "short",
  year: "numeric",
  hour: "2-digit",
  minute: "2-digit",
  hour12: false,
  timeZone: "Asia/Karachi",
});

/** Human-readable timestamp in Asia/Karachi PKT for CSV exports (UX-140), e.g. "24 Nov 2026, 06:01". */
export function formatExportTimestamp(value: unknown): string {
  if (typeof value !== "string" || !value.trim()) return "";
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return value;
  return pktDateTime.format(d);
}

function answerText(a: unknown): string {
  if (typeof a !== "string") return "";
  if (!a.startsWith("[")) return a;
  try {
    return (JSON.parse(a) as string[]).join("; ");
  } catch {
    return a;
  }
}

/**
 * Builds the UTF-8 BOM-prefixed CSV for event attendee exports (UX-140).
 * Every cell is quoted and formula-escaped via `toCsv`.
 */
export function buildEventAttendeesCsv(questions: readonly string[], rows: readonly Record<string, unknown>[]): string {
  const csv = toCsv([
    ["Name", "Username", "Guest email", "Department", "Batch", "Status", "Ticket", "Team", "Registered at", "Sessions checked in", ...questions],
    ...rows.map((r) => [
      r.name,
      r.username,
      // A guest registered without an account: the host sees the address they gave (part 3.2).
      r.guest === true ? r.email : "",
      r.department,
      r.batch,
      r.status,
      r.ticket,
      r.team,
      formatExportTimestamp(r.registered_at),
      r.checked_in_sessions,
      ...questions.map((_, i) => answerText(((r.answers ?? []) as unknown[])[i])),
    ]),
  ]);
  return `\uFEFF${csv}`;
}
