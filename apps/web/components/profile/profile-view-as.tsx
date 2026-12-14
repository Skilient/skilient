"use client";

import { Eye } from "@phosphor-icons/react/dist/ssr";
import Link from "next/link";
import { useState, type ReactNode } from "react";
import { cn } from "@/lib/cn";
import type { Visibility } from "@/lib/profile/options";
import { canAudienceViewFullProfile, VIEW_AS_OPTIONS, type ViewAsAudience } from "@/lib/profile/visibility-copy";

/**
 * "View as: Own · Friend · University · Anyone" preview switcher on your own profile (UX-155).
 * Lets a student preview how their profile renders for each audience under their current visibility.
 */
export function ProfileViewAs({
  visibility,
  ownerHeader,
  visitorHeader,
  restrictedHeader,
  tabs,
  children,
}: {
  visibility: Visibility;
  ownerHeader: ReactNode;
  visitorHeader: ReactNode;
  restrictedHeader: ReactNode;
  tabs: ReactNode;
  children: ReactNode;
}) {
  const [audience, setAudience] = useState<ViewAsAudience>("own");
  const isFull = canAudienceViewFullProfile(visibility, audience);

  return (
    <div className="flex min-w-0 flex-col gap-6">
      <div
        className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-border-default bg-bg-surface px-3 py-2"
        data-testid="profile-view-as"
      >
        <span className="flex items-center gap-1.5 text-body-sm font-semibold text-text-secondary">
          <Eye aria-hidden weight="bold" className="size-4" />
          View as:
        </span>
        <div role="group" aria-label="View profile as" className="flex flex-wrap items-center gap-1">
          {VIEW_AS_OPTIONS.map((opt) => {
            const active = audience === opt.value;
            return (
              <button
                key={opt.value}
                type="button"
                aria-pressed={active}
                onClick={() => setAudience(opt.value)}
                className={cn(
                  "min-h-8 rounded-full px-3 py-1 text-body-sm font-semibold transition-colors",
                  active
                    ? "bg-primary text-text-on-primary"
                    : "text-text-secondary hover:bg-bg-subtle hover:text-text-primary",
                )}
              >
                {opt.label}
              </button>
            );
          })}
        </div>
      </div>

      {audience !== "own" ? (
        <div
          role="status"
          className="flex flex-wrap items-center justify-between gap-2 rounded-md border border-border-default bg-bg-subtle px-3 py-2 text-body-sm text-text-secondary"
          data-testid="profile-view-as-banner"
        >
          <span>
            Previewing as{" "}
            <strong className="text-text-primary">
              {audience === "friend" ? "a friend" : audience === "university" ? "someone at your university" : "anyone on Skilient"}
            </strong>
            {isFull ? " (full profile visible)." : " (only your restricted card is shown)."}
          </span>
          <span className="flex items-center gap-3">
            <Link href="/settings/profile" className="font-semibold text-text-primary underline underline-offset-4">
              Change visibility
            </Link>
            <button
              type="button"
              onClick={() => setAudience("own")}
              className="font-semibold text-text-primary underline underline-offset-4"
            >
              Exit preview
            </button>
          </span>
        </div>
      ) : null}

      {audience === "own" ? (
        <>
          {ownerHeader}
          {tabs}
          <div className="min-w-0">{children}</div>
        </>
      ) : isFull ? (
        <>
          {visitorHeader}
          {tabs}
          <div className="min-w-0">{children}</div>
        </>
      ) : (
        restrictedHeader
      )}
    </div>
  );
}
