import { beforeEach, describe, expect, it, vi } from "vitest";

const marketDoc = vi.fn();
const getSocietyEvents = vi.fn();
const getPostCards = vi.fn();

vi.mock("@/lib/services/market", () => ({
  marketDoc: (...args: unknown[]) => marketDoc(...args),
}));

vi.mock("@/lib/data/events", () => ({
  getSocietyEvents: (...args: unknown[]) => getSocietyEvents(...args),
}));

vi.mock("@/lib/data/posts", () => ({
  getPostCards: (...args: unknown[]) => getPostCards(...args),
}));

import { getThisWeek } from "@/lib/data/openings";

describe("Openings This Week live events (UX-093)", () => {
  beforeEach(() => {
    marketDoc.mockReset();
    getSocietyEvents.mockReset();
    getPostCards.mockReset();
  });

  it("merges live upcoming society events within 7 days into This Week even when nightly digest is empty", async () => {
    const inTwoDays = new Date(Date.now() + 2 * 86_400_000).toISOString();
    const inTwentyDays = new Date(Date.now() + 20 * 86_400_000).toISOString();
    marketDoc.mockResolvedValue({
      built_at: new Date(Date.now() - 3 * 3600_000).toISOString(),
      posts: [],
      events: [],
      inductions: [],
      ventures: [],
    });
    getSocietyEvents.mockResolvedValue([
      {
        id: "ev-soon",
        title: "Freshly Published Workshop",
        type: "workshop",
        status: "published",
        startsAt: inTwoDays,
        startsLabel: "Thu 10 Dec, 15:00 (PKT)",
        endsAt: inTwoDays,
        location: "Hall 1",
        link: null,
        coverUrl: null,
        society: { id: "s1", name: "ACM", slug: "acm", logoUrl: null },
        university: "NUTECH",
        ownUniversity: true,
        seatsLeft: 40,
        paid: false,
        friendsGoing: 0,
        myStatus: null,
      },
      {
        id: "ev-later",
        title: "Next Month Hackathon",
        type: "hackathon",
        status: "published",
        startsAt: inTwentyDays,
        startsLabel: "Mon 28 Dec, 09:00 (PKT)",
        endsAt: inTwentyDays,
        location: "Hall 2",
        link: null,
        coverUrl: null,
        society: { id: "s1", name: "ACM", slug: "acm", logoUrl: null },
        university: "NUTECH",
        ownUniversity: true,
        seatsLeft: 80,
        paid: false,
        friendsGoing: 0,
        myStatus: null,
      },
    ]);

    const week = await getThisWeek();
    expect(week.events).toHaveLength(1);
    expect(week.events[0]).toMatchObject({
      id: "ev-soon",
      title: "Freshly Published Workshop",
      host: "ACM",
      href: "/events/ev-soon",
    });
    expect(week.upcomingEventsCount).toBe(2);
    expect(week.builtLabel).toContain("Updated nightly");
  });
});
