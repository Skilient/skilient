import "server-only";

import { translate } from "@/lib/services/refusals";

/**
 * What a page does with a refused read (W13): "not found" and "not yours" turn into notFound(), the way the
 * SQLSTATEs P0002 and 42501 did. `codes` are ActionResult codes (`not_found`, `forbidden`, ...).
 */
export function isRefusal(error: unknown, ...codes: string[]): boolean {
  const t = translate(error);
  return t.refused && codes.includes(t.code);
}

/** The document a service returns as JSON text, parsed; an empty text is null. */
export function parseJson<T>(text: string): T | null {
  return text ? (JSON.parse(text) as T) : null;
}
