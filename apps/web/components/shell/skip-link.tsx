"use client";

import type { MouseEvent } from "react";

export const MAIN_CONTENT_ID = "main-content";

/**
 * First focusable control in the app shell (WCAG 2.4.1, UX-044): visually hidden until focused,
 * then moves focus straight to the page's `<main>` landmark past the rail and header.
 */
export function SkipLink({ targetId = MAIN_CONTENT_ID }: { targetId?: string }) {
  const onClick = (event: MouseEvent<HTMLAnchorElement>) => {
    const target = document.getElementById(targetId) ?? document.querySelector<HTMLElement>("main");
    if (!target) return;
    event.preventDefault();
    if (!target.id) target.id = targetId;
    if (!target.hasAttribute("tabindex")) target.tabIndex = -1;
    target.focus();
  };

  return (
    <a
      href={`#${targetId}`}
      onClick={onClick}
      className="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 focus:inline-flex focus:min-h-[44px] focus:items-center focus:rounded-full focus:bg-bg-elevated focus:px-4 focus:text-body-sm focus:font-semibold focus:text-text-primary focus:shadow-4 focus:outline-2 focus:outline-offset-2 focus:outline-focus-ring"
      data-testid="skip-to-content"
    >
      Skip to content
    </a>
  );
}
