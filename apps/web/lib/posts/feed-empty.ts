import type { Route } from "next";
import type { FeedFilter, FeedScope } from "@/lib/data/posts";

export interface FeedEmptyCopy {
  title: string;
  description: string;
  ctaLabel: string;
  ctaHref: Route;
}

/**
 * Tailored empty-state copy & CTA per feed filter (UX-110).
 */
export function feedEmptyState(tab: FeedScope, filter: FeedFilter): FeedEmptyCopy {
  const allHref = (tab === "global" ? "/feed?tab=global" : "/feed") as Route;
  switch (filter) {
    case "ventures":
      return {
        title: "No venture posts yet",
        description: "Start a team project or browse active ventures looking for teammates.",
        ctaLabel: "Browse ventures",
        ctaHref: "/ventures" as Route,
      };
    case "events":
      return {
        title: "No events posted yet",
        description: "Upcoming society workshops, talks and campus events will appear here.",
        ctaLabel: "Browse events",
        ctaHref: "/events" as Route,
      };
    case "societies":
      return {
        title: "No society posts yet",
        description: "Follow campus societies to see their updates and induction rounds.",
        ctaLabel: "Browse societies",
        ctaHref: "/societies" as Route,
      };
    case "announcements":
      return {
        title: "No announcements yet",
        description: "Official updates from your university and Skilient will show up here.",
        ctaLabel: "Back to all posts",
        ctaHref: allHref,
      };
    case "shipped":
      return {
        title: "No shipped projects yet",
        description: "When students complete a venture and ship work, it shows up here.",
        ctaLabel: "Explore ventures",
        ctaHref: "/ventures" as Route,
      };
    case "all":
    default:
      return {
        title: tab === "university" ? "Your university feed is quiet" : "Nothing in the Global Feed yet",
        description: "Be the first to post, or find a venture to join and classmates to follow.",
        ctaLabel: "Browse ventures",
        ctaHref: "/ventures" as Route,
      };
  }
}

export function feedAudienceNote(tab: FeedScope): string {
  return tab === "university"
    ? "Posts from students, ventures and societies at your university."
    : "Public posts from students across every university on Skilient.";
}
