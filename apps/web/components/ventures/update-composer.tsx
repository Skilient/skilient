"use client";

import { ImageSquare, X } from "@phosphor-icons/react";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Field, Textarea, useOptionalToast } from "@/components/ui";
import { postVentureUpdate } from "@/lib/actions/ventures";
import { safeAction } from "@/lib/actions/safe-call";
import type { ActionError } from "@/lib/actions/result";
import { prepareImages } from "@/lib/images/downscale";

/** Members post short progress updates with up to 4 images (PRD 5.28 "Updates"). */
export function UpdateComposer({ ventureId }: { ventureId: string }) {
  const router = useRouter();
  const toast = useOptionalToast();
  const form = useRef<HTMLFormElement>(null);
  const fileInput = useRef<HTMLInputElement>(null);
  const inFlightRef = useRef(false);
  const [images, setImages] = useState<{ file: File; url: string }[]>([]);
  const [preparing, setPreparing] = useState<{ done: number; total: number } | null>(null);
  const [error, setError] = useState<ActionError | null>(null);
  const [submitting, setSubmitting] = useState(false);
  useEffect(() => () => images.forEach((i) => URL.revokeObjectURL(i.url)), [images]);

  async function addFiles(list: FileList | null) {
    if (!list?.length || submitting) return;
    setError(null);
    const added = Array.from(list);
    setPreparing({ done: 1, total: added.length });
    try {
      const existing = images.map((i) => i.file);
      const all = await prepareImages(existing, added, 4, (done, total) => setPreparing({ done, total }));
      setImages([...images, ...all.slice(existing.length).map((file) => ({ file, url: URL.createObjectURL(file) }))]);
    } catch (err) {
      setError({ ok: false, code: "invalid_input", message: err instanceof Error ? err.message : "That image couldn't be added." });
    } finally {
      setPreparing(null);
      if (fileInput.current) fileInput.current.value = "";
    }
  }

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (inFlightRef.current) return;
    inFlightRef.current = true;
    setSubmitting(true);
    setError(null);
    const data = new FormData();
    data.set("ventureId", ventureId);
    data.set("body", String(new FormData(event.currentTarget).get("body") ?? ""));
    images.forEach((i) => data.append("images", i.file));
    try {
      const result = await safeAction(() => postVentureUpdate(data));
      if (result.ok) {
        form.current?.reset();
        setImages([]);
        toast({ title: "Posted.", tone: "success" });
        router.refresh();
      } else {
        setError(result);
      }
    } finally {
      inFlightRef.current = false;
      setSubmitting(false);
    }
  }

  return (
    <form method="post" ref={form} onSubmit={onSubmit} noValidate className="flex flex-col gap-3 rounded-lg border border-border-default p-4">
      {error && !error.fields ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      <Field id="update-body" label="Post an update" error={error?.fields?.body} helper="What the team shipped, learned or needs. Everyone who can see the venture reads it.">
        <Textarea
          id="update-body"
          name="body"
          rows={3}
          maxLength={2000}
          required
          aria-invalid={error?.fields?.body ? true : undefined}
          aria-describedby={error?.fields?.body ? "update-body-error" : "update-body-helper"}
        />
      </Field>
      {images.length ? (
        <ul className="grid grid-cols-4 gap-2" aria-label="Images to post">
          {images.map((img, i) => (
            <li key={img.url} className="relative">
              {/* eslint-disable-next-line @next/next/no-img-element -- local preview */}
              <img src={img.url} alt="" className="aspect-square w-full rounded-md object-cover" />
              <button
                type="button"
                aria-label={`Remove image ${i + 1}`}
                onClick={() => setImages(images.filter((_, j) => j !== i))}
                className="absolute top-1 right-1 inline-flex size-7 items-center justify-center rounded-full bg-bg-page/90 focus-visible:outline-2 focus-visible:outline-focus-ring"
              >
                <X aria-hidden weight="bold" className="size-4" />
              </button>
            </li>
          ))}
        </ul>
      ) : null}
      <div className="flex flex-wrap items-center gap-2">
        <Button type="submit" loading={submitting} disabled={Boolean(preparing) || submitting}>
          {preparing ? "Preparing…" : submitting ? (images.length > 0 ? "Uploading…" : "Posting…") : "Post update"}
        </Button>
        <input
          ref={fileInput}
          type="file"
          accept="image/jpeg,image/png,image/webp"
          multiple
          className="sr-only"
          tabIndex={-1}
          aria-label="Add images"
          disabled={images.length >= 4 || Boolean(preparing) || submitting}
          onChange={(e) => void addFiles(e.target.files)}
          data-testid="update-images"
        />
        <Button type="button" variant="ghost" loading={Boolean(preparing)} disabled={images.length >= 4 || submitting} onClick={() => fileInput.current?.click()}>
          <ImageSquare aria-hidden weight="bold" className="size-4" />
          Images ({images.length}/4)
        </Button>
      </div>
      {preparing || submitting ? (
        <div role="status" aria-live="polite" className="flex flex-col gap-1.5 text-body-sm text-text-secondary">
          <span>
            {preparing
              ? `Preparing ${preparing.done} of ${preparing.total} ${preparing.total === 1 ? "photo" : "photos"}…`
              : images.length > 0
                ? `Uploading ${images.length} ${images.length === 1 ? "photo" : "photos"}…`
                : "Posting update…"}
          </span>
          <span aria-hidden className="neu-well-s block h-1.5 w-full overflow-hidden rounded-full">
            <span className="neu-fill block h-full w-full rounded-full bg-primary" />
          </span>
        </div>
      ) : null}
    </form>
  );
}
