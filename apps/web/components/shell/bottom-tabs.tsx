"use client";

import type { Route } from "next";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { BadgePill } from "@/components/shell/badge-pill";
import { useNavBadges } from "@/components/shell/nav-badges";
import { Tooltip } from "@/components/ui";
import { cn } from "@/lib/cn";
import { isActive, PRIMARY_NAV } from "@/lib/nav";

/**
 * The phone dock (phase 14): Home · Openings · Ventures · Chat · Me on one elevated Liquid Glass
 * tray. The active place gets a distinct selected surface and filled accent icon. Long-press shows
 * the same tooltip as hover.
 */
export function BottomTabs() {
  const pathname = usePathname();
  const badges = useNavBadges();
  return (
    <nav aria-label="Main" className="fixed inset-x-2 bottom-[max(0.75rem,env(safe-area-inset-bottom))] z-30 sm:inset-x-3 md:hidden">
      <ul className="grid grid-cols-5 gap-0.5 rounded-[22px] border border-[var(--glass-border)] bg-[image:var(--glass-bg-elevated)] p-1.5 shadow-[var(--glass-shadow),var(--glass-specular)] backdrop-blur-2xl sm:gap-1">
        {PRIMARY_NAV.map((item) => {
          const active = isActive(item, pathname);
          const count = item.badge ? badges[item.badge] : 0;
          const Icon = item.icon;
          return (
            <li key={item.key} className="min-w-0">
              <Tooltip label={item.label} description={item.description} placement="top" longPress className="block min-w-0">
                <Link
                  href={item.href as Route}
                  aria-current={active ? "page" : undefined}
                  data-tour={`nav-${item.key}`}
                  data-testid={`tab-${item.key}`}
                  className={cn(
                    "relative flex min-h-14 min-w-0 flex-col items-center justify-center gap-0.5 rounded-[16px] px-1 py-1 text-[0.6875rem] leading-tight font-semibold transition-[background-color,border-color,color,box-shadow] duration-[140ms] ease-out",
                    active
                      ? "border border-[var(--selected-border)] bg-[image:var(--selected-bg)] text-text-primary shadow-[var(--accent-glow)]"
                      : "border border-transparent text-text-secondary hover:bg-[var(--unselected-bg)] hover:text-text-primary",
                  )}
                >
                  <Icon aria-hidden weight={active ? "fill" : "bold"} className={cn("size-6 shrink-0", active && "text-[var(--signal-ink)]")} />
                  <span className="max-w-full truncate">{item.label}</span>
                  {/* After the label, so the name reads "Openings 4 waiting" (WCAG 2.5.3); drawn on the icon's corner. */}
                  <BadgePill count={count} className="absolute top-0.5 left-[calc(50%+2px)]" srSuffix={item.badge === "chat" ? "unread" : "waiting"} />
                </Link>
              </Tooltip>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
