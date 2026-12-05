import "server-only";

/**
 * Cloudflare Turnstile public site key for browser widgets (PRD 10).
 * Server-side token verification happens in the owning services (identity, people, market; W13 Q3)
 * using Key Vault `turnstile-secret-key`, so web never holds the Turnstile secret.
 */
export function turnstileSiteKey(): string | null {
  return process.env.TURNSTILE_SITE_KEY || process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY || null;
}
