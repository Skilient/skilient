/**
 * A calendar file (RFC 5545) for one event: one entry per session, or one for the whole event. Used by a guest's
 * "Add to calendar" link (December 2026 rework, part 3.2). Pure, so it is unit-tested.
 */

export interface IcsEvent {
  id: string;
  title: string;
  startsAt: string;
  endsAt: string;
  location: string | null;
  url: string;
  sessions: { title: string | null; startsAt: string; endsAt: string }[];
}

/** 2026-12-21T13:00:00.000Z → 20261221T130000Z */
function stamp(iso: string): string {
  return new Date(iso).toISOString().replace(/[-:]/g, "").replace(/\.\d{3}/, "");
}

/** Escapes text values: backslash, semicolon, comma and new lines. */
export function icsText(s: string): string {
  return s.replace(/\\/g, "\\\\").replace(/;/g, "\;").replace(/,/g, "\\,").replace(/\r?\n/g, "\\n");
}

/** Folds a content line at 75 octets, never inside a UTF-8 character. */
export function foldLine(line: string): string {
  const enc = new TextEncoder();
  const out: string[] = [];
  let cur = "";
  let size = 0;
  for (const ch of line) {
    const n = enc.encode(ch).length;
    const limit = out.length === 0 ? 75 : 74; // continuation lines start with a space
    if (size + n > limit) {
      out.push(cur);
      cur = "";
      size = 0;
    }
    cur += ch;
    size += n;
  }
  out.push(cur);
  return out.join("\r\n ");
}

export function eventIcs(e: IcsEvent, now = new Date()): string {
  const parts = e.sessions.length > 0 ? e.sessions : [{ title: null, startsAt: e.startsAt, endsAt: e.endsAt }];
  const lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Skilient//Events//EN", "CALSCALE:GREGORIAN", "METHOD:PUBLISH"];
  parts.forEach((s, i) => {
    lines.push(
      "BEGIN:VEVENT",
      `UID:${e.id}-${i}@skilient.com`,
      `DTSTAMP:${stamp(now.toISOString())}`,
      `DTSTART:${stamp(s.startsAt)}`,
      `DTEND:${stamp(s.endsAt)}`,
      `SUMMARY:${icsText(s.title && parts.length > 1 ? `${e.title}: ${s.title}` : e.title)}`,
      ...(e.location ? [`LOCATION:${icsText(e.location)}`] : []),
      `URL:${e.url}`,
      `DESCRIPTION:${icsText(`Your ticket and event details: ${e.url}`)}`,
      "END:VEVENT",
    );
  });
  lines.push("END:VCALENDAR");
  return `${lines.map(foldLine).join("\r\n")}\r\n`;
}
