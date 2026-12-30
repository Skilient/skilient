import type { CallOptions } from "@connectrpc/connect";

/**
 * How long the gateway lets a service take. A preview's services, and the mailbox its sign-in emails wait for, scale to
 * zero and need up to a minute to wake, so there a call waits instead of failing at platform's 2 seconds. It stays under
 * the app's own limit (`previewDeadline` in apps/mobile/lib/core/config/app_env.dart), so the app always gets an answer.
 */
const PREVIEW_MS = 80_000;
/** Identity sends its email before it answers a sign-in: giving up sooner calls a sign-in that worked a failure. */
const SIGN_IN_MS = 10_000;

const inPreview = () => process.env.SKILIENT_ENV === "preview";

export const callPatience = (): CallOptions => (inPreview() ? { timeoutMs: PREVIEW_MS } : {});
export const signInPatience = (): CallOptions => ({ timeoutMs: inPreview() ? PREVIEW_MS : SIGN_IN_MS });

/** The same client, each of whose calls waits this long unless the call says otherwise. */
export function patiently<T extends object>(client: T, wait: CallOptions): T {
  return new Proxy(client, {
    get(target, key) {
      const method: unknown = Reflect.get(target, key);
      if (typeof method !== "function") return method;
      return (message: unknown, options: CallOptions = {}) => method.call(target, message, { ...wait, ...options });
    },
  });
}

/**
 * Wakes a preview's service with a read before a call that must not be cut off: a refresh that identity finishes after
 * web stopped waiting spends the refresh token, and the next one signs the person out.
 */
export async function wake(read: () => Promise<unknown>): Promise<void> {
  if (inPreview()) await read().catch(() => undefined);
}
