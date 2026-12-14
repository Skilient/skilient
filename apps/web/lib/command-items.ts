import { ALL_NAV } from "@/lib/nav";
import type { CommandItem } from "@/components/ui/command-menu";

const EXTRA_PAGES: CommandItem[] = [
  {
    key: "settings-profile",
    label: "Edit profile",
    description: "Name, photo, bio, department and profile visibility",
    href: "/settings/profile",
    group: "Settings",
    keywords: ["profile", "avatar", "bio", "username", "department", "batch"],
  },
  {
    key: "settings-privacy",
    label: "Privacy centre",
    description: "Profile visibility, CV links, leaderboards and blocked people",
    href: "/settings/privacy",
    group: "Settings",
    keywords: ["privacy", "blocked", "leaderboard", "opt out", "visibility", "share links"],
  },
  {
    key: "settings-github",
    label: "GitHub settings",
    description: "Connect GitHub, choose repositories, resync or disconnect",
    href: "/settings/github",
    group: "Settings",
    keywords: ["github", "repositories", "repos", "sync", "commits"],
  },
  {
    key: "settings-notifications",
    label: "Notification settings",
    description: "Email digest, instant alerts and push preferences",
    href: "/settings/notifications",
    group: "Settings",
    keywords: ["notifications", "email", "push", "alerts", "digest"],
  },
  {
    key: "settings-security",
    label: "Security",
    description: "Two-factor authentication, password and recent sign-ins",
    href: "/settings/security",
    group: "Settings",
    keywords: ["security", "2fa", "two factor", "password", "devices", "sessions", "mfa"],
  },
  {
    key: "settings-billing",
    label: "Billing",
    description: "Student Pro, free trial, payments and receipts",
    href: "/settings/billing",
    group: "Settings",
    keywords: ["billing", "pro", "student pro", "subscription", "plan", "payments"],
  },
  {
    key: "settings-delete-account",
    label: "Delete account",
    description: "Permanently delete your account after a 14-day cooling-off",
    href: "/settings/account/delete",
    group: "Settings",
    keywords: ["delete account", "close account", "remove account", "leave"],
  },
  {
    key: "appeals",
    label: "Appeals",
    description: "Check restriction status or appeal a moderation decision",
    href: "/appeals",
    group: "Settings",
    keywords: ["appeals", "restriction", "moderation", "ban", "dispute"],
  },
  {
    key: "societies-new",
    label: "Start a society",
    description: "Request verification for a campus club or society",
    href: "/societies/new",
    group: "Societies",
    keywords: ["society", "club", "register society", "new society"],
  },
  {
    key: "verify",
    label: "Verify a CV or Record",
    description: "Check a signed Skilient CV or Record verification code",
    href: "/verify",
    group: "Proof",
    keywords: ["verify", "verification", "code", "qr", "signed"],
  },
  {
    key: "terms",
    label: "User agreement",
    description: "The terms you accepted when you signed up",
    href: "/terms",
    group: "Settings",
    keywords: ["terms", "agreement", "legal"],
  },
  {
    key: "privacy-notice",
    label: "Privacy notice",
    description: "What Skilient collects, uses and how to delete your data",
    href: "/privacy",
    group: "Settings",
    keywords: ["privacy policy", "data", "gdpr", "legal"],
  },
];

const PLACE_KEYWORDS: Record<string, string[]> = {
  home: ["feed", "posts", "home"],
  openings: ["opportunities", "openings", "campus pulse"],
  ventures: ["projects", "startups", "teams", "ventures"],
  chat: ["messages", "dm", "direct messages", "inbox"],
  me: ["profile", "account", "my page"],
  societies: ["clubs", "societies", "organizations"],
  events: ["workshops", "talks", "hackathons", "events"],
  swaps: ["skill swap", "skill swaps", "swap", "teach", "learn", "mentoring"],
  explore: ["search", "find people", "discover", "explore"],
  leaderboard: ["rank", "ranking", "leaderboard", "tier"],
  friends: ["classmates", "connections", "friends", "requests"],
  notifications: ["bell", "alerts", "notifications", "unread"],
  feedback: ["bug", "help", "support", "feedback", "report issue"],
};

/**
 * Every student place, sub-level and Settings/account page indexed for Ctrl+K / ⌘K (UX-011).
 * Top-level places come before Openings category shortcuts so direct pages rank first on ties.
 */
export const STUDENT_COMMANDS: CommandItem[] = (() => {
  const seen = new Set<string>();
  const out: CommandItem[] = [];
  const push = (item: CommandItem) => {
    if (seen.has(item.href)) return;
    seen.add(item.href);
    out.push(item);
  };

  for (const item of ALL_NAV) {
    push({
      key: item.key,
      label: item.label,
      description: item.description,
      href: item.href,
      group: "Places",
      keywords: PLACE_KEYWORDS[item.key],
    });
  }
  for (const item of EXTRA_PAGES) push(item);
  for (const item of ALL_NAV) {
    for (const l of item.levels ?? []) {
      if (l.href === item.href) continue;
      push({
        key: `${item.key}-${l.href}`,
        label: l.label,
        description: `${item.label}${l.group ? ` · ${l.group}` : ""}`,
        href: l.href,
        group: item.label,
        keywords: l.group ? [...(l.keywords ?? []), l.group.toLowerCase()] : l.keywords,
      });
    }
  }
  return out;
})();

function wordStarts(text: string, q: string): boolean {
  return text.split(/[^a-z0-9]+/).some((w) => w.startsWith(q));
}

function itemMatches(item: CommandItem, words: string[]): boolean {
  if (!words.length) return true;
  const haystack = [item.label, item.description ?? "", item.group, ...(item.keywords ?? [])].join(" ").toLowerCase();
  return words.every((w) => haystack.includes(w));
}

/**
 * Ranks command-menu items for a query so exact page titles and primary places always beat
 * Openings category shortcuts and description-only hits (UX-011).
 */
export function rankCommandItems(items: CommandItem[], query: string): CommandItem[] {
  const q = query.trim().toLowerCase();
  if (!q) return items;
  const words = q.split(/\s+/).filter(Boolean);

  const score = (item: CommandItem): number => {
    const label = item.label.toLowerCase();
    const keywords = (item.keywords ?? []).map((k) => k.toLowerCase());
    const shortcutPenalty = item.href.startsWith("/openings/") ? 0.5 : 0;
    if (label === q) return 0 + shortcutPenalty;
    if (label.startsWith(q)) return 1 + shortcutPenalty;
    if (wordStarts(label, q)) return 2 + shortcutPenalty;
    if (label.includes(q)) return 3 + shortcutPenalty;
    if (keywords.some((k) => k === q)) return 4 + shortcutPenalty;
    if (keywords.some((k) => k.startsWith(q) || wordStarts(k, q))) return 5 + shortcutPenalty;
    if (keywords.some((k) => k.includes(q))) return 6 + shortcutPenalty;
    return 7 + shortcutPenalty;
  };

  return items
    .filter((item) => itemMatches(item, words))
    .map((item, index) => ({ item, index, r: score(item) }))
    .sort((a, b) => a.r - b.r || a.index - b.index)
    .map((x) => x.item);
}
