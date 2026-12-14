"use client";

import { CaretRight, SidebarSimple } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, useState, type FocusEvent, type PointerEvent } from "react";
import { SignOutButton } from "@/components/auth/sign-out-button";
import { useCurrentUser } from "@/components/providers/current-user-provider";
import { BadgePill } from "@/components/shell/badge-pill";
import { useNavBadges } from "@/components/shell/nav-badges";
import {
  SIDEBAR_HOVER_ENTER_MS,
  SIDEBAR_HOVER_LEAVE_MS,
  toggleSidebarExpanded,
  useSidebarExpanded,
} from "@/components/shell/sidebar-state";
import { Avatar, Tooltip } from "@/components/ui";
import { cn } from "@/lib/cn";
import { activeLevel, ALL_NAV, currentPlace, isActive, levelGroups, type NavItem, type NavLevel } from "@/lib/nav";

/** Grouped rail sections (UX-088): Do, Proof, and People, using the shared nav config. */
const RAIL_GROUP_KEYS: { id: string; heading: string; keys: readonly string[] }[] = [
  { id: "rail-do", heading: "Do", keys: ["home", "openings", "ventures", "chat"] },
  { id: "rail-proof", heading: "Proof", keys: ["me", "leaderboard"] },
  { id: "rail-people", heading: "People", keys: ["societies", "events", "explore", "friends", "notifications", "feedback"] },
];

const NAV_BY_KEY = new Map(ALL_NAV.map((item) => [item.key, item]));

export const RAIL_GROUPS: { id: string; heading: string; items: NavItem[] }[] = RAIL_GROUP_KEYS.map((g) => ({
  id: g.id,
  heading: g.heading,
  items: g.keys.map((k) => NAV_BY_KEY.get(k)).filter((item): item is NavItem => Boolean(item)),
}));

/** One place on the rail: unmistakable vibrant active state vs calm muted glass when unselected (UX-088). */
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
            "relative flex w-full rounded-[14px] transition-[background-color,border-color,color,box-shadow] duration-[140ms] ease-out",
            expanded
              ? "min-h-10 items-center gap-2.5 px-3 py-1.5 text-left text-body-sm font-semibold"
              : "min-h-12 flex-col items-center justify-center gap-0.5 px-1 py-1.5 text-center text-[0.6875rem] leading-tight font-semibold",
            active
              ? "border border-[var(--selected-border)] bg-[image:var(--selected-bg)] text-text-primary shadow-[var(--accent-glow)]"
              : "border border-transparent text-text-secondary hover:border-[var(--glass-border)] hover:bg-[var(--unselected-bg)] hover:text-text-primary",
          )}
        >
          {active ? (
            <span
              aria-hidden
              className={cn(
                "shrink-0 rounded-full bg-[image:var(--accent-gradient)]",
                expanded ? "h-4 w-1" : "absolute top-1/2 left-0.5 h-5 w-1 -translate-y-1/2",
              )}
            />
          ) : null}
          <Icon aria-hidden weight={active ? "fill" : "bold"} className={cn("size-5 shrink-0", active && "text-[var(--signal-ink)]")} />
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

