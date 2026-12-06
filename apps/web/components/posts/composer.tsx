"use client";

import { CalendarPlus, ImageSquare, X } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useId, useRef, useState } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, FieldError, HelperText, Input, Label, Textarea } from "@/components/ui";
import { createPost } from "@/lib/actions/posts";
import { safeAction } from "@/lib/actions/safe-call";
import { prepareImages } from "@/lib/images/downscale";
import { useMounted } from "@/lib/hooks/use-mounted";
import { cn } from "@/lib/cn";

type Kind = "general" | "poll" | "invite" | "announcement";

/** Events are created by society officers from the society (PRD 5.31), not in the composer. */
const KINDS: { value: Kind; label: string }[] = [
  { value: "general", label: "Post" },
  { value: "poll", label: "Poll" },
  { value: "invite", label: "Venture invite" },
  { value: "announcement", label: "Announcement" },
];

interface Draft {
  kind: Kind;
  audience: "university" | "global";
  body: string;
  options?: string[];
  days?: number;
  ventureId?: string;
  asSociety?: string;
}

function readDraft(key: string): Draft | null {
  try {
    const saved = localStorage.getItem(key);
    return saved ? (JSON.parse(saved) as Draft) : null;
  } catch {
    return null;
  }
}

type ComposerProps = {
  userId: string;
  defaultAudience: "university" | "global";
  ventures: { id: string; title: string; visibility: string }[];
  isStaff: boolean;
  /** A graduate posts to the Global Feed only (PRD 5.25). */
  graduate?: boolean;
  /** Verified societies the user is an officer of: they may post as the society (PRD 5.31). */
  societies?: { id: string; name: string; slug: string }[];
};

/**
 * The saved draft lives in this browser only, so the form mounts after hydration with
 * the draft already in its initial state (no flash, no effect-driven reset).
 */
export function Composer(props: ComposerProps) {
  const mounted = useMounted();
  if (!mounted) {
    return <div aria-hidden className="h-[228px] rounded-lg border border-border-default bg-bg-surface" data-testid="composer-placeholder" />;
  }
  return <ComposerForm {...props} draft={readDraft(`sk:draft:${props.userId}`)} />;
}

/**
 * Composer (PRD 5.6, 5.28). The text draft saves to this browser as you type (images
 * aren't kept). Every limit is checked again on the server.
 */
