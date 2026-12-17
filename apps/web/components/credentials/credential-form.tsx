"use client";

import { useRouter } from "next/navigation";
import { useId, useMemo, useRef, useState, useTransition, type ChangeEvent, type FormEvent } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Field, Input } from "@/components/ui";
import { submitCredentialImage, submitCredentialPdf } from "@/lib/actions/credentials";
import type { ActionError } from "@/lib/actions/result";
import { CREDENTIAL_ACCEPT, CREDENTIAL_PDF_MAX_BYTES, CREDENTIAL_STATUS_LABELS, type CredentialStatus } from "@/lib/credentials/constants";
import { downscaleForUpload } from "@/lib/images/downscale";

const ALLOWED_TYPES = new Set(["application/pdf", "image/jpeg", "image/png", "image/webp"]);
const IMAGE_MAX_BYTES = 15 * 1024 * 1024;
const HASH_STORAGE_KEY = "skilient:credential-hashes";

export interface ExistingCredentialSummary {
  title: string;
  issuer: string;
  status: CredentialStatus;
}

/** Immediate client-side file check on selection (UX-124); server still validates authoritatively. */
export function validateCredentialFileSelection(file: File): string | null {
  if (!ALLOWED_TYPES.has(file.type)) {
    return "Use a PDF, JPEG, PNG or WebP file.";
  }
  if (file.type === "application/pdf" && file.size > CREDENTIAL_PDF_MAX_BYTES) {
    return "PDFs can be up to 5 MB.";
  }
  if (file.type !== "application/pdf" && file.size > IMAGE_MAX_BYTES) {
    return "Images can be up to 15 MB.";
  }
  return null;
}

async function hashFileSha256(file: File): Promise<string | null> {
  try {
    if (!globalThis.crypto?.subtle) return null;
    const buf = await file.arrayBuffer();
    const digest = await globalThis.crypto.subtle.digest("SHA-256", buf);
    return Array.from(new Uint8Array(digest))
      .map((b) => b.toString(16).padStart(2, "0"))
      .join("");
  } catch {
    return null;
  }
}

function readUploadedHashes(): string[] {
  try {
    const raw = window.sessionStorage.getItem(HASH_STORAGE_KEY);
    const parsed = raw ? (JSON.parse(raw) as unknown) : [];
    return Array.isArray(parsed) ? parsed.filter((x): x is string => typeof x === "string") : [];
  } catch {
    return [];
  }
}

function rememberUploadedHash(hash: string) {
  try {
    const set = new Set(readUploadedHashes());
    set.add(hash);
    window.sessionStorage.setItem(HASH_STORAGE_KEY, JSON.stringify([...set].slice(-25)));
  } catch {
    // ignore storage errors
  }
}

/**
 * Add a credential (PRD 5.19, UX-124): validates file type/size immediately on selection, warns early
 * on duplicate certificate titles or file hashes, and submits to private storage.
 */
