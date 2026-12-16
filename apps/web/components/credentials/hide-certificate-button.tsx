"use client";

import { EyeSlash } from "@phosphor-icons/react";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { setRecordDisplay } from "@/lib/actions/record";

/** Lets the profile owner hide an event certificate from their profile without losing it from their Record (scope 5.2). */
export function HideCertificateButton({ entryId, title }: { entryId: string; title: string }) {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  return (
    <span className="inline-flex items-center gap-2">
      <button
        type="button"
        disabled={pending}
        aria-label={`Hide ${title} from profile`}
        data-testid={`hide-cert-${entryId}`}
        className="inline-flex min-h-[24px] items-center gap-1 text-caption text-text-secondary underline underline-offset-4 hover:text-text-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring disabled:opacity-60"
        onClick={() =>
          startTransition(async () => {
            setError(null);
            const r = await setRecordDisplay({ entryId, pinned: false, hidden: true });
            if (!r.ok) setError(r.message);
            else router.refresh();
          })
        }
      >
        <EyeSlash aria-hidden className="size-3.5" />
        {pending ? "Hiding…" : "Hide from profile"}
      </button>
      {error ? (
        <span role="alert" className="text-caption text-text-error">
          {error}
        </span>
      ) : null}
    </span>
  );
}
