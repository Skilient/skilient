"use client";

import type { Route } from "next";
import { useRouter } from "next/navigation";
import { useId, useState, useTransition } from "react";
import { Button, Field, FieldError, HelperText, Input } from "@/components/ui";
import { extractVerifyTargetFromPdf, isPdfBuffer } from "@/lib/cv/pdf-extract";
import { normaliseCode } from "@/lib/cv/signing/sign.ts";

const MAX_PDF_BYTES = 15 * 1024 * 1024;

/**
 * Standalone "Check a PDF" drop/picker on /verify (UX-106): hashes the file in the browser with
 * Web Crypto, reads its Skilient verification code on-device, and routes to /verify/<code>?pdf=<sha256>
 * (or /verify/transcript/<id>?pdf=<sha256>). If no code can be read from the PDF, keeps the hash
 * and asks for the printed code so the file can still be checked without uploading it.
 */
export function VerifyPdfUpload() {
  const id = useId();
  const router = useRouter();
  const [dragging, setDragging] = useState(false);
  const [pendingPdf, setPendingPdf] = useState<{ name: string; hash: string } | null>(null);
  const [manualCode, setManualCode] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  function inspectFile(file: File) {
    setError(null);
    setPendingPdf(null);
    if (file.size === 0 || file.size > MAX_PDF_BYTES) {
      setError("Choose a PDF file under 15 MB.");
      return;
    }
    startTransition(async () => {
      try {
        const buffer = await file.arrayBuffer();
        const bytes = new Uint8Array(buffer);
        if (!isPdfBuffer(bytes)) {
          setError("That file doesn't look like a PDF. Choose a Skilient CV or transcript PDF.");
          return;
        }
        const digest = await crypto.subtle.digest("SHA-256", buffer);
        const hex = Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
        const target = await extractVerifyTargetFromPdf(buffer);
        if (target?.kind === "code") {
          router.push(`/verify/${target.code}?pdf=${hex}` as Route);
          return;
        }
        if (target?.kind === "transcript") {
          router.push(`/verify/transcript/${target.id}?pdf=${hex}` as Route);
          return;
        }
        setPendingPdf({ name: file.name, hash: hex });
      } catch {
        setError("We couldn't read that file. Try again.");
      }
    });
  }

  return (
    <section aria-labelledby={`${id}-h`} className="neu-card p-6 sm:p-8" aria-busy={pending || undefined}>
      <h2 id={`${id}-h`} className="neu-h3">
        Check a PDF
      </h2>
      <p className="mt-2 text-body-sm text-text-secondary">
        Drop or choose a Skilient CV or Record transcript PDF to check whether the file is genuine and unchanged.
      </p>

      <div
        className={`mt-4 flex flex-col gap-3 rounded-lg border-2 border-dashed p-5 transition-colors ${
          dragging ? "border-accent bg-bg-subtle" : "border-border-strong bg-bg-surface"
        }`}
        onDragOver={(e) => {
          e.preventDefault();
          setDragging(true);
        }}
        onDragLeave={() => setDragging(false)}
        onDrop={(e) => {
          e.preventDefault();
          setDragging(false);
          const dropped = e.dataTransfer.files?.[0];
          if (dropped) inspectFile(dropped);
        }}
        data-testid="verify-pdf-dropzone"
      >
        <label htmlFor={`${id}-file`} className="text-body-sm font-semibold">
          Choose a PDF file
        </label>
        <input
          id={`${id}-file`}
          type="file"
          accept="application/pdf,.pdf"
          disabled={pending}
          aria-describedby={`${id}-help`}
          className="text-body-sm file:mr-3 file:rounded-md file:border file:border-border-default file:bg-bg-subtle file:px-3 file:py-1.5 file:text-body-sm"
          onChange={(e) => {
            const picked = e.target.files?.[0];
            if (picked) inspectFile(picked);
          }}
          data-testid="verify-pdf-file"
        />
        <HelperText id={`${id}-help`}>
          {pending
            ? "Checking PDF fingerprint on your device…"
            : "The file stays on your device; only its fingerprint (SHA-256) and verification code are checked."}
        </HelperText>
      </div>

      {pendingPdf ? (
        <form
          method="post"
          className="mt-4 flex flex-col gap-3 rounded-md border border-border-strong bg-bg-subtle p-4"
          data-testid="verify-pdf-manual-code"
          onSubmit={(e) => {
            e.preventDefault();
            const code = normaliseCode(manualCode);
            if (!code) {
              setError("Codes have 10 letters and numbers, like ABCDE-12345.");
              return;
            }
            setError(null);
            router.push(`/verify/${code}?pdf=${pendingPdf.hash}` as Route);
          }}
        >
          <p className="text-body-sm text-text-primary">
            We couldn&rsquo;t read a verification code from <span className="font-semibold">{pendingPdf.name}</span>. Enter the 10-character code
            printed in its footer to verify the file.
          </p>
          <Field id={`${id}-code`} label="Code from the PDF footer">
            <Input
              id={`${id}-code`}
              value={manualCode}
              onChange={(e) => setManualCode(e.target.value)}
              autoComplete="off"
              placeholder="ABCDE-12345"
              className="font-mono"
              required
            />
          </Field>
          <div>
            <Button type="submit" variant="secondary">
              Check this PDF
            </Button>
          </div>
        </form>
      ) : null}

      {error ? (
        <div className="mt-3">
          <FieldError>{error}</FieldError>
        </div>
      ) : null}
    </section>
  );
}
