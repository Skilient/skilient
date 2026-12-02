/**
 * Security headers (PRD 10, Web application). Static headers ship from next.config.ts;
 * the nonce-based Content-Security-Policy is set per request in proxy.ts.
 */
export const securityHeaders: { key: string; value: string }[] = [
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains; preload" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
  { key: "X-Content-Type-Options", value: "nosniff" },
];

/**
 * The door scanner (PRD 5.31) reads tickets with the camera, on that one page only; every other page
 * keeps the camera, microphone and location off.
 */
export const CHECK_IN_SOURCE = "/events/:id/check-in";
export const checkInHeaders: { key: string; value: string }[] = securityHeaders.map((h) =>
  h.key === "Permissions-Policy" ? { key: h.key, value: "camera=(self), microphone=(), geolocation=()" } : h,
);

/**
 * The PWA service worker (PRD 5.34) at /sw.js: never served from the HTTP cache, so an update reaches
 * every device on its next visit; its scope is the whole app.
 */
export const serviceWorkerHeaders: { key: string; value: string }[] = [
  { key: "Cache-Control", value: "no-cache, no-store, must-revalidate" },
  { key: "Service-Worker-Allowed", value: "/" },
  { key: "Content-Type", value: "application/javascript; charset=utf-8" },
];

/** Request header carrying the per-request CSP nonce from proxy.ts to the render. */
export const NONCE_HEADER = "x-nonce";

export const TURNSTILE_ORIGIN = "https://challenges.cloudflare.com";
const GOOGLE_ACCOUNTS_ORIGIN = "https://accounts.google.com";
const GITHUB_ORIGIN = "https://github.com";

export interface CspOptions {
  nonce: string;
  /** The realtime service's public address (NEXT_PUBLIC_REALTIME_URL): the tab's one WebSocket. */
  realtimeUrl?: string;
  /** Public files (NEXT_PUBLIC_MEDIA_URL): Blob Storage's public containers behind Cloudflare. */
  mediaUrl?: string;
  sentryDsn?: string;
  dev?: boolean;
  /** Same-origin path for violation reports (report-uri, and report-to via the Reporting-Endpoints header). */
  reportPath?: string;
}

/** Reporting-Endpoints header naming the `report-to` group in the CSP. */
export function reportingEndpoints(reportPath: string, group = "csp"): string {
  return `${group}="${reportPath}"`;
}

function originOf(url: string | undefined): string | null {
  if (!url) return null;
  try {
    return new URL(url).origin;
  } catch {
    return null;
  }
}

/**
 * Nonce-based CSP: scripts only from this origin with the per-request nonce (plus what
 * they load, via 'strict-dynamic'), Turnstile's frame, the realtime socket, public files and
 * Sentry. Styles allow inline attributes, which Radix and motion set.
 */
export function buildCsp({ nonce, realtimeUrl, mediaUrl, sentryDsn, dev = false, reportPath }: CspOptions): string {
  const realtime = originOf(realtimeUrl);
  const realtimeWs = realtime ? realtime.replace(/^http/, "ws") : null;
  const media = originOf(mediaUrl);
  const sentry = originOf(sentryDsn);
  const https = (realtime ?? media)?.startsWith("https://") ?? false;

  const directives: Record<string, (string | null | false)[]> = {
    "default-src": ["'self'"],
    "script-src": ["'self'", `'nonce-${nonce}'`, "'strict-dynamic'", TURNSTILE_ORIGIN, dev && "'unsafe-eval'"],
    "style-src": ["'self'", "'unsafe-inline'"],
    "img-src": ["'self'", "data:", "blob:", media],
    "font-src": ["'self'"],
    // Uploads go straight to Blob Storage by a short-lived signed link (media's CreateUpload).
    "connect-src": ["'self'", realtimeWs, media, sentry, TURNSTILE_ORIGIN, dev && "ws:"],
    "frame-src": [TURNSTILE_ORIGIN],
    // The PWA service worker (/sw.js) and the web app manifest (PRD 5.34). Push messages arrive
    // through the browser's push service; the page never connects to it, so connect-src is unchanged
    // (only the notify-worker, server side, calls push endpoints).
    "worker-src": ["'self'", "blob:"],
    "manifest-src": ["'self'"],
    "object-src": ["'none'"],
    "base-uri": ["'self'"],
    // Google sign-in without JavaScript posts the form, then redirects to Google;
    // "Connect GitHub" redirects to the GitHub App's install or authorise page.
    "form-action": ["'self'", GOOGLE_ACCOUNTS_ORIGIN, GITHUB_ORIGIN],
    "frame-ancestors": ["'none'"],
  };

  const parts = Object.entries(directives).map(([name, values]) =>
    [name, ...values.filter((v): v is string => typeof v === "string" && v.length > 0)].join(" "),
  );
  // Only when the backend is on https: local stacks run on plain http://127.0.0.1.
  if (https && !dev) parts.push("upgrade-insecure-requests");
  // report-uri for browsers without the Reporting API (Firefox, older Safari); report-to for the rest.
  if (reportPath) parts.push(`report-uri ${reportPath}`, "report-to csp");
  return parts.join("; ");
}

/** 128-bit random nonce, base64. */
export function newNonce(): string {
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return btoa(String.fromCharCode(...bytes));
}
