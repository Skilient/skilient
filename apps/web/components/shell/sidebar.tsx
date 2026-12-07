"use client";

import { SidebarSimple } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { SignOutButton } from "@/components/auth/sign-out-button";
import { useCurrentUser } from "@/components/providers/current-user-provider";
import { BadgePill } from "@/components/shell/badge-pill";
import { useNavBadges } from "@/components/shell/nav-badges";
import { toggleSidebarExpanded, useSidebarExpanded } from "@/components/shell/sidebar-state";
import { Avatar, Tooltip } from "@/components/ui";
import { cn } from "@/lib/cn";
import { activeLevel, ALL_NAV, currentPlace, isActive, levelGroups, type NavItem, type NavLevel } from "@/lib/nav";

/** Grouped rail sections (UX-088): Do, Proof, and People, using the shared nav config. */
const RAIL_GROUP_KEYS: { id: string; heading: string; keys: readonly string[] }[] = [
  { id: "rail-do", heading: "Do", keys: ["home", "openings", "ventures", "chat"] },
  { id: "rail-proof", heading: "Proof", keys: ["me", "swaps", "leaderboard"] },
  { id: "rail-people", heading: "People", keys: ["societies", "events", "explore", "friends", "notifications", "feedback"] },
];

const NAV_BY_KEY = new Map(ALL_NAV.map((item) => [item.key, item]));

export const RAIL_GROUPS: { id: string; heading: string; items: NavItem[] }[] = RAIL_GROUP_KEYS.map((g) => ({
  id: g.id,
  heading: g.heading,
  items: g.keys.map((k) => NAV_BY_KEY.get(k)).filter((item): item is NavItem => Boolean(item)),
}));

/** One place on the rail: raised at rest, pressed in when you are there, always carrying a visible label (UX-088). */
function RailLink({ item, pathname, expanded }: { item: NavItem; pathname: string; expanded: boolean }) {
  const badges = useNavBadges();
  const count = item.badge ? badges[item.badge] : 0;
  const active = isActive(item, pathname);
  const Icon = item.icon;
  const href =
    item.key === "feedback" && pathname && pathname !== "/feedback"
      ? (`/feedback?from=${encodeURIComponent(pathname)}` as Route)
      : (item.href as Route);
  const srSuffix = item.badge === "notifications" || item.badge === "chat" ? "unread" : "waiting";

  return (
    <li className="w-full">
      <Tooltip label={item.label} description={item.description} placement="right" className="block w-full">
        <Link
          href={href}
          aria-current={active ? "page" : undefined}
          data-tour={`nav-${item.key}`}
          data-testid={`nav-${item.key}`}
          className={cn(
            "relative flex w-full rounded-[14px] transition-shadow duration-[140ms] ease-out",
            expanded
              ? "min-h-10 items-center gap-2.5 px-3 py-1.5 text-left text-body-sm font-semibold"
              : "min-h-12 flex-col items-center justify-center gap-0.5 px-1 py-1.5 text-center text-[0.6875rem] leading-tight font-semibold",
            active ? "bg-bg-surface text-[var(--signal-ink)] shadow-[var(--pressed)]" : "text-text-secondary shadow-[var(--raised-s)] hover:text-text-primary",
          )}
        >
          <Icon aria-hidden weight={active ? "fill" : "bold"} className={cn("shrink-0", expanded ? "size-5" : "size-5")} />
          <span className={cn("min-w-0", expanded ? "flex-1 truncate" : "max-w-full truncate")}>{item.label}</span>
          <BadgePill
            count={count}
            srSuffix={srSuffix}
            className={expanded ? "shrink-0" : "absolute -top-1 -right-1"}
            testId={item.key === "notifications" ? "notification-count" : `${item.key}-badge`}
          />
        </Link>
      </Tooltip>
    </li>
  );
}

/** One group of levels under its heading (or a bare list when the place has no groups). */
function LevelGroup({ id, heading, levels, active }: { id: string; heading: string | null; levels: NavLevel[]; active: NavLevel | null }) {
  const badges = useNavBadges();
  return (
    <div className="flex flex-col gap-1">
      {heading ? (
        <p id={id} className="px-3 pt-1 text-label text-text-secondary uppercase">
          {heading}
        </p>
      ) : null}
      <ul aria-labelledby={heading ? id : undefined} className="flex flex-col gap-0.5">
        {levels.map((l) => {
          const on = l === active;
          const count = l.badge ? badges[l.badge] : 0;
          return (
            <li key={l.href + l.label}>
              <Link
                href={l.href as Route}
                aria-current={on ? "page" : undefined}
                className={cn(
                  // Short laptop screens get tighter rows, so Me's ten levels fit without scrolling the panel.
                  "flex min-h-10 items-center gap-2 rounded-[12px] px-3 py-1.5 text-body-sm font-semibold transition-shadow duration-[140ms] ease-out [@media(max-height:880px)]:min-h-8",
                  on ? "bg-bg-surface text-text-primary shadow-[var(--pressed-s)]" : "text-text-secondary hover:text-text-primary hover:shadow-[var(--raised-s)]",
                )}
              >
                {on ? <span aria-hidden className="h-4 w-1 shrink-0 rounded-full bg-primary" /> : null}
                <span className="min-w-0 flex-1 truncate">{l.label}</span>
                <BadgePill count={count} srSuffix={l.badge === "chat" ? "unread" : l.badge === "openings" ? "new" : "waiting"} />
              </Link>
            </li>
          );
        })}
      </ul>
    </div>
  );
}

