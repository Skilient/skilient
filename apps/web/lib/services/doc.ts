import { REFUSAL_WORDING } from "./refusal-wording";
import { ServiceError } from "./transport";

/**
 * Documents and refusals for pages that read a service's `json` reply (the stack's jsonb shape, names filled in
 * by the service). No rule here: web only parses, and turns a typed refusal into notFound() or a redirect.
 */
export function doc<T>(json: string): T {
  return JSON.parse(json || "null") as T;
}

/** The old SQLSTATE of a typed refusal ("P0002" not found, "42501" not yours), or null when it is not one. */
export function refusalState(error: unknown): string | null {
  if (!(error instanceof ServiceError) || !error.refused) return null;
  return REFUSAL_WORDING[error.service]?.[error.reason]?.[2] ?? null;
}

/** True when `err` is a typed refusal whose old SQLSTATE is one of `codes`. */
export function isRefusal(err: unknown, ...codes: string[]): boolean {
  const state = refusalState(err);
  return state !== null && codes.includes(state);
}
