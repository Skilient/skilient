import "server-only";

import type { CredentialStatus } from "@/lib/credentials/constants";
import { dayLabel } from "@/lib/format/time";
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
  title: string;
  issuer: string;
  issuedLabel: string;
  expiresLabel: string | null;
  recognised: boolean;
  verifyUrl: string | null;
}

export async function getProfileCredentials(userId: string): Promise<ProfileCredential[]> {
  const r = await (await work()).credentialsFor({ userId });
  return r.credentials.map((c) => ({
    id: c.id,
    title: c.title,
    issuer: c.issuer,
    issuedLabel: dayLabel(c.issuedOn),
    expiresLabel: c.expiresOn ? dayLabel(c.expiresOn) : null,
    recognised: c.recognised,
    verifyUrl: c.verifyUrl || null,
  }));
}
