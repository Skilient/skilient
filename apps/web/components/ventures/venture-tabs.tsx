"use client";

import { CaretDown } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { cn } from "@/lib/cn";

/**
 * Venture page tabs (PRD 5.28): About, Team, Contributions, Updates, Deliverables, and Chat
 * for members, and Reviews (faculty supervision and reviews, phase 7). Manage is the owner's.
 * On narrow screens (UX-098), primary tabs stay inline while secondary tabs collapse into a
 * compact "More" menu so tabs never overflow off-screen at 320px/390px.
 */
export function VentureTabs({ id, isOwner, isMember = false }: { id: string; isOwner: boolean; isMember?: boolean }) {
  const pathname = usePathname();
  const [moreOpen, setMoreOpen] = useState(false);
  const moreRef = useRef<HTMLLIElement>(null);
  const base = `/ventures/${id}`;
  const primaryTabs = [
    { href: base, label: "About" },
    { href: `${base}/team`, label: "Team" },
    { href: `${base}/contributions`, label: "Contributions" },
  ];
  const secondaryTabs = [
    { href: `${base}/updates`, label: "Updates" },
    { href: `${base}/deliverables`, label: "Deliverables" },
    { href: `${base}/reviews`, label: "Reviews" },
    ...(isMember ? [{ href: `${base}/chat`, label: "Chat" }] : []),
    ...(isOwner ? [{ href: `${base}/manage`, label: "Manage" }] : []),
  ];
  const activeSecondary = secondaryTabs.find((t) => pathname === t.href) ?? null;

  useEffect(() => {
    if (!moreOpen) return;
    const onPointerDown = (event: MouseEvent) => {
      if (moreRef.current && !moreRef.current.contains(event.target as Node)) setMoreOpen(false);
    };
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") setMoreOpen(false);
    };
    document.addEventListener("mousedown", onPointerDown);
    document.addEventListener("keydown", onKeyDown);
    return () => {
      document.removeEventListener("mousedown", onPointerDown);
      document.removeEventListener("keydown", onKeyDown);
    };
  }, [moreOpen]);

  return (
    <nav aria-label="Venture sections" className="border-b border-border-default">
      <ul className="-mb-px flex flex-wrap gap-x-1 gap-y-0">
        {primaryTabs.map((t) => {
          const active = pathname === t.href;
          return (
            <li key={t.href}>
              <Link
                href={t.href as Route}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-11 items-center border-b-2 px-2.5 py-2 text-body font-semibold whitespace-nowrap transition-colors duration-[120ms] sm:px-3",
                  active ? "border-primary text-text-primary" : "border-transparent text-text-secondary hover:text-text-primary",
                )}
              >
                {t.label}
              </Link>
            </li>
          );
        })}
        {secondaryTabs.map((t) => {
          const active = pathname === t.href;
          return (
            <li key={t.href} className="hidden sm:block">
              <Link
                href={t.href as Route}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-11 items-center border-b-2 px-3 py-2 text-body font-semibold whitespace-nowrap transition-colors duration-[120ms]",
                  active ? "border-primary text-text-primary" : "border-transparent text-text-secondary hover:text-text-primary",
                )}
              >
                {t.label}
              </Link>
            </li>
          );
        })}
        <li ref={moreRef} className="relative sm:hidden">
          <button
            type="button"
            aria-expanded={moreOpen}
            aria-haspopup="menu"
            aria-label={activeSecondary ? `More sections (${activeSecondary.label} selected)` : "More sections"}
            onClick={() => setMoreOpen((v) => !v)}
            className={cn(
              "inline-flex min-h-11 items-center gap-1 border-b-2 px-2.5 py-2 text-body font-semibold whitespace-nowrap transition-colors duration-[120ms] focus-visible:outline-2 focus-visible:outline-focus-ring",
              activeSecondary ? "border-primary text-text-primary" : "border-transparent text-text-secondary hover:text-text-primary",
            )}
          >
            <span>{activeSecondary ? activeSecondary.label : "More"}</span>
            <CaretDown aria-hidden weight="bold" className={cn("size-3.5 transition-transform duration-[120ms]", moreOpen && "rotate-180")} />
          </button>
          {moreOpen ? (
            <ul
              role="menu"
              aria-label="More venture sections"
              className="absolute right-0 z-30 mt-1 flex min-w-44 flex-col rounded-lg border border-border-default bg-bg-elevated p-1.5 shadow-3"
            >
              {secondaryTabs.map((t) => {
                const active = pathname === t.href;
                return (
                  <li key={t.href} role="none">
                    <Link
                      href={t.href as Route}
                      role="menuitem"
                      aria-current={active ? "page" : undefined}
                      onClick={() => setMoreOpen(false)}
                      className={cn(
                        "flex min-h-11 items-center rounded-md px-3 text-body-sm font-semibold transition-colors duration-[120ms]",
                        active ? "bg-primary-subtle text-text-primary" : "text-text-secondary hover:bg-bg-subtle hover:text-text-primary",
                      )}
                    >
                      {t.label}
                    </Link>
                  </li>
                );
              })}
            </ul>
          ) : null}
        </li>
      </ul>
    </nav>
  );
}
