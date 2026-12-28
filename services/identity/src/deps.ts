import type { ClientFactory, Logger } from "@skilient/platform";
import type postgres from "postgres";
import type { PlayIntegrityCheck } from "./domain/play-integrity";
import type { SigningKeys } from "./keys";

/**
 * What every identity handler module receives. Area modules (src/api/<area>.ts) take `ApiDeps` and return
 * their part of the contract; src/api/index.ts joins them.
 */
export interface ApiDeps {
  sql: postgres.Sql;
  keys: SigningKeys;
  logger: Logger;
  mailer: Mailer;
  clients: ClientFactory;
  /** Secret mixed into stored refresh-token hashes (Key Vault `identity-refresh-pepper`). */
  refreshPepper: string;
  /** 32-byte key that encrypts authenticator secrets (Key Vault `identity-totp-key`, base64url). */
  totpKey: Buffer;
  /** Gate flags carried in access tokens (decision Q1); set by the gate module, empty until then. */
  gateFlags: (tx: postgres.TransactionSql, userId: string) => Promise<Record<string, unknown>>;
  /** Google OAuth client (Google sign-in); undefined when not configured. Without the secret only the app's ID-token flow works. */
  google?: { clientId: string; clientSecret?: string; tokenUrl: string; jwksUrl: string; issuer: string };
  /** Cloudflare Turnstile secret; when absent outside production, captcha checks are skipped (as today). */
  turnstileSecret?: string;
  /** Checks the Android app's `pi1:` tokens (Key Vault `identity-play-integrity`); undefined when not configured. */
  playIntegrity?: PlayIntegrityCheck;
}

// ---------------------------------------------------------------------------
// Mail (decision 2026-11-25, Q6): identity sends its own auth emails. Brevo in Azure, Mailpit locally,
// an in-memory outbox in tests. Codes and links never go into the event log or the logs.
// ---------------------------------------------------------------------------
export interface Email {
  to: string;
  subject: string;
  text: string;
  html?: string;
  /** What kind of auth email, for tests and metrics (never the code itself). */
  kind: "signup_code" | "signin_code" | "address_code" | "password_reset" | "new_device" | "sign_in_alert" | "mfa_reset" | "backup_code_used";
}

export interface Mailer {
  send(email: Email): Promise<void>;
}

/** Tests read what identity "sent" here. */
export const memoryOutbox: Email[] = [];
export const memoryMailer: Mailer = {
  async send(email) {
    memoryOutbox.push(email);
  },
};

const FROM = { email: "security@skilient.com", name: "Skilient" };

/** Sends auth emails through Azure Communication Services Email using the container's managed identity. */
export function acsMailer(endpoint: string, env: NodeJS.ProcessEnv = process.env, doFetch: typeof fetch = fetch): Mailer {
  let cached: { value: string; until: number } | undefined;
  async function token(): Promise<string> {
    if (cached && cached.until > Date.now()) return cached.value;
    const idEndpoint = env["IDENTITY_ENDPOINT"];
    const idHeader = env["IDENTITY_HEADER"];
    if (!idEndpoint || !idHeader) throw new Error("acs_no_managed_identity");
    const url = new URL(idEndpoint);
    url.searchParams.set("resource", "https://communication.azure.com");
    url.searchParams.set("api-version", "2019-08-01");
    if (env["AZURE_CLIENT_ID"]) url.searchParams.set("client_id", env["AZURE_CLIENT_ID"]);
    const res = await doFetch(url, { headers: { "x-identity-header": idHeader } });
    if (!res.ok) throw new Error(`acs_token_${res.status}`);
    const b = (await res.json()) as { access_token: string; expires_on: string | number };
    cached = { value: b.access_token, until: Number(b.expires_on) * 1000 - 60_000 };
    return cached.value;
  }
  const base = endpoint.replace(/\/$/, "");
  return {
    async send(email) {
      const res = await doFetch(`${base}/emails:send?api-version=2023-03-31`, {
        method: "POST",
        headers: {
          authorization: `Bearer ${await token()}`,
          "content-type": "application/json",
        },
        body: JSON.stringify({
          senderAddress: FROM.email,
          recipients: { to: [{ address: email.to }] },
          content: {
            subject: email.subject,
            plainText: email.text,
            ...(email.html ? { html: email.html } : {}),
          },
          replyTo: [{ address: FROM.email, displayName: FROM.name }],
        }),
        signal: AbortSignal.timeout(10_000),
      });
      if (res.status !== 200 && res.status !== 202) throw new Error(`acs_${res.status}`);
    },
  };
}

export function brevoMailer(apiKey: string, doFetch: typeof fetch = fetch): Mailer {
  return {
    async send(email) {
      const res = await doFetch("https://api.brevo.com/v3/smtp/email", {
        method: "POST",
        headers: { "api-key": apiKey, "content-type": "application/json", accept: "application/json" },
        body: JSON.stringify({ sender: FROM, to: [{ email: email.to }], subject: email.subject, textContent: email.text, htmlContent: email.html ?? undefined }),
      });
      if (!res.ok) throw new Error(`brevo_${res.status}`);
    },
  };
}

/** Local development: Mailpit's HTTP send API (the local Supabase stack runs one on 54324). */
export function mailpitMailer(baseUrl: string, doFetch: typeof fetch = fetch): Mailer {
  return {
    async send(email) {
      const res = await doFetch(`${baseUrl}/api/v1/send`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ From: { Email: FROM.email, Name: FROM.name }, To: [{ Email: email.to }], Subject: email.subject, Text: email.text, HTML: email.html ?? "" }),
      });
      if (!res.ok) throw new Error(`mailpit_${res.status}`);
    },
  };
}
