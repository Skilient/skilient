import { Code } from "@connectrpc/connect";
import { fail, type ActionError } from "@/lib/actions/result";
import { REFUSAL_WORDING } from "./refusal-wording";
import { ServiceError, toServiceError } from "./transport";

/**
 * A service's refusal as the ActionResult web has always returned (lib/actions/result.ts): the same codes
 * (so forms, toasts and the upgrade sheet behave as before: `payment_required` opens it) and today's wording,
 * which each service keeps beside its reason codes (services/<name>/src/refusals.ts, copied into
 * refusal-wording.ts). Web adds no rule here: it only translates.
 */

/** The old stack's SQLSTATEs, as lib/actions/rpc.ts mapped them. */
const BY_SQLSTATE: Record<string, string> = {
  "42501": "forbidden",
  P0002: "not_found",
  "23505": "duplicate",
  "23514": "limit",
  "55000": "not_now",
  "22023": "invalid_input",
  "54000": "rate_limited",
  PT402: "payment_required",
};

/** Where a service sent no SQLSTATE (a reason added in the port), the Connect code decides. */
const BY_CONNECT_CODE: Partial<Record<Code, string>> = {
  [Code.InvalidArgument]: "invalid_input",
  [Code.Unauthenticated]: "no_session",
  [Code.PermissionDenied]: "forbidden",
  [Code.NotFound]: "not_found",
  [Code.AlreadyExists]: "duplicate",
  [Code.FailedPrecondition]: "not_now",
  [Code.ResourceExhausted]: "rate_limited",
};

export const UNAVAILABLE_MESSAGE = "Something went wrong on our side. Try again.";
const RATE_LIMITED_MESSAGE = "You're doing that too often. Try again later.";
export const NO_SESSION_MESSAGE = "Your session expired. Sign in again to continue.";

export function sentence(message: string): string {
  const text = message.trim();
  return text ? `${text[0]!.toUpperCase()}${text.slice(1)}${/[.!?]$/.test(text) ? "" : "."}` : "That didn't work.";
}

/** Today's wording for a reason, with its values filled in; null when the service has no wording for it. */
export function refusalText(service: string, reason: string, values: readonly (string | number)[] = []): string | null {
  const entry = REFUSAL_WORDING[service]?.[reason];
  if (!entry) return null;
  let i = 0;
  return entry[1].replace(/%/g, () => String(values[i++] ?? "%"));
}

export interface Translated {
  code: string;
  message: string;
  /** True for a typed refusal; false for an outage or a bug (log it as an error). */
  refused: boolean;
}

/**
 * The result code and message for a failed call. `wording` overrides the service's text for a reason
 * (where a page has always said something more specific).
 */
export function translate(error: unknown, service = "web", wording: Record<string, string> = {}): Translated {
  const e = error instanceof ServiceError ? error : toServiceError(service, error);
  if (!e.refused) {
    if (e.code === Code.Unauthenticated) return { code: "no_session", message: NO_SESSION_MESSAGE, refused: true };
    return { code: "unavailable", message: UNAVAILABLE_MESSAGE, refused: false };
  }
  const entry = REFUSAL_WORDING[e.service]?.[e.reason];
  const code = (entry && BY_SQLSTATE[entry[2]]) ?? BY_CONNECT_CODE[e.code] ?? "invalid_input";
  if (code === "no_session") return { code, message: NO_SESSION_MESSAGE, refused: true };
  const custom = wording[e.reason];
  if (custom) return { code, message: custom, refused: true };
  if (code === "rate_limited" && !entry) return { code, message: RATE_LIMITED_MESSAGE, refused: true };
  const text = refusalText(e.service, e.reason, e.values) ?? e.reason.replace(/_/g, " ");
  return { code, message: sentence(text), refused: true };
}

/** The ActionError for a failed call; outages carry the request id so a report maps to a log line. */
export function actionError(error: unknown, requestId: string, service = "web", wording: Record<string, string> = {}): ActionError {
  const t = translate(error, service, wording);
  return t.refused ? fail(t.code, t.message) : fail(t.code, t.message, { requestId });
}

/** The refusal reason when `error` is a typed refusal from `service` (any service when omitted), else null. */
export function reasonOf(error: unknown, service?: string): string | null {
  if (!(error instanceof ServiceError) || !error.refused) return null;
  if (service && error.service !== service) return null;
  return error.reason;
}
