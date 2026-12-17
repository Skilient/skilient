import { ArrowSquareOut, SealCheck } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { HideCertificateButton } from "@/components/credentials/hide-certificate-button";
import { formatCode } from "@/lib/cv/signing/sign.ts";
import type { ProfileCredential } from "@/lib/data/credentials";

/**
 * Approved, unexpired uploaded credentials plus signed verified-host event certificates on a profile
 * (PRD 5.19 + December 2026 rework, part 3.3; scope section 5.2). Uploaded files are never shown here.
 */
export function ProfileCredentials({ items, isOwner = false }: { items: ProfileCredential[]; isOwner?: boolean }) {
  return (
    <ul className="flex flex-col divide-y divide-border-muted rounded-lg border border-border-default" data-testid="profile-credentials">
      {items.map((c) => (
        <li key={c.id} className="flex flex-col gap-1 px-4 py-3" data-testid={c.source === "event" ? "profile-event-cert" : "profile-uploaded-cert"}>
          <p className="text-body font-semibold break-words">{c.title}</p>
          <p className="flex flex-wrap items-center gap-x-2 gap-y-1 text-body-sm text-text-secondary">
            <span>{c.issuer}</span>
            {c.source === "event" ? (
              <span className="inline-flex items-center gap-1 text-text-primary">
                <SealCheck aria-hidden weight="fill" className="size-4 text-verified" />
                Verified
              </span>
            ) : c.recognised ? (
              <span className="inline-flex items-center gap-1 text-text-primary">
                <SealCheck aria-hidden weight="fill" className="size-4 text-verified" />
                Recognised issuer
              </span>
            ) : null}
            <span>
              · issued {c.issuedLabel}
              {c.expiresLabel ? ` · valid until ${c.expiresLabel}` : ""}
            </span>
          </p>
          {c.line ? <p className="text-caption text-text-secondary">{c.line}</p> : null}
          {c.source === "event" && c.code ? (
            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 pt-0.5">
              <Link
                href={`/verify/${c.code}` as Route}
                className="inline-flex min-h-[24px] items-center font-mono text-body-sm underline underline-offset-4"
                aria-label={`${formatCode(c.code)}: verify ${c.title}`}
              >
                {formatCode(c.code)}
              </Link>
              {isOwner && c.entryId ? <HideCertificateButton entryId={c.entryId} title={c.title} /> : null}
            </div>
          ) : c.verifyUrl ? (
            <a href={c.verifyUrl} target="_blank" rel="noreferrer noopener nofollow" className="inline-flex min-h-[24px] items-center gap-1 text-body-sm underline underline-offset-4">
              Issuer&apos;s verification page
              <ArrowSquareOut aria-hidden className="size-4" />
              <span className="sr-only">{" (opens in a new tab)"}</span>
            </a>
          ) : null}
        </li>
      ))}
    </ul>
  );
}
