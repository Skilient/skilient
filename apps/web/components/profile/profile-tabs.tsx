"use client";

import type { Route } from "next";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { cn } from "@/lib/cn";

/** Overview, Ventures, Skills, Activity as nested routes (PRD 5.4). */
export function ProfileTabs({ username }: { username: string }) {
  const pathname = usePathname();
  const base = `/profile/${username}`;
  const tabs = [
    { href: base, label: "Overview" },
    { href: `${base}/ventures`, label: "Ventures" },
    { href: `${base}/skills`, label: "Skills" },
    { href: `${base}/activity`, label: "Activity" },
  ];
  return (
    <nav aria-label="Profile sections" className="max-w-full">
      <ul className="flex flex-wrap items-center gap-2">
        {tabs.map((t) => {
          const active = pathname === t.href;
          return (
            <li key={t.href}>
              <Link
                href={t.href as Route}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-[44px] items-center rounded-full px-4 py-2 text-body-sm font-semibold whitespace-nowrap transition-all duration-[160ms] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring",
                  active ? "glass-pill-selected" : "glass-pill-unselected",
                )}
              >
                {t.label}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
