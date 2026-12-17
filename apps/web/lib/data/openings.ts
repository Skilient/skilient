import "server-only";

import { marketDoc } from "@/lib/services/market";
import { getSocietyEvents } from "@/lib/data/events";
import { ageLabel, dayLabel, eventTime, futureTime } from "@/lib/format/time";
import { CATEGORY_META, OPENING_CATEGORIES, type OpeningCategory, type OpeningSort } from "@/lib/openings/constants";
import { getPostCards } from "@/lib/data/posts";
import type { PostCardData } from "@/lib/data/posts";

/**
 * Openings (PRD 5.34). The grid is one SQL call (`openings_overview()`); a category page is one
 * call (`openings()`); This week is one call plus the post cards (post_cards, so each post is
 * checked with can_view_post for the reader). Dates are formatted here, on the server.
 */

interface RawItem {
  id: string | null;
  kind: string;
  title: string;
  host: string | null;
  detail: string | null;
  href: string;
  deadline: string | null;
  created_at: string | null;
  matched: boolean;
}

interface RawCard {
  category: string;
  count: number;
  updated_at: string | null;
  latest: { title: string; host: string | null; deadline: string | null; href: string; detail: string | null } | null;
  new: boolean;
}

export interface OpeningCard {
  category: OpeningCategory;
  count: number;
  updatedLabel: string | null;
  isNew: boolean;
  latest: { title: string; host: string | null; deadlineLabel: string | null; href: string } | null;
}

export interface OpeningsOverview {
  university: string;
  cards: OpeningCard[];
}

const isCategory = (c: string): c is OpeningCategory => (OPENING_CATEGORIES as readonly string[]).includes(c);

/** "closes 20 Nov" for a deadline; events show their start. */
function deadlineLabel(category: OpeningCategory, deadline: string | null): string | null {
  if (!deadline) return null;
  return category === "events" ? `register by ${futureTime(deadline)}` : `closes ${dayLabel(deadline)}`;
}

export async function getOpeningsOverview(): Promise<OpeningsOverview> {
  const raw = await marketDoc<{ university: string | null; cards: RawCard[] }>((m) => m.openingsOverview({}));
  return {
    university: raw.university ?? "your university",
    cards: (raw.cards ?? [])
      .filter((c) => isCategory(c.category))
      .map((c) => {
        const category = c.category as OpeningCategory;
        return {
          category,
          count: c.count ?? 0,
          updatedLabel: c.updated_at ? `updated ${ageLabel(c.updated_at)} ago` : null,
          isNew: Boolean(c.new),
          latest: c.latest
            ? { title: c.latest.title, host: c.latest.host, deadlineLabel: deadlineLabel(category, c.latest.deadline), href: c.latest.href }
            : null,
        };
      }),
  };
}

export interface OpeningItem {
  key: string;
  kind: string;
  title: string;
  host: string | null;
  detail: string | null;
  href: string;
  deadlineLabel: string | null;
  postedLabel: string | null;
  matched: boolean;
}

export interface OpeningsPage {
  category: OpeningCategory;
  total: number;
  items: OpeningItem[];
  next: number | null;
}

export async function getOpenings(
  category: OpeningCategory,
  opts: { sort: OpeningSort; matched: boolean; q: string; after?: number },
): Promise<OpeningsPage> {
  const raw = await marketDoc<{ total: number; items: RawItem[]; next: number | null }>((m) => m.openings({ category: category, sort: opts.sort, matchedOnly: opts.matched, query: opts.q, after: opts.after ?? 0 }));
  return {
    category,
    total: raw.total ?? 0,
    next: raw.next ?? null,
    items: (raw.items ?? []).map((i, n) => ({
      key: `${i.id ?? i.href}-${n}`,
      kind: i.kind,
      title: i.title,
      host: i.host,
      detail: i.detail,
      href: i.href,
      deadlineLabel: deadlineLabel(category, i.deadline),
      postedLabel: i.created_at ? dayLabel(i.created_at) : null,
      matched: i.matched,
    })),
  };
}

export interface ThisWeek {
  builtLabel: string | null;
  posts: (PostCardData & { informative: number })[];
  events: { id: string; title: string; host: string; whenLabel: string; href: string }[];
  /** Total live upcoming society events (including those more than 7 days out, UX-093). */
  upcomingEventsCount: number;
  inductions: { id: string; title: string; host: string; deadlineLabel: string; href: string }[];
  ventures: { id: string; title: string; type: string; href: string }[];
}

export async function getThisWeek(): Promise<ThisWeek> {
  const [raw, liveUpcoming] = await Promise.all([
    marketDoc<{
      built_at: string | null;
      posts: { id: string; informative: number }[];
      events: { id: string; title: string; host: string; starts_at: string; href: string }[];
      inductions: { id: string; title: string; host: string; deadline: string; href: string }[];
      ventures: { id: string; title: string; type: string; href: string }[];
    }>((m) => m.openingsThisWeek({})),
    getSocietyEvents("upcoming", null).catch(() => []),
  ]);
  const informative = new Map((raw.posts ?? []).map((p) => [p.id, p.informative]));
  const cards = informative.size ? await getPostCards([...informative.keys()]) : [];

  // UX-093: merge live upcoming society events (within 7 days) so freshly published events show
  // up immediately instead of waiting for the nightly digest snapshot.
  const nowMs = Date.now();
  const weekAheadMs = nowMs + 7 * 86_400_000;
  const eventMap = new Map<string, { id: string; title: string; host: string; startsMs: number; whenLabel: string; href: string }>();
  for (const e of raw.events ?? []) {
    const startsMs = Date.parse(e.starts_at);
    eventMap.set(e.id, {
      id: e.id,
      title: e.title,
      host: e.host,
      startsMs: Number.isNaN(startsMs) ? Number.MAX_SAFE_INTEGER : startsMs,
      whenLabel: eventTime(e.starts_at),
      href: e.href,
    });
  }
  const activeUpcoming = liveUpcoming.filter((e) => e.status !== "cancelled" && e.status !== "ended");
  for (const e of activeUpcoming) {
    const startsMs = Date.parse(e.startsAt);
    if (!Number.isNaN(startsMs) && startsMs <= weekAheadMs) {
      eventMap.set(e.id, {
        id: e.id,
        title: e.title,
        host: e.society?.name ?? e.university,
        startsMs,
        whenLabel: e.startsLabel,
        href: `/events/${e.id}`,
      });
    }
  }
  const events = [...eventMap.values()]
    .sort((a, b) => a.startsMs - b.startsMs)
    .map(({ id, title, host, whenLabel, href }) => ({ id, title, host, whenLabel, href }));

  return {
    builtLabel: raw.built_at ? `Updated nightly · last built ${ageLabel(raw.built_at)} ago (events shown live)` : "Updated nightly (events shown live)",
    posts: cards.map((c) => ({ ...c, informative: informative.get(c.id) ?? 0 })),
    events,
    upcomingEventsCount: activeUpcoming.length,
    inductions: (raw.inductions ?? []).map((i) => ({ id: i.id, title: i.title, host: i.host, deadlineLabel: `closes ${dayLabel(i.deadline)}`, href: i.href })),
    ventures: raw.ventures ?? [],
  };
}

export function emptyLine(category: OpeningCategory, university: string): string {
  return CATEGORY_META[category].empty.replace("{uni}", university);
}
