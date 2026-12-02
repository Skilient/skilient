import "server-only";

import { billing } from "@/lib/services/billing";
import { doc, isRefusal } from "@/lib/services/doc";
import type { SubjectKind } from "./constants";
import { PaymentRequiredError } from "./errors";

/**
 * The entitlement registry from the app (PRD 4b.1, 4b.4). Every check runs in billing; the app never decides
 * access. Metered keys are spent by the service that does the paid write, in the same transaction, so a failed
 * write never spends a credit.
 */
export interface Entitlements {
  subject_type: SubjectKind;
  subject_id: string;
  values: Record<string, unknown>;
  quotas: Record<string, { limit: number; used: number; extras: number; remaining: number; period_start: string } | null>;
}

/** The caller's entitlements, for showing or hiding controls only. */
export async function getEntitlements(subject: SubjectKind = "user"): Promise<Entitlements | null> {
  try {
    return doc<Entitlements>((await (await billing()).myEntitlements({ subject })).json);
  } catch {
    return null;
  }
}

/** Throws PaymentRequiredError unless the caller's subject holds the key (or has some of a metered key left). */
export async function requireEntitlement(key: string): Promise<void> {
  try {
    await (await billing()).requireEntitlement({ key });
  } catch (error) {
    if (isRefusal(error, "PT402")) throw new PaymentRequiredError(key, "Your plan doesn't include this.");
    throw error;
  }
}