function ComposerForm({ userId, defaultAudience, ventures, isStaff, graduate = false, societies = [], draft }: ComposerProps & { draft: Draft | null }) {
  const router = useRouter();
  const id = useId();
  const draftKey = `sk:draft:${userId}`;
  const fileInput = useRef<HTMLInputElement>(null);
  const restoredKind: Kind =
    draft?.kind && KINDS.some((k) => k.value === draft.kind) && (draft.kind !== "announcement" || isStaff) && (draft.kind !== "invite" || ventures.length)
      ? draft.kind
      : "general";
  const [kind, setKind] = useState<Kind>(restoredKind);
  const [audience, setAudience] = useState<"university" | "global">(draft?.audience ?? defaultAudience);
  const [body, setBody] = useState(draft?.body ?? "");
  const [images, setImages] = useState<{ file: File; url: string }[]>([]);
  const [ventureId, setVentureId] = useState(
    draft?.ventureId && ventures.some((v) => v.id === draft.ventureId) ? draft.ventureId : (ventures[0]?.id ?? ""),
  );
  const [asSociety, setAsSociety] = useState(
    draft?.asSociety && societies.some((s) => s.id === draft.asSociety) ? draft.asSociety : "",
  );
  const [options, setOptions] = useState(
    Array.isArray(draft?.options) && draft.options.length >= 2 && draft.options.length <= 4 ? draft.options : ["", ""],
  );
  const [days, setDays] = useState(typeof draft?.days === "number" && draft.days >= 1 && draft.days <= 7 ? draft.days : 3);
  const [pinDays, setPinDays] = useState(0);
  const [error, setError] = useState<{ message: string; fields?: Record<string, string>; requestId?: string } | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [preparing, setPreparing] = useState<{ done: number; total: number } | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [queuedOffline, setQueuedOffline] = useState(false);
  const inFlightRef = useRef(false);

  // Keep the text and poll draft (PRD 5.28 "Drafts save automatically").
  useEffect(() => {
    try {
      const hasContent = body.trim().length > 0 || (kind === "poll" && options.some((o) => o.trim().length > 0));
      if (hasContent) {
        localStorage.setItem(draftKey, JSON.stringify({ kind, audience, body, options, days, ventureId, asSociety } satisfies Draft));
      } else {
        localStorage.removeItem(draftKey);
      }
    } catch {
      /* storage unavailable */
    }
  }, [draftKey, kind, audience, body, options, days, ventureId, asSociety]);
  useEffect(() => () => images.forEach((i) => URL.revokeObjectURL(i.url)), [images]);

  const kinds = KINDS.filter((k) => (k.value !== "announcement" || isStaff) && (k.value !== "invite" || ventures.length > 0));
  const allowsImages = kind === "general" || kind === "invite";
  const selectedVenture = ventures.find((v) => v.id === ventureId);
  const canPostAsSociety = societies.length > 0 && (kind === "general" || kind === "poll");
  const society = canPostAsSociety ? societies.find((x) => x.id === asSociety) : undefined;
  // A society posts to its own university's feed.
  const globalAllowed = !society && (kind !== "invite" || selectedVenture?.visibility === "public");
  const universityAllowed = !graduate || Boolean(society);
  const effective: "university" | "global" = society ? "university" : graduate ? "global" : globalAllowed ? audience : "university";

  async function addFiles(list: FileList | null) {
    if (!list?.length || submitting) return;
    setError(null);
    setQueuedOffline(false);
    const addedFiles = Array.from(list);
    setPreparing({ done: 1, total: addedFiles.length });
    try {
      const existing = images.map((i) => i.file);
      const all = await prepareImages(existing, addedFiles, 4, (done, total) => setPreparing({ done, total }));
      const added = all.slice(existing.length).map((file) => ({ file, url: URL.createObjectURL(file) }));
      setImages([...images, ...added]);
    } catch (err) {
      setError({ message: err instanceof Error ? err.message : "That image couldn't be added." });
    } finally {
      setPreparing(null);
      if (fileInput.current) fileInput.current.value = "";
    }
  }

  const sendPost = useCallback(async () => {
    if (inFlightRef.current) return;
    inFlightRef.current = true;
    setSubmitting(true);
    setError(null);
    setNotice(null);
    setQueuedOffline(false);
    try {
      const data: Record<string, unknown> = { type: kind, body, audience: effective };
      if (kind === "invite") data.ventureId = ventureId;
      if (kind === "announcement") data.pinDays = pinDays;
      if (society) data.societyId = society.id;
      if (kind === "poll") {
        data.options = options;
        data.days = days;
      }
      const form = new FormData();
      form.set("data", JSON.stringify(data));
      if (allowsImages) images.forEach((i) => form.append("images", i.file));
      const result = await safeAction(() => createPost(form), {
        offlineMessage: "You're offline. Your draft is saved here — it'll post when you're back.",
        networkMessage: "Couldn't reach Skilient. Your draft is still here — try posting again.",
      });
      if (!result.ok) {
        if (result.code === "offline") setQueuedOffline(true);
        setError({ message: result.message, fields: result.fields, requestId: result.requestId });
        return;
      }
      setBody("");
      setImages([]);
      setOptions(["", ""]);
      try {
        localStorage.removeItem(draftKey);
      } catch {
        /* storage unavailable */
      }
      setNotice("Posted.");
      router.refresh();
    } finally {
      inFlightRef.current = false;
      setSubmitting(false);
    }
  }, [allowsImages, body, days, draftKey, effective, images, kind, options, pinDays, router, society, ventureId]);

  useEffect(() => {
    if (!queuedOffline) return;
    const onOnline = () => {
      void sendPost();
    };
    window.addEventListener("online", onOnline);
    return () => window.removeEventListener("online", onOnline);
  }, [queuedOffline, sendPost]);

  function submit(e: React.FormEvent) {
    e.preventDefault();
    void sendPost();
  }

  const fieldError = (name: string) => error?.fields?.[name];

  return (
    <form method="post" onSubmit={submit} noValidate className="flex flex-col gap-4 rounded-lg border border-border-default bg-bg-surface p-4" aria-label="New post" data-testid="composer" data-tour="composer">
      <div role="radiogroup" aria-label="Post type" className="flex flex-wrap gap-2">
        {kinds.map((k) => (
          <button
            key={k.value}
            type="button"
            role="radio"
            aria-checked={kind === k.value}
            onClick={() => {
              setKind(k.value);
              setError(null);
            }}
            className={cn(
              "h-9 rounded-md border px-3 text-body-sm font-semibold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring",
              kind === k.value ? "border-primary bg-primary-subtle text-text-primary" : "border-border-default text-text-secondary hover:border-border-strong",
            )}
          >
            {k.label}
          </button>
        ))}
      </div>

      {error && !error.fields ? (
        <FormAlert requestId={error.requestId}>
          <span>{error.message}</span>
          {queuedOffline ? (
            <>
              {" "}
              <button
                type="button"
                onClick={() => {
                  setQueuedOffline(false);
                  setError(null);
                }}
                className="font-semibold underline underline-offset-4"
              >
                Cancel auto-post
              </button>
            </>
          ) : null}
        </FormAlert>
      ) : null}

      {canPostAsSociety ? (
        <div className="flex flex-wrap items-end gap-3">
          <div className="flex flex-col gap-1.5">
            <Label htmlFor={`${id}-as`}>Post as</Label>
            <select
              id={`${id}-as`}
              value={asSociety}
              onChange={(e) => setAsSociety(e.target.value)}
              className="h-10 rounded-md border border-border-default bg-bg-subtle px-3 text-body"
              data-testid="post-as"
            >
              <option value="">Yourself</option>
              {societies.map((x) => (
                <option key={x.id} value={x.id}>
                  {x.name}
                </option>
              ))}
            </select>
          </div>
          {society ? (
            <Link href={`/societies/${society.slug}/events/new` as Route} className="inline-flex min-h-10 items-center gap-1.5 text-body-sm font-semibold underline-offset-4 hover:underline">
              <CalendarPlus aria-hidden weight="bold" className="size-4" />
              Create an event instead
            </Link>
          ) : null}
        </div>
      ) : null}

      {kind === "invite" ? (
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${id}-venture`}>Venture</Label>
          <select
            id={`${id}-venture`}
            value={ventureId}
            onChange={(e) => setVentureId(e.target.value)}
            className="h-10 rounded-md border border-border-default bg-bg-subtle px-3 text-body"
          >
            {ventures.map((v) => (
              <option key={v.id} value={v.id}>
                {v.title}
              </option>
            ))}
          </select>
          <HelperText>Readers see its open roles and an Apply button.</HelperText>
        </div>
      ) : null}

      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-body`}>{kind === "poll" ? "Question" : "What's on your mind?"}</Label>
        <Textarea
          id={`${id}-body`}
          value={body}
          onChange={(e) => {
            setBody(e.target.value);
            if (queuedOffline) setQueuedOffline(false);
          }}
          rows={kind === "poll" ? 2 : 4}
          maxLength={2000}
          aria-invalid={fieldError("body") ? true : undefined}
          aria-describedby={`${id}-count`}
        />
        <div className="flex justify-between gap-2">
          {fieldError("body") ? <FieldError>{fieldError("body")}</FieldError> : <span />}
          <span id={`${id}-count`} className="text-caption text-text-secondary tabular-nums">
            {body.length}/2,000
          </span>
        </div>
      </div>

      {kind === "poll" ? (
        <fieldset className="flex flex-col gap-2">
          <legend className="text-label text-text-secondary uppercase">Options</legend>
          {options.map((o, i) => (
            <div key={i} className="flex gap-2">
              <Input
                aria-label={`Option ${i + 1}`}
                value={o}
                maxLength={80}
                onChange={(e) => {
                  setOptions(options.map((x, j) => (j === i ? e.target.value : x)));
                  if (queuedOffline) setQueuedOffline(false);
                }}
              />
              {options.length > 2 ? (
                <Button type="button" variant="ghost" size="sm" aria-label={`Remove option ${i + 1}`} onClick={() => setOptions(options.filter((_, j) => j !== i))}>
                  <X aria-hidden weight="bold" className="size-4" />
                </Button>
              ) : null}
            </div>
          ))}
          {fieldError("options") ? <FieldError>{fieldError("options")}</FieldError> : null}
          <div className="flex flex-wrap items-center gap-3">
            {options.length < 4 ? (
              <Button type="button" variant="ghost" size="sm" onClick={() => setOptions([...options, ""])}>
                Add an option
              </Button>
            ) : null}
            <label className="flex items-center gap-2 text-body-sm">
              Closes after
              <select value={days} onChange={(e) => setDays(Number(e.target.value))} className="h-9 rounded-md border border-border-default bg-bg-subtle px-2">
                {[1, 2, 3, 4, 5, 6, 7].map((d) => (
                  <option key={d} value={d}>
                    {d} {d === 1 ? "day" : "days"}
                  </option>
                ))}
              </select>
            </label>
          </div>
        </fieldset>
      ) : null}

      {kind === "announcement" ? (
        <label className="flex items-center gap-2 text-body-sm">
          Pin to the top for
          <select value={pinDays} onChange={(e) => setPinDays(Number(e.target.value))} className="h-9 rounded-md border border-border-default bg-bg-subtle px-2">
            <option value={0}>Don&apos;t pin</option>
            {[1, 2, 3, 4, 5, 6, 7].map((d) => (
              <option key={d} value={d}>
                {d} {d === 1 ? "day" : "days"}
              </option>
            ))}
          </select>
        </label>
      ) : null}

      {allowsImages && images.length ? (
        <ul className="grid grid-cols-4 gap-2" aria-label="Images to post">
          {images.map((img, i) => (
            <li key={img.url} className="relative">
              {/* eslint-disable-next-line @next/next/no-img-element -- local preview */}
              <img src={img.url} alt="" className="aspect-square w-full rounded-md object-cover" />
              <button
                type="button"
                aria-label={`Remove image ${i + 1}`}
                disabled={submitting}
                onClick={() => {
                  setImages(images.filter((_, j) => j !== i));
                  if (queuedOffline) setQueuedOffline(false);
                }}
                className="absolute top-1 right-1 inline-flex size-7 items-center justify-center rounded-full bg-bg-page/90 text-text-primary focus-visible:outline-2 focus-visible:outline-focus-ring disabled:opacity-50"
              >
                <X aria-hidden weight="bold" className="size-4" />
              </button>
            </li>
          ))}
        </ul>
      ) : null}

      <div className="flex flex-wrap items-center justify-between gap-3 border-t border-border-muted pt-3">
        <div className="flex flex-wrap items-center gap-2">
          {allowsImages ? (
            <>
              <input
                ref={fileInput}
                id={`${id}-images`}
                type="file"
                accept="image/jpeg,image/png,image/webp"
                multiple
                className="sr-only"
                tabIndex={-1}
                aria-label="Add images"
                onChange={(e) => void addFiles(e.target.files)}
                disabled={images.length >= 4 || Boolean(preparing) || submitting}
                data-testid="post-images"
              />
              <Button type="button" variant="ghost" size="sm" loading={Boolean(preparing)} disabled={images.length >= 4 || submitting} onClick={() => fileInput.current?.click()}>
                <ImageSquare aria-hidden weight="bold" className="size-4" />
                Images ({images.length}/4)
              </Button>
            </>
          ) : null}
          {kind !== "announcement" ? (
            <div role="radiogroup" aria-label="Who sees it" className="flex overflow-hidden rounded-md border border-border-default">
              {(["university", "global"] as const).map((a) => (
                <button
                  key={a}
                  type="button"
                  role="radio"
                  aria-checked={effective === a}
                  disabled={(a === "global" && !globalAllowed) || (a === "university" && !universityAllowed)}
                  title={a === "university" && !universityAllowed ? "Graduates post to the Global Feed" : undefined}
                  onClick={() => setAudience(a)}
                  className={cn(
                    "h-9 px-3 text-body-sm font-semibold focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus-ring disabled:opacity-50",
                    effective === a ? "bg-primary-subtle text-text-primary" : "text-text-secondary",
                  )}
                >
                  {a === "university" ? "University" : "Global"}
                </button>
              ))}
            </div>
          ) : (
            <span className="text-body-sm text-text-secondary">Platform news, seen by everyone</span>
          )}
        </div>
        <Button type="submit" loading={submitting} disabled={Boolean(preparing) || submitting}>
          {preparing ? "Preparing…" : submitting ? (allowsImages && images.length > 0 ? "Uploading…" : "Posting…") : "Post"}
        </Button>
      </div>
      {preparing || submitting ? (
        <div role="status" aria-live="polite" className="flex flex-col gap-1.5 text-body-sm text-text-secondary" data-testid="composer-status">
          <span>
            {preparing
              ? `Preparing ${preparing.done} of ${preparing.total} ${preparing.total === 1 ? "photo" : "photos"}…`
              : allowsImages && images.length > 0
                ? `Uploading ${images.length} ${images.length === 1 ? "photo" : "photos"}…`
                : "Posting…"}
          </span>
          <span aria-hidden className="neu-well-s block h-1.5 w-full overflow-hidden rounded-full">
            <span className="neu-fill block h-full w-full rounded-full bg-primary" />
          </span>
        </div>
      ) : notice ? (
        <p role="status" aria-live="polite" className="text-body-sm text-text-secondary" data-testid="composer-status">
          {notice}
        </p>
      ) : null}
    </form>
  );
}
