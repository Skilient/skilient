import { createCipheriv, createDecipheriv, createHmac, randomBytes } from "node:crypto";

/**
 * Webhook deliveries (PRD 5.20), ported from _shared/webhooks/worker.ts: HMAC-SHA256 over `<timestamp>.<body>`,
 *
 *   X-Skilient-Signature: t=<unix seconds>,v1=<hex>
 *
 * The receiver rebuilds the HMAC from its secret and rejects a timestamp older than five minutes. Failures back off
 * 1 minute, 5 minutes, 30 minutes, 2 hours and 12 hours, then stop; 30 failures in a row turn the webhook off.
 */
export function signWebhook(secret: string, body: string, timestamp: number): string {
  return `t=${timestamp},v1=${createHmac("sha256", secret).update(`${timestamp}.${body}`).digest("hex")}`;
}

export const DELAYS_SECONDS = [60, 300, 1800, 7200, 43_200] as const;
export const OFF_AFTER = 30;

/** A new signing secret, shown once to the admin who made the webhook. */
export const newSecret = () => `whsec_${randomBytes(32).toString("hex")}`;

/**
 * The stack kept the secret in its table; here it is sealed at rest with AES-256-GCM under the Key Vault secret
 * `market-webhook-key` (32 bytes, base64url), the webhook id bound as additional data (as work seals GitHub tokens).
 * Layout: version byte, 12-byte nonce, 16-byte tag, ciphertext.
 */
export function sealSecret(key: Buffer, secret: string, webhookId: string): Buffer {
  if (key.length !== 32) throw new Error("webhook key must be 32 bytes");
  const iv = randomBytes(12);
  const c = createCipheriv("aes-256-gcm", key, iv);
  c.setAAD(Buffer.from(webhookId, "utf8"));
  const body = Buffer.concat([c.update(secret, "utf8"), c.final()]);
  return Buffer.concat([Buffer.from([1]), iv, c.getAuthTag(), body]);
}

export function openSecret(key: Buffer, blob: Uint8Array, webhookId: string): string {
  const b = Buffer.from(blob);
  if (b.length < 30 || b[0] !== 1) throw new Error("webhook secret: unknown format");
  const d = createDecipheriv("aes-256-gcm", key, b.subarray(1, 13));
  d.setAAD(Buffer.from(webhookId, "utf8"));
  d.setAuthTag(b.subarray(13, 29));
  return Buffer.concat([d.update(b.subarray(29)), d.final()]).toString("utf8");
}

/** A Key Vault value of 32 bytes in base64url (or base64). */
export function keyFrom(value: string): Buffer {
  const k = Buffer.from(value.trim(), "base64url");
  if (k.length !== 32) throw new Error("key must be 32 bytes, base64url");
  return k;
}
