import type { Portals } from "@/lib/auth/gate";

/**
 * Notification categories that belong to an optional portal (UX-048).
 * Hidden from `/settings/notifications` while that portal is off.
 */
const CATEGORY_PORTAL: Readonly<Record<string, keyof Portals>> = {
  contact_requests: "recruiter",
  job_updates: "recruiter",
  recruiting: "recruiter",
  university: "university",
  faculty: "faculty",
};

export function isNotificationCategoryVisible(category: string, portals: Portals): boolean {
  const portal = CATEGORY_PORTAL[category];
  return portal ? portals[portal] : true;
}

export function filterNotificationCategories<T extends { category: string }>(
  items: readonly T[],
  portals: Portals,
): T[] {
  return items.filter((item) => isNotificationCategoryVisible(item.category, portals));
}

export type NotificationGroup = "all" | "social" | "posts" | "societies" | "ventures" | "record" | "account";

export interface NotificationGroupTab {
  key: NotificationGroup;
  label: string;
}

/** High-level filter tabs on /notifications, derived from notify.categories (UX-081). */
export const NOTIFICATION_GROUPS: readonly NotificationGroupTab[] = [
  { key: "all", label: "All" },
  { key: "social", label: "Social" },
  { key: "posts", label: "Posts" },
  { key: "societies", label: "Societies & events" },
  { key: "ventures", label: "Ventures & skills" },
  { key: "record", label: "Record" },
  { key: "account", label: "Account" },
] as const;

const CATEGORY_GROUP: Readonly<Record<string, Exclude<NotificationGroup, "all">>> = {
  friend_requests: "social",
  messages: "social",
  comments: "posts",
  mentions: "posts",
  societies: "societies",
  university: "societies",
  applications: "ventures",
  invites: "ventures",
  ownership: "ventures",
  team: "ventures",
  growth: "ventures",
  faculty: "ventures",
  record: "record",
  trust: "record",
  account: "account",
  feedback: "account",
  billing: "account",
  contact_requests: "account",
  job_updates: "account",
  recruiting: "account",
};

export function groupForNotificationCategory(category: string): Exclude<NotificationGroup, "all"> {
  return CATEGORY_GROUP[category] ?? "account";
}

export function isNotificationGroup(value: unknown): value is NotificationGroup {
  return typeof value === "string" && NOTIFICATION_GROUPS.some((g) => g.key === value);
}

export function filterNotificationsByGroup<T extends { category: string }>(
  items: readonly T[],
  group: NotificationGroup,
): T[] {
  if (group === "all") return [...items];
  return items.filter((item) => groupForNotificationCategory(item.category) === group);
}

export function countNotificationsByGroup<T extends { category: string }>(items: readonly T[]): Record<NotificationGroup, number> {
  const counts: Record<NotificationGroup, number> = {
    all: items.length,
    social: 0,
    posts: 0,
    societies: 0,
    ventures: 0,
    record: 0,
    account: 0,
  };
  for (const item of items) {
    counts[groupForNotificationCategory(item.category)] += 1;
  }
  return counts;
}
