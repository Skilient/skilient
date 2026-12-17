"use client";

import { Suspense, useEffect, useRef, type ReactNode } from "react";
import { usePathname } from "next/navigation";
import { AppHeader } from "@/components/app/app-header";
import { useCurrentUser } from "@/components/providers/current-user-provider";
import { ChatToastListener } from "@/components/chat/chat-toast-listener";
import { BottomTabs } from "@/components/shell/bottom-tabs";
import { NavBadgesSync } from "@/components/shell/nav-badges";
import { Sidebar } from "@/components/shell/sidebar";
import { useSidebarExpanded } from "@/components/shell/sidebar-state";
import { cn } from "@/lib/cn";
import { MAIN_CONTENT_ID, SkipLink } from "@/components/shell/skip-link";
import { TopBar } from "@/components/shell/top-bar";
import { TourHost, type TourInitial } from "@/components/tour/tour-host";
import type { TourNextAction } from "@/lib/tours/student";

/**
 * The five-area student shell (PRD 5.25, phase 14): the two-tier sidebar on desktop (rail plus
 * levels), the rail alone on tablets, the dock on phones, and the header with ⌘K everywhere. Onboarding, the agreement and a pending
 * deletion keep the plain header, and so do the other portals until they get their own
 * shells (phases 7-9). /ops has its own staff shell (phase 11).
 */
export function AppShell({ children, tour, nextAction = null }: { children: ReactNode; tour: TourInitial; nextAction?: TourNextAction | null }) {
  const user = useCurrentUser();
  const pathname = usePathname();
  const sidebarPinned = useSidebarExpanded();
  const contentRef = useRef<HTMLDivElement>(null);

  // Ensure whichever `<main>` landmark the active route renders can receive skip-link focus (UX-044).
  useEffect(() => {
    const main = contentRef.current?.querySelector<HTMLElement>("main");
    if (!main) return;
    if (!main.id && !document.getElementById(MAIN_CONTENT_ID)) {
      main.id = MAIN_CONTENT_ID;
    }
    if (!main.hasAttribute("tabindex")) {
      main.tabIndex = -1;
    }
  }, [pathname]);

  // The welcome screen owns the whole window: no shell, no header (2026-11-15).
  if (pathname === "/onboarding/done") return <>{children}</>;
  const focused =
    (pathname.startsWith("/onboarding") && pathname !== "/onboarding/done") || pathname === "/agreement" || pathname === "/ops" || pathname.startsWith("/ops/");
  if (!user || focused || user.status === "deleting" || user.role !== "student" || !user.onboardingComplete) {
    return (
      <>
        <SkipLink />
        <AppHeader />
        <div ref={contentRef}>{children}</div>
      </>
    );
  }
  const mobileFullscreenChat = pathname.startsWith("/chat/");
  return (
    <>
      <SkipLink />
      <NavBadgesSync userId={user.id} />
      <ChatToastListener userId={user.id} />
      <Sidebar />
      {/* Padding stays anchored to the pinned rail state so hover-expand floats over the adjacent column without layout shift. */}
      <div
        className={cn(
          "min-w-0 max-w-full transition-[padding] duration-[280ms] ease-[cubic-bezier(0.22,1,0.36,1)] motion-reduce:transition-none",
          sidebarPinned ? "md:pl-[176px] lg:pl-[376px]" : "md:pl-[88px] lg:pl-[288px]",
        )}
      >
        <div className={mobileFullscreenChat ? "hidden md:block" : undefined}>
          <TopBar />
        </div>
        <div ref={contentRef} className={cn("min-w-0 max-w-full md:pb-0", mobileFullscreenChat ? "pb-0" : "pb-28")}>
          {children}
        </div>
      </div>
      <div className={mobileFullscreenChat ? "hidden md:block" : undefined}>
        <BottomTabs />
      </div>
      <Suspense fallback={null}>
        <TourHost tourId="student" initial={tour} nextAction={nextAction} />
      </Suspense>
    </>
  );
}