export function CredentialForm({ existing = [] }: { existing?: ExistingCredentialSummary[] }) {
  const router = useRouter();
  const id = useId();
  const form = useRef<HTMLFormElement>(null);
  const [error, setError] = useState<ActionError | null>(null);
  const [fileError, setFileError] = useState<string | null>(null);
  const [duplicateFileWarning, setDuplicateFileWarning] = useState<string | null>(null);
  const [selectedHash, setSelectedHash] = useState<string | null>(null);
  const [title, setTitle] = useState("");
  const [done, setDone] = useState(false);
  const [pending, startTransition] = useTransition();
  const fields = error?.fields ?? {};
  const effectiveFileError = fileError ?? fields.file;

  const duplicateTitleMatch = useMemo(() => {
    const normalized = title.trim().toLowerCase();
    if (normalized.length < 3) return null;
    return existing.find((c) => c.title.trim().toLowerCase() === normalized) ?? null;
  }, [title, existing]);

  async function onFileChange(event: ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0] ?? null;
    setFileError(null);
    setDuplicateFileWarning(null);
    setSelectedHash(null);
    if (!file) return;

    const validationError = validateCredentialFileSelection(file);
    if (validationError) {
      setFileError(validationError);
      return;
    }

    const hash = await hashFileSha256(file);
    if (hash) {
      setSelectedHash(hash);
      if (readUploadedHashes().includes(hash)) {
        setDuplicateFileWarning("You already uploaded this exact certificate file in this session.");
      }
    }
  }

  function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    const file = data.get("file");
    setError(null);
    setDone(false);
    if (!(file instanceof File) || file.size === 0) {
      setError({ ok: false, code: "invalid_file", message: "Choose a file.", fields: { file: "Choose a PDF or an image." } });
      return;
    }
    const immediateError = validateCredentialFileSelection(file);
    if (immediateError) {
      setFileError(immediateError);
      return;
    }
    startTransition(async () => {
      const text = {
        title: String(data.get("title") ?? ""),
        issuer: String(data.get("issuer") ?? ""),
        issuedOn: String(data.get("issuedOn") ?? ""),
        expiresOn: String(data.get("expiresOn") ?? ""),
        verifyUrl: String(data.get("verifyUrl") ?? ""),
      };
      let result;
      if (file.type === "application/pdf") {
        const body = new FormData();
        for (const [k, v] of Object.entries(text)) body.set(k, v);
        body.set("file", file);
        result = await submitCredentialPdf(body);
      } else {
        let image: File;
        try {
          image = await downscaleForUpload(file);
        } catch (err) {
          const message = err instanceof Error ? err.message : "Use a PDF, JPEG, PNG or WebP file.";
          setError({ ok: false, code: "invalid_file", message, fields: { file: message } });
          return;
        }
        const body = new FormData();
        for (const [k, v] of Object.entries(text)) body.set(k, v);
        body.set("file", image);
        result = await submitCredentialImage(body);
      }
      if (result.ok) {
        if (selectedHash) rememberUploadedHash(selectedHash);
        form.current?.reset();
        setTitle("");
        setFileError(null);
        setDuplicateFileWarning(null);
        setSelectedHash(null);
        setDone(true);
        router.refresh();
      } else {
        setError(result);
      }
    });
  }

  const described = (name: string, helper = false) =>
    (name === "file" ? effectiveFileError : fields[name]) ? `${id}-${name}-error` : helper ? `${id}-${name}-helper` : undefined;

  return (
    <form method="post" ref={form} onSubmit={onSubmit} noValidate className="flex flex-col gap-5" aria-labelledby={`${id}-title`}>
      <h2 id={`${id}-title`} className="text-h3">
        Add a credential
      </h2>
      {error && !Object.keys(fields).length ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      {done ? (
        <p role="status" className="text-body-sm text-text-primary">
          Sent for review. We&apos;ll tell you when it&apos;s approved.
        </p>
      ) : null}
      <Field id={`${id}-file`} label="Certificate file" error={effectiveFileError} helper="A PDF up to 5 MB, or a photo or scan (JPEG, PNG or WebP).">
        <Input
          id={`${id}-file`}
          name="file"
          type="file"
          accept={CREDENTIAL_ACCEPT}
          required
          onChange={(e) => void onFileChange(e)}
          aria-invalid={effectiveFileError ? true : undefined}
          aria-describedby={described("file", true)}
          className="py-2"
        />
      </Field>
      {duplicateFileWarning ? (
        <p role="status" className="rounded-md border border-warning bg-bg-subtle px-3 py-2 text-body-sm text-text-primary" data-testid="credential-duplicate-file">
          {duplicateFileWarning}
        </p>
      ) : null}
      <div className="flex flex-col gap-2">
        <Field id={`${id}-title-input`} label="Title" error={fields.title}>
          <Input
            id={`${id}-title-input`}
            name="title"
            maxLength={120}
            required
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="AWS Certified Cloud Practitioner"
            aria-invalid={fields.title ? true : undefined}
            aria-describedby={described("title")}
          />
        </Field>
        {duplicateTitleMatch ? (
          <p role="status" className="rounded-md border border-warning bg-bg-subtle px-3 py-2 text-body-sm text-text-primary" data-testid="credential-duplicate-title">
            You already have &ldquo;{duplicateTitleMatch.title}&rdquo; ({CREDENTIAL_STATUS_LABELS[duplicateTitleMatch.status]}). Submit anyway only if this is a newer or separate certificate.
          </p>
        ) : null}
      </div>
      <Field id={`${id}-issuer`} label="Issued by" error={fields.issuer}>
        <Input id={`${id}-issuer`} name="issuer" maxLength={120} required placeholder="Amazon Web Services" aria-invalid={fields.issuer ? true : undefined} aria-describedby={described("issuer")} />
      </Field>
      <div className="grid gap-5 sm:grid-cols-2">
        <Field id={`${id}-issued`} label="Issued on" error={fields.issuedOn}>
          <Input id={`${id}-issued`} name="issuedOn" type="date" required aria-invalid={fields.issuedOn ? true : undefined} aria-describedby={described("issuedOn")} />
        </Field>
        <Field id={`${id}-expires`} label="Expires on (optional)" error={fields.expiresOn}>
          <Input id={`${id}-expires`} name="expiresOn" type="date" aria-invalid={fields.expiresOn ? true : undefined} aria-describedby={described("expiresOn")} />
        </Field>
      </div>
      <Field id={`${id}-verify`} label="Verification link (optional)" error={fields.verifyUrl} helper="A link where the issuer confirms it, such as Credly. It speeds up review.">
        <Input id={`${id}-verify`} name="verifyUrl" type="url" inputMode="url" maxLength={500} placeholder="https://" aria-invalid={fields.verifyUrl ? true : undefined} aria-describedby={described("verifyUrl", true)} />
      </Field>
      <Button type="submit" loading={pending} loadingText="Submitting…" disabled={Boolean(fileError)} className="self-start">
        Send for review
      </Button>
    </form>
  );
}
