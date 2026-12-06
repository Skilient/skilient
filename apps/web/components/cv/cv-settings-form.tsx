"use client";

import { ArrowDown, ArrowUp } from "@phosphor-icons/react";
import { useId, useState, useTransition } from "react";
import { Button, Checkbox, FieldError, Switch, useOptionalToast } from "@/components/ui";
import { saveCvSettings } from "@/lib/actions/cv";
import { SECTION_HEADINGS } from "@/lib/cv/document";
import { CV_SECTIONS, type CvSection } from "@/lib/cv/types";

type Visibility = "private" | "link" | "recruiters";

const VISIBILITY: { value: Visibility; label: string; hint: string }[] = [
  { value: "private", label: "Only me", hint: "Share links are paused." },
  { value: "link", label: "Anyone with a share link", hint: "Links you make open your newest version." },
  { value: "recruiters", label: "Share links and recruiters on Skilient", hint: "Verified recruiters on Skilient and anyone with a share link." },
];

/**
 * Sections on or off and in order, the header lines, and who can open the web CV (PRD 5.18).
 * Changes apply to the next version: the 1st of next month on Free (decisions.md 2026-10-01).
 */
export function CvSettingsForm({
  initial,
  applyLabel,
  recruiterPortal = false,
  canRefresh = false,
  isRevoked = false,
}: {
  initial: { sections: CvSection[]; showPercentile: boolean; showEmail: boolean; visibility: Visibility };
  applyLabel: string;
  recruiterPortal?: boolean;
  canRefresh?: boolean;
  isRevoked?: boolean;
}) {
  const visibleOptions = VISIBILITY.filter((v) => v.value !== "recruiters" || recruiterPortal || initial.visibility === "recruiters").map((v) =>
    v.value === "recruiters" && !recruiterPortal ? { ...v, hint: "Recruiter accounts aren't open on Skilient yet." } : v,
  );
  const id = useId();
  const toast = useOptionalToast();
  const [order, setOrder] = useState<CvSection[]>([...initial.sections, ...CV_SECTIONS.filter((s) => !initial.sections.includes(s))]);
  const [on, setOn] = useState<Set<CvSection>>(new Set(initial.sections));
  const [showPercentile, setShowPercentile] = useState(initial.showPercentile);
  const [showEmail, setShowEmail] = useState(initial.showEmail);
  const [visibility, setVisibility] = useState<Visibility>(initial.visibility);
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  function move(i: number, by: -1 | 1) {
    setOrder((o) => {
      const next = [...o];
      [next[i], next[i + by]] = [next[i + by], next[i]];
      return next;
    });
  }

  return (
    <form method="post"
      className="flex flex-col gap-5"
      aria-busy={pending || undefined}
      onSubmit={(e) => {
        e.preventDefault();
        setError(null);
        setSaved(false);
        startTransition(async () => {
          const result = await saveCvSettings({ sections: order.filter((s) => on.has(s)), showPercentile, showEmail, visibility });
          if (result.ok) {
            setSaved(true);
            toast({
              title: "CV settings saved",
              description: canRefresh
                ? `Applies to your next signed CV (${applyLabel}), or use Refresh now under Updates.`
                : `Visibility applies right away. Section and header changes apply on ${applyLabel}.`,
              tone: "info",
            });
          } else setError(result.message);
        });
      }}
    >
      <fieldset className="flex flex-col gap-2">
        <legend className="text-h4">Sections and order</legend>
        <ol className="flex flex-col gap-1">
          {order.map((s, i) => (
            <li key={s} className="flex items-center gap-2 rounded-md px-1 py-1 hover:bg-bg-subtle">
              <Checkbox
                id={`${id}-${s}`}
                checked={on.has(s)}
                onCheckedChange={(v) =>
                  setOn((prev) => {
                    const next = new Set(prev);
                    if (v === true) next.add(s);
                    else next.delete(s);
                    return next;
                  })
                }
              />
              <label htmlFor={`${id}-${s}`} className="flex-1 text-body">
                {SECTION_HEADINGS[s]}
              </label>
              <button
                type="button"
                className="inline-flex size-8 items-center justify-center rounded-sm text-text-secondary hover:bg-bg-muted disabled:opacity-40"
                aria-label={`Move ${SECTION_HEADINGS[s]} up`}
                disabled={i === 0}
                onClick={() => move(i, -1)}
              >
                <ArrowUp aria-hidden size={16} />
              </button>
              <button
                type="button"
                className="inline-flex size-8 items-center justify-center rounded-sm text-text-secondary hover:bg-bg-muted disabled:opacity-40"
                aria-label={`Move ${SECTION_HEADINGS[s]} down`}
                disabled={i === order.length - 1}
                onClick={() => move(i, 1)}
              >
                <ArrowDown aria-hidden size={16} />
              </button>
            </li>
          ))}
        </ol>
      </fieldset>

      <div className="flex items-start justify-between gap-4">
        <div>
          <label id={`${id}-pct-label`} htmlFor={`${id}-pct`} className="text-body">
            Show my percentile (top N%)
          </label>
          <p id={`${id}-pct-desc`} className="text-body-sm text-text-secondary">
            Your tier shows once you reach Spark. The percentile shows only within the top half.
          </p>
        </div>
        <Switch id={`${id}-pct`} aria-labelledby={`${id}-pct-label`} aria-describedby={`${id}-pct-desc`} checked={showPercentile} onCheckedChange={setShowPercentile} />
      </div>
      <div className="flex items-start justify-between gap-4">
        <div>
          <label id={`${id}-email-label`} htmlFor={`${id}-email`} className="text-body">
            Show my university email
          </label>
          <p id={`${id}-email-desc`} className="text-body-sm text-text-secondary">
            Otherwise the CV says to contact you through Skilient.
          </p>
        </div>
        <Switch id={`${id}-email`} aria-labelledby={`${id}-email-label`} aria-describedby={`${id}-email-desc`} checked={showEmail} onCheckedChange={setShowEmail} />
      </div>

      <fieldset className="flex flex-col gap-2">
        <legend className="text-h4">Who can open your web CV</legend>
        {visibleOptions.map((v) => (
          <label key={v.value} className="flex items-start gap-3 text-body">
            <input
              type="radio"
              name={`${id}-visibility`}
              value={v.value}
              checked={visibility === v.value}
              onChange={() => setVisibility(v.value)}
              className="mt-1 size-4"
            />
            <span>
              {v.label}
              <span className="block text-body-sm text-text-secondary">{v.hint}</span>
            </span>
          </label>
        ))}
      </fieldset>

      <div className="flex flex-col gap-2">
        <p className="text-caption text-text-secondary">
          Visibility changes apply immediately. Section and header changes take effect on your next signed CV ({applyLabel}).
        </p>
        <Button type="submit" loading={pending} loadingText="Saving…" disabled={on.size === 0}>
          Save CV settings
        </Button>
        {saved ? (
          <div role="status" className="rounded-md border border-border-strong bg-bg-subtle p-3 text-body-sm text-text-primary" data-testid="cv-settings-saved">
            <p className="font-semibold">Settings saved.</p>
            <p className="mt-1 text-text-secondary">
              Visibility applies right away. Section and header changes take effect on your next signed CV on {applyLabel}.{" "}
              {canRefresh ? (
                <>
                  Want an updated signed CV right away? Use{" "}
                  <a href="#refresh-h" className="font-semibold text-text-primary underline underline-offset-4">
                    Refresh now
                  </a>{" "}
                  under Updates.
                </>
              ) : (
                <>
                  Want an updated signed CV sooner? Use{" "}
                  <a href="#refresh-h" className="font-semibold text-text-primary underline underline-offset-4">
                    Refresh CV
                  </a>{" "}
                  under Updates (Student Pro).
                </>
              )}
              {isRevoked ? (
                <>
                  {" "}
                  Your current version is revoked — use{" "}
                  <a href="#versions-h" className="font-semibold text-text-primary underline underline-offset-4">
                    Issue under a new code
                  </a>{" "}
                  under Versions to restore share links.
                </>
              ) : null}
            </p>
          </div>
        ) : (
          <p role="status" className="sr-only" />
        )}
        {error ? <FieldError>{error}</FieldError> : null}
      </div>
    </form>
  );
}
