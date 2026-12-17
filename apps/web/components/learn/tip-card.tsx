"use client";

import { CaretDown, Lightbulb, X } from "@phosphor-icons/react/dist/ssr";
import { useState, useTransition } from "react";
import { Button } from "@/components/ui";
import { dismissTip } from "@/lib/actions/learn";
import { cn } from "@/lib/cn";
import { tipFor, type TipId } from "@/lib/tips";

/**
 * The dismissible first-visit card (PRD 5.27, UX-077): compact collapsible bar on phones so
 * primary content stays above the fold; two lines + "Show me more" inline on larger viewports.
 */
export function TipCard({ tipId, recruiterPortal = false }: { tipId: TipId; recruiterPortal?: boolean }) {
  const tip = tipFor(tipId, { recruiter: recruiterPortal });
  const [gone, setGone] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [more, setMore] = useState(false);
  const [pending, startTransition] = useTransition();
  if (gone) return null;
  return (
    <aside
      aria-label={tip.title}
      className="flex flex-col gap-2 rounded-lg border border-border-default bg-accent-subtle px-3 py-2.5 sm:p-4"
      data-testid={`tip-${tipId}`}
      data-tip-card
    >
      <div className="flex items-start gap-2.5 sm:gap-3">
        <Lightbulb aria-hidden weight="bold" className="mt-0.5 size-5 shrink-0 text-accent" />
        <div className="min-w-0 flex-1">
          <div className="flex items-center justify-between gap-2">
            <p className="text-body-sm font-semibold sm:text-h4">{tip.title}</p>
            <button
              type="button"
              aria-expanded={mobileOpen}
              aria-controls={`tip-body-${tipId}`}
              onClick={() => setMobileOpen((v) => !v)}
              className="inline-flex min-h-8 shrink-0 items-center gap-1 rounded-full px-2 py-1 text-caption font-semibold text-text-secondary hover:text-text-primary sm:hidden"
            >
              <span>{mobileOpen ? "Less" : "Details"}</span>
              <CaretDown aria-hidden weight="bold" className={cn("size-3.5 transition-transform duration-[140ms]", mobileOpen && "rotate-180")} />
            </button>
          </div>
          <div id={`tip-body-${tipId}`} className={cn(mobileOpen ? "mt-1.5 block" : "hidden sm:mt-0.5 sm:block")}>
            <p className="text-body-sm text-text-secondary">{tip.body}</p>
            {more ? (
              <p className="mt-2 text-body-sm text-text-secondary" id={`tip-more-${tipId}`}>
                {tip.more}
              </p>
            ) : (
              <div className="mt-1">
                <Button variant="ghost" size="sm" aria-expanded={false} onClick={() => setMore(true)} className="-ml-3">
                  Show me more
                </Button>
              </div>
            )}
          </div>
        </div>
        <Button
          variant="ghost"
          size="sm"
          loading={pending}
          aria-label={`Dismiss: ${tip.title}`}
          className="-mt-1 -mr-1.5 min-h-8 w-8 shrink-0 px-0 py-0 sm:-mr-2"
          onClick={() =>
            startTransition(async () => {
              setGone(true);
              await dismissTip(tipId);
            })
          }
        >
          <X aria-hidden weight="bold" className="size-4" />
        </Button>
      </div>
    </aside>
  );
}
