import { refuse } from "./errors";

/**
 * Cloudflare Turnstile server-side verification (PRD 10; W13 Q3), shared by identity (sign-in/sign-up),
 * people (request a university) and market (talk to us / sales leads).
 * Without a secret the check is skipped outside production; in production (`SKILIENT_ENV=production`) a
 * missing secret refuses. Services never see raw client IPs, so the token alone is verified.
 */
export async function requireCaptcha(
  secret: string | undefined,
  token: string,
  ipHash: string | null = null,
  doFetch: typeof fetch = fetch,
): Promise<void> {
  if (!secret) {
    if (process.env["SKILIENT_ENV"] === "production") throw refuse("unavailable", "captcha_unavailable");
    return;
  }
  if (!token) throw refuse("precondition", "captcha_required");
  const body = new URLSearchParams({ secret, response: token });
  void ipHash;
  const res = await doFetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
    method: "POST",
    body,
    signal: AbortSignal.timeout(3000),
  }).catch(() => null);
  if (!res?.ok) throw refuse("unavailable", "captcha_unavailable");
  const result = (await res.json()) as { success?: boolean };
  if (!result.success) throw refuse("precondition", "captcha_invalid");
}
