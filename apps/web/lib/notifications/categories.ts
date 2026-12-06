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
