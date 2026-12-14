"use client";

import { Check, CheckCircle, X } from "@phosphor-icons/react";
import { useState, useTransition } from "react";
import { ensureViewRecorded } from "@/components/posts/view-tracker";
import { answerSurvey } from "@/lib/actions/posts";
import type { PostSurvey } from "@/lib/data/posts";
import { cn } from "@/lib/cn";

/**
 * The micro-survey (PRD 5.28; December rework, scope section 8): one fixed question per reader
 * per post, a tick and a cross, no dismiss or skip. It sits unboxed in the post's footer, after
 * Comment and Share (its own line on phones), and fades in only once the reader's view has
 * qualified (60% on screen for 1.5 s); its space is held from the start so nothing jumps.
 * After answering it shows the public line, "You said Yes · Change" and the 10-minute note.
 */
export function SurveyStrip({
  postId,
  survey,
  shownAt,
  qualified,
  publicLine,
  className,
}: {
  postId: string;
  survey: PostSurvey;
  /** When the question appeared (the qualified moment): the answer's latency counts from here. */
  shownAt: number | null;
  qualified: boolean;
  publicLine: React.ReactNode;
  className?: string;
}) {
  const [answer, setAnswer] = useState<boolean | null>(survey.myAnswer);
  const [canChange, setCanChange] = useState(survey.canChange);
  const [changing, setChanging] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const send = (value: boolean) =>
    startTransition(async () => {
      setMessage(null);
      if (!qualified || shownAt === null) return;
      await ensureViewRecorded(postId);
      const result = await answerSurvey(postId, value, performance.now() - shownAt);
      if (result.ok) {
        const first = answer === null;
        setAnswer(value);
        setChanging(false);
        if (first) setCanChange(true);
      } else {
        setMessage(result.message);
        if (result.code === "duplicate") setCanChange(false);
      }
    });

  const error = message ? (
    <p role="alert" className="basis-full text-caption text-text-error">
      {message}
    </p>
  ) : null;

  if (answer !== null && !changing) {
    return (
      <div className={cn("flex min-w-0 flex-col gap-0.5", className)} data-testid="survey-answered">
        <div className="flex flex-wrap items-center gap-x-2 gap-y-0.5 text-body-sm text-text-secondary">
          {publicLine ? <span className="min-w-0">{publicLine}</span> : null}
          {publicLine ? <span aria-hidden>·</span> : null}
          <span className="inline-flex items-center gap-1.5" data-testid="survey-my-answer">
            <CheckCircle aria-hidden weight="bold" className="size-4 text-success" />
            <span>You said {answer ? "Yes" : "No"}</span>
            {canChange ? (
              <>
                <span aria-hidden>·</span>
                <button
                  type="button"
                  className="inline-flex min-h-[24px] min-w-[24px] items-center underline underline-offset-4 hover:text-text-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring"
                  onClick={() => setChanging(true)}
                >
                  Change
                </button>
              </>
            ) : null}
          </span>
        </div>
        <p className="text-caption text-text-secondary" data-testid="survey-window-note">
          Answers are final after 10 minutes
        </p>
        {error}
      </div>
    );
  }

  const shown = qualified || changing;
  return (
    <div
      className={cn(
        "flex min-w-0 flex-wrap items-center gap-x-1 transition-[opacity,visibility] duration-150 motion-reduce:transition-none",
        shown ? "visible opacity-100" : "invisible opacity-0",
        className,
      )}
      aria-hidden={shown ? undefined : true}
      data-testid="survey-strip"
      data-shown={shown ? "true" : "false"}
    >
      <p className="text-body-sm text-text-secondary" id={`survey-${postId}`}>
        {survey.question}
      </p>
      <div className="flex shrink-0 items-center" role="group" aria-labelledby={`survey-${postId}`}>
        {([true, false] as const).map((v) => (
          <button
            key={String(v)}
            type="button"
            aria-label={v ? `Yes: ${survey.question}` : `No: ${survey.question}`}
            aria-pressed={changing ? answer === v : undefined}
            disabled={pending || !shown}
            onClick={() => send(v)}
            className={cn(
              "inline-flex size-[44px] items-center justify-center rounded-full border border-transparent text-text-secondary transition-colors duration-150 hover:border-border-default hover:text-text-primary focus-visible:border-border-default focus-visible:text-text-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring disabled:opacity-60 motion-reduce:transition-none",
              changing && answer === v && "border-primary bg-primary-subtle text-text-primary",
            )}
          >
            {v ? <Check aria-hidden weight="bold" className="size-5" /> : <X aria-hidden weight="bold" className="size-5" />}
          </button>
        ))}
      </div>
      {changing ? (
        <span className="inline-flex basis-full items-center gap-2 text-caption text-text-secondary">
          <span data-testid="survey-window-note">Answers are final after 10 minutes</span>
          <span aria-hidden>·</span>
          <button
            type="button"
            className="inline-flex min-h-[24px] items-center underline underline-offset-4 hover:text-text-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring"
            onClick={() => {
              setChanging(false);
              setMessage(null);
            }}
          >
            Cancel
          </button>
        </span>
      ) : null}
      {error}
    </div>
  );
}