/**
 * The two-tier sidebar (the brief §3 "Shell", phase 14, UX-088): a grouped, labeled rail of places
 * (Do / Proof / People, with a persisted Compact / Expanded toggle) plus, from 1024 px, the levels
 * inside the place you are in. Hidden on phones, which get the dock.
 */
export function Sidebar() {
  const user = useCurrentUser();
  const pathname = usePathname();
  const expanded = useSidebarExpanded();
  const place = currentPlace(pathname);
  const level = place ? activeLevel(place, pathname) : null;
  return (
    <aside className="fixed inset-y-0 left-0 z-30 hidden md:flex" aria-label="Sidebar">
      <div
        className={cn(
          "flex flex-col gap-3 bg-bg-surface py-3 shadow-[var(--raised-m)] transition-[width] duration-[140ms] ease-out",
          expanded ? "w-[176px] px-2.5" : "w-[88px] items-center px-1.5",
        )}
        data-expanded={expanded ? "true" : "false"}
      >
        <div className={cn("flex w-full items-center", expanded ? "justify-between px-1" : "flex-col gap-2")}>
          <Link href="/feed" aria-label="Skilient home" className="flex size-10 items-center justify-center rounded-full">
            <Image src="/brand/skilient-icon.svg" alt="" width={28} height={28} className="size-7 dark:hidden" />
            <Image src="/brand/skilient-icon-white.svg" alt="" width={28} height={28} className="hidden size-7 dark:block" />
          </Link>
          <button
            type="button"
            onClick={toggleSidebarExpanded}
            aria-pressed={expanded}
            aria-label={expanded ? "Use compact navigation labels" : "Expand navigation labels"}
            data-testid="sidebar-rail-toggle"
            className={cn(
              "inline-flex min-h-8 items-center justify-center gap-1 rounded-full px-2 py-1 text-[0.6875rem] font-semibold text-text-secondary shadow-[var(--raised-s)] hover:text-text-primary active:shadow-[var(--pressed-s)]",
              expanded && "px-2.5",
            )}
          >
            <SidebarSimple aria-hidden weight="bold" className="size-3.5 shrink-0" />
            <span>{expanded ? "Compact" : "Expand"}</span>
          </button>
        </div>

        <nav aria-label="Main" className="flex min-h-0 w-full flex-1 flex-col gap-3 overflow-y-auto px-0.5 pt-1 pb-2">
          {RAIL_GROUPS.map((group, idx) => (
            <div key={group.id} className="flex w-full flex-col gap-1.5">
              {idx > 0 ? <span aria-hidden className="neu-hole mx-auto h-0.5 w-8 shrink-0" /> : null}
              <p
                id={group.id}
                className={cn(
                  "text-[0.6875rem] font-semibold tracking-wider text-text-secondary uppercase",
                  expanded ? "px-2.5 text-left" : "text-center",
                )}
              >
                {group.heading}
              </p>
              <ul aria-labelledby={group.id} className="flex w-full flex-col gap-1.5">
                {group.items.map((item) => (
                  <RailLink key={item.key} item={item} pathname={pathname} expanded={expanded} />
                ))}
              </ul>
            </div>
          ))}
        </nav>
      </div>
      <div className="hidden w-[200px] flex-col gap-4 px-3 py-4 lg:flex" data-testid="sidebar-levels">
        {place ? (
          // One panel for the place you are in: its name, what it is for, then its levels under
          // headings (2026-11-15: a bare list beside the rail read as stranded).
          <div className="neu-flat flex min-h-0 flex-col gap-3 overflow-y-auto p-3" data-tour="sidebar-levels">
            <div className="flex flex-col gap-1 px-2 pt-1">
              <p className="text-h4 text-text-primary">{place.label}</p>
              <p className="text-caption text-text-secondary">{place.description}</p>
            </div>
            {place.levels?.length ? (
              <nav aria-label={`${place.label} sections`} className="flex flex-col gap-3 [@media(max-height:880px)]:gap-1.5">
                {levelGroups(place).map((group, i) => (
                  <LevelGroup key={group.heading ?? i} id={`levels-${place.key}-${i}`} heading={group.heading} levels={group.levels} active={level} />
                ))}
              </nav>
            ) : null}
          </div>
        ) : null}
        {user ? (
          <div className="mt-auto flex flex-col gap-1">
            <Link
              href={(user.username ? `/profile/${user.username}` : "/me") as Route}
              className="flex min-w-0 flex-1 items-center gap-2 rounded-[14px] p-2 hover:shadow-[var(--raised-s)]"
              aria-label={`${user.fullName}, your profile`}
            >
              <Avatar name={user.fullName} src={user.avatarUrl} size="sm" decorative />
              <span className="truncate text-body-sm font-semibold" data-testid="current-user-name">
                {user.fullName}
              </span>
            </Link>
            <SignOutButton variant="ghost" size="sm" icon className="justify-start" />
          </div>
        ) : null}
      </div>
    </aside>
  );
}
