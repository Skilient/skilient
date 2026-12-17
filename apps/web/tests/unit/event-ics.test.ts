import { describe, expect, it } from "vitest";
import { eventIcs, foldLine, icsText } from "@/lib/events/ics";

const base = {
  id: "0193b7c2-0000-7000-8000-000000000001",
  title: "Robotics night, part 1; demos",
  startsAt: "2026-12-21T13:00:00.000Z",
  endsAt: "2026-12-21T15:30:00.000Z",
  location: "Hall B\nNUTECH",
  url: "https://skilient.com/events/0193b7c2-0000-7000-8000-000000000001",
  sessions: [],
};

describe("event calendar file", () => {
  it("escapes text and uses CRLF", () => {
    expect(icsText("a,b;c\\d\ne")).toBe("a\\,b\;c\\\\d\\ne");
    const ics = eventIcs(base, new Date("2026-12-14T00:00:00Z"));
    expect(ics.startsWith("BEGIN:VCALENDAR\r\nVERSION:2.0\r\n")).toBe(true);
    expect(ics.endsWith("END:VCALENDAR\r\n")).toBe(true);
    expect(ics).toContain("DTSTART:20261221T130000Z\r\n");
    expect(ics).toContain("DTEND:20261221T153000Z\r\n");
    expect(ics).toContain("SUMMARY:Robotics night\\, part 1\; demos\r\n");
    expect(ics).toContain("LOCATION:Hall B\\nNUTECH\r\n");
    expect(ics.match(/BEGIN:VEVENT/g)).toHaveLength(1);
  });

  it("writes one entry per session", () => {
    const ics = eventIcs({
      ...base,
      location: null,
      sessions: [
        { title: "Day 1", startsAt: "2026-12-21T05:00:00Z", endsAt: "2026-12-21T12:00:00Z" },
        { title: "Day 2", startsAt: "2026-12-22T05:00:00Z", endsAt: "2026-12-22T12:00:00Z" },
      ],
    });
    expect(ics.match(/BEGIN:VEVENT/g)).toHaveLength(2);
    expect(ics).toContain("SUMMARY:Robotics night\\, part 1\; demos: Day 2");
    expect(ics).toContain(`UID:${base.id}-1@skilient.com`);
    expect(ics).not.toContain("LOCATION:");
  });

  it("folds long lines at 75 octets without splitting a character", () => {
    const folded = foldLine(`SUMMARY:${"é".repeat(60)}`);
    for (const l of folded.split("\r\n")) expect(new TextEncoder().encode(l).length).toBeLessThanOrEqual(75);
    expect(folded.split("\r\n ").join("")).toBe(`SUMMARY:${"é".repeat(60)}`);
  });
});
