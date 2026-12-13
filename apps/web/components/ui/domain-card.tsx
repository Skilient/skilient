import { ArrowUpRight } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import type { ReactNode } from "react";
import { cn } from "@/lib/cn";

/** Vibrant domain band tones mapped to energetic spectrum hues. */
export type DomainTone = "signal" | "jute" | "mustard" | "tint" | "ink" | "concrete";

export const DOMAIN_TONE_BAND: Record<DomainTone, string> = {
  signal: "bg-[image:var(--accent-gradient)] bg-[var(--signal)]",
  jute: "bg-[var(--synergy)]",
  mustard: "bg-gradient-to-r from-amber-500 to-yellow-400",
  tint: "bg-gradient-to-r from-rose-500 to-pink-500",
  ink: "bg-gradient-to-r from-cyan-500 to-teal-400",
  concrete: "bg-gradient-to-r from-violet-500 to-indigo-500",
};

export interface DomainMeta {
  label: string;
  value: string | number;
}

/**
 * One module, many domains (the brief §1 move 7 and §3 "Domain card"): a colour band, a pictogram
 * in a raised well, the name, and mono metadata (members, open roles, updated). Only the colour and
 * the pictogram change between domains. The whole card is the link when `href` is given.
 */
export function DomainCard({
  name,
  tone = "signal",
  pictogram,
  meta = [],
  updated,
  href,
  children,
  className,
  headingLevel = 3,
}: {
  name: string;
  tone?: DomainTone;
  pictogram: ReactNode;
  meta?: DomainMeta[];
  /** A recency line in mono, such as "updated 2 h ago". */
  updated?: string;
  href?: string;
  children?: ReactNode;
  className?: string;
  headingLevel?: 2 | 3 | 4;
}) {
  const Heading = `h${headingLevel}` as "h2" | "h3" | "h4";
  return (
    <article
      className={cn(
        "neu-tile relative flex min-w-0 flex-col overflow-hidden",
        href && "glass-interactive group",
        className,
      )}
    >
      <span aria-hidden className={cn("h-2 w-full", DOMAIN_TONE_BAND[tone])} />
      <div className="flex min-w-0 flex-1 flex-col gap-3 p-5">
        <div className="flex min-w-0 items-center gap-3">
          <span aria-hidden className="neu-icon-btn size-12 text-[var(--signal-ink)]">
            {pictogram}
          </span>
          <Heading className="min-w-0 flex-1 text-h4 break-words text-text-primary">
            {href ? (
              <Link href={href as Route} className="after:absolute after:inset-0 after:rounded-[inherit] after:content-[''] focus-visible:outline-none focus-visible:after:outline-2 focus-visible:after:outline-offset-2 focus-visible:after:outline-focus-ring">
                {name}
              </Link>
            ) : (
              name
            )}
          </Heading>
          {href ? (
            <span
              aria-hidden
              className="ml-auto inline-flex size-8 shrink-0 items-center justify-center rounded-full border border-[var(--glass-border)] bg-[var(--unselected-bg)] text-text-secondary transition-colors group-hover:border-[var(--glass-border-hover)] group-hover:text-[var(--signal-ink)]"
            >
              <ArrowUpRight weight="bold" className="size-4 transition-transform duration-150 group-hover:translate-x-0.5 group-hover:-translate-y-0.5" />
            </span>
          ) : null}
        </div>
        {children}
        {meta.length || updated ? (
          <dl className="proof-line neu-mono mt-auto flex-wrap gap-x-4 gap-y-1 text-text-secondary">
            {meta.map((m) => (
              <div key={m.label} className="flex gap-1">
                <dt>{m.label}</dt>
                <dd className="text-text-primary">{m.value}</dd>
              </div>
            ))}
            {updated ? (
              <div className="ml-auto">
                <dt className="sr-only">Updated</dt>
                <dd>{updated}</dd>
              </div>
            ) : null}
          </dl>
        ) : null}
      </div>
    </article>
  );
}
