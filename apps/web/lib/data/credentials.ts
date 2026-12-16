import "server-only";

import type { CredentialStatus } from "@/lib/credentials/constants";
import { dayLabel } from "@/lib/format/time";
import { recordEntryTitle } from "@/lib/record/constants";
import type { RecordKind } from "@/lib/record/types";
import { credentials as credentialsSvc } from "@/lib/services/credentials";
import { work } from "@/lib/services/work";

/**
 * Credential reads (PRD 5.19). The owner reads their own through MyCredentials; everyone else reads a
 * profile's approved, unexpired credentials through CredentialsFor.
 */

export interface MyCredential {
  id: string;
  title: string;
  issuer: string;
  issuedLabel: string;
  expiresLabel: string | null;
  verifyUrl: string | null;
  fileType: "pdf" | "image";
  status: CredentialStatus;
  recognised: boolean;
  reviewReason: string | null;
  submittedLabel: string;
}

// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getMyCredentials(_userId?: string): Promise<MyCredential[]> {
  const r = await (await work()).myCredentials({});
  return r.credentials.map((c) => ({
    id: c.id,
    title: c.title,
    issuer: c.issuer,
    issuedLabel: dayLabel(c.issuedOn),
    expiresLabel: c.expiresOn ? dayLabel(c.expiresOn) : null,
    verifyUrl: c.verifyUrl || null,
    fileType: c.fileType === "pdf" ? "pdf" : "image",
    status: c.status as CredentialStatus,
    recognised: c.recognised,
    reviewReason: c.reviewReason || null,
    submittedLabel: dayLabel(c.createdAt),
  }));
}

export interface ProfileCredential {
  id: string;
  source: "uploaded" | "event";
  title: string;
  issuer: string;
  issuedLabel: string;
  issuedSort: string;
  expiresLabel: string | null;
  recognised: boolean;
  verifyUrl: string | null;
  /** Signed Record entry fields for verified-host event certificates (December 2026 rework, part 3.3). */
  code: string | null;
  entryId: string | null;
  line: string | null;
}

interface RawEventCert {
  id: string;
  kind: RecordKind;
  title: string;
  issuer_name: string;
  line: string | null;
  occurred_on: string;
  code: string;
}

/**
 * Profile's Credentials section (PRD 5.19 + December 2026 rework, part 3.3; scope section 5.2): merges approved
 * uploaded credentials (`work`) and signed event certificates (`credentials`) in one call each, newest first.
 */
export async function getProfileCredentials(userId: string): Promise<ProfileCredential[]> {
  const [uploadedRes, certRes] = await Promise.all([
    (await work()).credentialsFor({ userId }),
    (await credentialsSvc()).profileCertificates({ userId }).catch(() => ({ json: "[]" })),
  ]);
  const uploaded: ProfileCredential[] = uploadedRes.credentials.map((c) => ({
    id: c.id,
    source: "uploaded",
    title: c.title,
    issuer: c.issuer,
    issuedLabel: dayLabel(c.issuedOn),
    issuedSort: c.issuedOn,
    expiresLabel: c.expiresOn ? dayLabel(c.expiresOn) : null,
    recognised: c.recognised,
    verifyUrl: c.verifyUrl || null,
    code: null,
    entryId: null,
    line: null,
  }));
  const rawCerts = JSON.parse(certRes.json || "[]") as RawEventCert[];
  const eventCerts: ProfileCredential[] = rawCerts.map((e) => ({
    id: `record:${e.id}`,
    source: "event",
    title: recordEntryTitle(e.kind, e.title),
    issuer: e.issuer_name,
    issuedLabel: dayLabel(e.occurred_on),
    issuedSort: e.occurred_on,
    expiresLabel: null,
    recognised: false,
    verifyUrl: null,
    code: e.code,
    entryId: e.id,
    line: e.line ?? null,
  }));
  return [...uploaded, ...eventCerts].sort((a, b) => (a.issuedSort < b.issuedSort ? 1 : a.issuedSort > b.issuedSort ? -1 : a.id.localeCompare(b.id)));
}