/** One group of levels wrapped in an evenly spaced subtle glass sub-container. */
function LevelGroup({ id, heading, levels, active }: { id: string; heading: string | null; levels: NavLevel[]; active: NavLevel | null }) {
  const badges = useNavBadges();
  return (
    <div className="flex flex-col gap-1.5 rounded-[14px] border border-[var(--unselected-border)] bg-[var(--unselected-bg)] p-2">
      {heading ? (
        <p id={id} className="px-2 pt-0.5 text-[0.6875rem] font-semibold tracking-wider text-text-secondary uppercase">
          {heading}
        </p>
      ) : null}
      <ul aria-labelledby={heading ? id : undefined} className="flex flex-col gap-0.5">
        {levels.map((l) => {
          const on = l === active;
          const count = l.badge ? badges[l.badge] : 0;
          const LevelIcon = l.icon;
          return (
            <li key={l.href + l.label}>
              <Link
                href={l.href as Route}
                aria-current={on ? "page" : undefined}
                className={cn(
                  // Short laptop screens get tighter rows, so Me's levels fit without scrolling the panel.
                  "flex min-h-10 items-center gap-2 rounded-[12px] px-2.5 py-1.5 text-body-sm font-semibold transition-[background-color,border-color,color,box-shadow] duration-[140ms] ease-out [@media(max-height:880px)]:min-h-8",
                  on
                    ? "border border-[var(--selected-border)] bg-[image:var(--selected-bg)] text-text-primary shadow-[var(--accent-glow)]"
                    : "border border-transparent text-text-secondary hover:border-[var(--glass-border)] hover:bg-[var(--unselected-bg)] hover:text-text-primary",
                )}
              >
                {on ? <span aria-hidden className="h-4 w-1 shrink-0 rounded-full bg-[image:var(--accent-gradient)]" /> : null}
                {LevelIcon ? <LevelIcon aria-hidden weight={on ? "fill" : "bold"} className={cn("size-4 shrink-0", on && "text-[var(--signal-ink)]")} /> : null}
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
 * (Do / Proof / People, with hover-to-expand overlay and persisted pin toggle) plus, from 1024 px,
 * the levels inside the place you are in and the bottom-corner profile card. Hidden on phones.
 */
export function Sidebar() {
  const user = useCurrentUser();
  const pathname = usePathname();
  const pinned = useSidebarExpanded();
  const [hoverExpanded, setHoverExpanded] = useState(false);
  const enterTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const leaveTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  const clearEnterTimer = () => {
    if (enterTimerRef.current !== null) {
      clearTimeout(enterTimerRef.current);
      enterTimerRef.current = null;
    }
  };

  const clearLeaveTimer = () => {
    if (leaveTimerRef.current !== null) {
      clearTimeout(leaveTimerRef.current);
      leaveTimerRef.current = null;
    }
  };

  useEffect(() => {
    return () => {
      clearEnterTimer();
      clearLeaveTimer();
    };
  }, []);

  const isExpanded = pinned || hoverExpanded;
  const isFloating = hoverExpanded && !pinned;

  const handlePointerEnter = (e: PointerEvent<HTMLDivElement>) => {
    if (e.pointerType && e.pointerType !== "mouse") return;
    clearLeaveTimer();
    if (pinned) return;
    if (!e.pointerType) {
      clearEnterTimer();
      setHoverExpanded(true);
      return;
    }
    clearEnterTimer();
    enterTimerRef.current = setTimeout(() => {
      enterTimerRef.current = null;
      setHoverExpanded(true);
    }, SIDEBAR_HOVER_ENTER_MS);
  };

  const handlePointerLeave = (e: PointerEvent<HTMLDivElement>) => {
    if (e.pointerType && e.pointerType !== "mouse") return;
    clearEnterTimer();
    if (!e.pointerType) {
      clearLeaveTimer();
      setHoverExpanded(false);
      return;
    }
    clearLeaveTimer();
    leaveTimerRef.current = setTimeout(() => {
      leaveTimerRef.current = null;
      setHoverExpanded(false);
    }, SIDEBAR_HOVER_LEAVE_MS);
  };

  const handleFocus = () => {
    clearLeaveTimer();
    if (!pinned) setHoverExpanded(true);
  };

  const handleBlur = (e: FocusEvent<HTMLDivElement>) => {
    if (!e.currentTarget.contains(e.relatedTarget as Node | null)) {
      clearEnterTimer();
      clearLeaveTimer();
      setHoverExpanded(false);
    }
  };

  const handleTogglePin = () => {
    clearEnterTimer();
    clearLeaveTimer();
    if (pinned) setHoverExpanded(false);
    toggleSidebarExpanded();
  };

  const place = currentPlace(pathname);
  const level = place ? activeLevel(place, pathname) : null;
  const profileHref = (user?.username ? `/profile/${user.username}` : "/me") as Route;

  return (
    <aside className="fixed inset-y-0 left-0 z-30 hidden md:flex" aria-label="Sidebar">
      {/* Slot width tracks only `pinned` so hover-expansion floats over adjacent columns without layout shift. */}
      <div className={cn("relative shrink-0 transition-[width] duration-[160ms] ease-out", pinned ? "w-[176px]" : "w-[88px]")}>
        <div
          data-testid="sidebar-rail"
          data-expanded={isExpanded ? "true" : "false"}
          data-floating={isFloating ? "true" : "false"}
          onPointerEnter={handlePointerEnter}
          onPointerLeave={handlePointerLeave}
          onFocus={handleFocus}
          onBlur={handleBlur}
          className={cn(
            "group/rail flex h-full flex-col gap-3 border-r border-[var(--glass-border)] py-3 transition-[width,background-color,box-shadow,border-color] duration-[180ms] ease-out",
            isFloating
              ? "absolute inset-y-0 left-0 z-40 w-[216px] bg-[image:var(--glass-bg-elevated)] px-2.5 shadow-[var(--glass-shadow),var(--glass-specular)] backdrop-blur-2xl"
              : pinned
                ? "w-[176px] bg-[image:var(--glass-bg)] px-2.5 shadow-[var(--glass-shadow)] backdrop-blur-xl"
                : "w-[88px] items-center bg-[image:var(--glass-bg)] px-1.5 shadow-[var(--glass-shadow)] backdrop-blur-xl",
          )}
        >
          {!isExpanded ? (
            <span
              aria-hidden
              className="pointer-events-none absolute top-1/2 -right-2.5 z-10 flex size-5 -translate-y-1/2 items-center justify-center rounded-full border border-[var(--glass-border)] bg-[image:var(--glass-bg-elevated)] text-text-secondary shadow-[var(--glass-shadow)] backdrop-blur-md transition-transform duration-[160ms] ease-out group-hover/rail:translate-x-0.5 group-hover/rail:text-[var(--signal-ink)]"
            >
              <CaretRight weight="bold" className="size-3" />
            </span>
          ) : null}

          <div className={cn("flex w-full items-center", isExpanded ? "justify-between px-1" : "flex-col gap-2")}>
            <Link href="/feed" aria-label="Skilient home" className="flex size-10 items-center justify-center rounded-full">
              <Image src="/brand/skilient-icon.svg" alt="" width={28} height={28} className="size-7 dark:hidden" />
              <Image src="/brand/skilient-icon-white.svg" alt="" width={28} height={28} className="hidden size-7 dark:block" />
            </Link>
            <button
              type="button"
              onClick={handleTogglePin}
              aria-pressed={pinned}
              aria-label={pinned ? "Use compact navigation labels" : "Expand navigation labels"}
              data-testid="sidebar-rail-toggle"
              className={cn(
                "inline-flex min-h-8 items-center justify-center gap-1 rounded-full border border-[var(--glass-border)] bg-[var(--unselected-bg)] px-2 py-1 text-[0.6875rem] font-semibold text-text-secondary transition-[border-color,color,background-color,box-shadow] duration-[140ms] hover:border-[var(--glass-border-hover)] hover:text-text-primary",
                pinned && "border-[var(--selected-border)] bg-[image:var(--selected-bg)] px-2.5 text-text-primary shadow-[var(--accent-glow)]",
                !pinned && isExpanded && "px-2.5",
              )}
            >
              <SidebarSimple aria-hidden weight={pinned ? "fill" : "bold"} className={cn("size-3.5 shrink-0", pinned && "text-[var(--signal-ink)]")} />
              <span>{pinned ? "Compact" : isFloating ? "Pin" : "Expand"}</span>
              {!isExpanded ? <CaretRight aria-hidden weight="bold" className="size-2.5 shrink-0 opacity-75" /> : null}
            </button>
          </div>

          <nav aria-label="Main" className="flex min-h-0 w-full flex-1 flex-col gap-3 overflow-y-auto px-0.5 pt-1 pb-2">
            {RAIL_GROUPS.map((group, idx) => (
              <div key={group.id} className="flex w-full flex-col gap-1.5">
                {idx > 0 ? <span aria-hidden className="mx-auto h-px w-8 shrink-0 bg-[var(--glass-border)]" /> : null}
                <p
                  id={group.id}
                  className={cn(
                    "text-[0.6875rem] font-semibold tracking-wider text-text-secondary uppercase",
                    isExpanded ? "px-2.5 text-left" : "text-center",
                  )}
                >
                  {group.heading}
                </p>
                <ul aria-labelledby={group.id} className="flex w-full flex-col gap-1.5">
                  {group.items.map((item) => (
                    <RailLink key={item.key} item={item} pathname={pathname} expanded={isExpanded} />
                  ))}
                </ul>
              </div>
            ))}
          </nav>

          {user ? (
            <div className={cn("mt-auto w-full border-t border-[var(--glass-border)] pt-2.5 lg:hidden", !isExpanded && "flex justify-center")}>
              <Link
                href={profileHref}
                // Collapsed, only the avatar shows; expanded, the visible name and handle name the link (WCAG 2.5.3).
                aria-label={isExpanded ? undefined : `${user.fullName}, your profile`}
                className={cn(
                  "group flex items-center rounded-[14px] border border-[var(--glass-border)] bg-[var(--unselected-bg)] transition-[border-color,background-color] duration-[140ms] hover:border-[var(--glass-border-hover)]",
                  isExpanded ? "w-full gap-2.5 p-2" : "size-[44px] justify-center p-1",
                )}
              >
                <Avatar name={user.fullName} src={user.avatarUrl} size="sm" decorative />
                {isExpanded ? (
                  <>
                    <div className="min-w-0 flex-1">
                      <span className="block truncate text-body-sm font-semibold text-text-primary">{user.fullName}</span>
                      <span className="block truncate text-caption text-text-secondary">
                        {user.username ? `@${user.username}` : "View profile"}
                      </span>
                    </div>
                    <span className="sr-only">, your profile</span>
                    <CaretRight
                      aria-hidden
                      weight="bold"
                      className="size-4 shrink-0 text-text-secondary transition-transform duration-[160ms] ease-out group-hover:translate-x-0.5 group-hover:text-[var(--signal-ink)]"
                    />
                  </>
                ) : null}
              </Link>
            </div>
          ) : null}
        </div>
      </div>

      <div className="hidden w-[200px] flex-col gap-4 px-3 py-4 lg:flex" data-testid="sidebar-levels">
        {place ? (
          // One Liquid Glass panel for the place you are in: its name, purpose, and evenly grouped level containers.
          <div className="glass-panel flex min-h-0 flex-col gap-3 overflow-y-auto p-3" data-tour="sidebar-levels">
            <div className="flex flex-col gap-1 px-2 pt-1">
              <p className="text-h4 text-text-primary">{place.label}</p>
              <p className="text-caption text-text-secondary">{place.description}</p>
            </div>
            {place.levels?.length ? (
              <nav aria-label={`${place.label} sections`} className="flex flex-col gap-2.5 [@media(max-height:880px)]:gap-1.5">
                {levelGroups(place).map((group, i) => (
                  <LevelGroup key={group.heading ?? i} id={`levels-${place.key}-${i}`} heading={group.heading} levels={group.levels} active={level} />
                ))}
              </nav>
            ) : null}
          </div>
        ) : null}
        {user ? (
          <div className="glass-panel mt-auto flex flex-col gap-2.5 p-3" data-testid="sidebar-profile-card">
            <Link
              href={profileHref}
              className="group flex min-w-0 items-center gap-2.5 rounded-[12px] p-1.5 transition-colors duration-[140ms] hover:bg-[var(--unselected-bg)]"
            >
              <Avatar name={user.fullName} src={user.avatarUrl} size="sm" decorative />
              <div className="min-w-0 flex-1">
                <span className="block truncate text-body-sm font-semibold text-text-primary" data-testid="current-user-name">
                  {user.fullName}
                </span>
                <span className="block truncate text-caption text-text-secondary">
                  {user.username ? `@${user.username}` : "View profile"}
                </span>
              </div>
              <span className="sr-only">, your profile</span>
              <CaretRight
                aria-hidden
                weight="bold"
                className="size-4 shrink-0 text-text-secondary transition-transform duration-[160ms] ease-out group-hover:translate-x-0.5 group-hover:text-[var(--signal-ink)]"
              />
            </Link>
            <div className="border-t border-[var(--glass-border)] pt-2">
              <SignOutButton variant="ghost" size="sm" icon className="w-full justify-start rounded-[10px]" />
            </div>
          </div>
        ) : null}
      </div>
    </aside>
  );
}
