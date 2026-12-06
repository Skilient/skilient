"use client";

import { ChartBar } from "@phosphor-icons/react";
import { useState, useTransition } from "react";
import { Button, Dialog, DialogClose, DialogContent, DialogFooter } from "@/components/ui";
import { getPostInsights, type InsightRow } from "@/lib/actions/posts";
import type { PostCardData } from "@/lib/data/posts";

/** Formats the public micro-survey summary parts (3+ positive ticks) for display. */
export function formatPublicLine(parts: PostCardData["publicLine"]): string {
  return parts.map((p, i) => `${p.count} ${i === 0 ? (p.count === 1 ? "person " : "people ") : ""}${p.phrase}`).join(" · ");
}

/**
 * Post insights (PRD 5.28, paid): the author's full tick/cross breakdown. Free authors see
 * the public summary first (UX-086) followed by what Student Pro offers; the server refuses the
 * breakdown without the entitlement.
 */
export function InsightsButton({ postId, publicLine = [] }: { postId: string; publicLine?: PostCardData["publicLine"] }) {
  const [open, setOpen] = useState(false);
  const [rows, setRows] = useState<InsightRow[] | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  const publicSummary = publicLine.length ? formatPublicLine(publicLine) : "Public summary appears after 3 answers.";
  return (
    <>
      <Button
        variant="ghost"
        size="sm"
        loading={pending}
        onClick={() =>
          startTransition(async () => {
            const result = await getPostInsights(postId);
            if (result.ok) {
              setRows(result.data);
              setMessage(null);
            } else {
              setRows(null);
              setMessage(result.message);
            }
            setOpen(true);
          })
        }
      >
        <ChartBar aria-hidden weight="bold" className="size-4" />
        Insights
      </Button>
      <Dialog open={open} onOpenChange={setOpen}>
        <DialogContent
          title="Post insights"
          description={rows ? "How readers answered each question on this post." : undefined}
        >
          <div className="neu-well-s flex flex-col gap-1 p-3" data-testid="insights-public-summary">
            <p className="text-label font-semibold text-text-secondary uppercase">Public summary</p>
            <p className="text-body-sm text-text-primary">{publicSummary}</p>
          </div>
          {rows ? (
            <table className="w-full text-body-sm">
              <thead>
                <tr className="text-left text-label text-text-secondary uppercase">
                  <th className="py-1">Question</th>
                  <th className="py-1 text-right">Yes</th>
                  <th className="py-1 text-right">No</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((r) => (
                  <tr key={r.dimension} className="border-t border-border-muted">
                    <td className="py-1">{r.label}</td>
                    <td className="py-1 text-right tabular-nums">{r.ticks}</td>
                    <td className="py-1 text-right tabular-nums">{r.crosses}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <div className="flex flex-col gap-2" data-testid="insights-upgrade">
              <p className="text-body-sm text-text-secondary">
                See how readers answered every question on your posts: informative, interesting, credible, clear and more, with views and commenters. Everyone sees the public line; the full breakdown is part of Student Pro.
              </p>
              {message ? <p className="text-body-sm font-medium text-text-primary">{message}</p> : null}
            </div>
          )}
          <DialogFooter>
            <DialogClose asChild>
              <Button variant="ghost">Close</Button>
            </DialogClose>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  );
}
