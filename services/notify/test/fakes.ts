import { generateKeyPairSync, verify } from "node:crypto";
import { expect } from "vitest";
import { fcmSender, parseFcmSecret, type FcmSender } from "../src/domain/fcm";
import { b64urlDecode, b64urlEncode, decryptPayload, type VapidKeys } from "../src/domain/webpush";

type CryptoKey = import("node:crypto").webcrypto.CryptoKey;
type CryptoKeyPair = import("node:crypto").webcrypto.CryptoKeyPair;

/**
 * Test doubles for notify's outside services. Two are ported from apps/web's notify-worker and notify-push tests: a
 * push service that checks each VAPID signature and decrypts each message with the device's own keys (so what a phone
 * would show is what's asserted), and Azure Communication Services Email answering from a script. The third is Firebase
 * Cloud Messaging, for the app. Keys are made here, per test file; they are passed to the service through
 * TransportOptions.secrets and never written anywhere.
 */
export async function makeVapid(): Promise<{ keys: VapidKeys; verify: CryptoKey; secret: string }> {
  const pair = (await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"])) as CryptoKeyPair;
  const publicKey = b64urlEncode(new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey)));
  const privateKey = (await crypto.subtle.exportKey("jwk", pair.privateKey)).d!;
  const keys = { publicKey, privateKey, subject: "https://www.skilient.test" };
  return { keys, verify: pair.publicKey, secret: JSON.stringify({ public_key: publicKey, private_key: privateKey, subject: keys.subject }) };
}

export interface Device {
  privateKey: CryptoKey;
  raw: Uint8Array;
  auth: Uint8Array;
  p256dh: string;
  authB64: string;
  endpoint: string;
}

export async function makeDevice(tag: string): Promise<Device> {
  const pair = (await crypto.subtle.generateKey({ name: "ECDH", namedCurve: "P-256" }, true, ["deriveBits"])) as CryptoKeyPair;
  const raw = new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey));
  const auth = crypto.getRandomValues(new Uint8Array(16));
  return { privateKey: pair.privateKey, raw, auth, p256dh: b64urlEncode(raw), authB64: b64urlEncode(auth), endpoint: `https://fcm.googleapis.com/fcm/send/notify-test-${tag}` };
}

export interface Delivered {
  url: string;
  headers: Record<string, string>;
  message: { title: string; body: string; url: string; tag?: string };
}

/** A push service for the given devices: answers with the queued statuses (default 201) and opens each message. */
export function fakePushService(vapid: { keys: VapidKeys; verify: CryptoKey }, devices: Device[], statuses: number[] = []) {
  const delivered: Delivered[] = [];
  const impl = (async (input: string | URL | Request, init?: RequestInit) => {
    const target = typeof input === "string" ? input : input.toString();
    const headers = Object.fromEntries(new Headers(init?.headers).entries());
    const status = statuses.shift() ?? 201;
    const [, t, k] = /^vapid t=([^,]+), k=(.+)$/.exec(headers["authorization"] ?? "") ?? [];
    expect(k).toBe(vapid.keys.publicKey);
    const [h, c, sig] = t!.split(".");
    expect(await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, vapid.verify, b64urlDecode(sig!), new TextEncoder().encode(`${h}.${c}`))).toBe(true);
    const device = devices.find((d) => d.endpoint === target);
    if (!device) throw new Error("push to an unknown endpoint");
    const plain = await decryptPayload(new Uint8Array(init?.body as Uint8Array), device.privateKey, device.raw, device.auth);
    delivered.push({ url: target, headers, message: JSON.parse(new TextDecoder().decode(plain)) as Delivered["message"] });
    return new Response(null, { status });
  }) as typeof fetch;
  return { impl, delivered };
}

export interface Phone {
  token: string;
  privateKey: CryptoKey;
  raw: Uint8Array;
  auth: Uint8Array;
  p256dh: string;
  authB64: string;
}

/** The app on a phone: its Firebase token, and the keys only it holds. */
export async function makePhone(tag: string): Promise<Phone> {
  const { privateKey, raw, auth, p256dh, authB64 } = await makeDevice(tag);
  return { token: `fcm-${tag}:APA91b-notify_test`, privateKey, raw, auth, p256dh, authB64 };
}

export interface AppDelivered {
  token: string;
  /** Bytes of the data's names and values: Google takes 4,096. */
  size: number;
  android: { priority: string; ttl: string; collapse_key: string };
  /** What the phone shows, opened with its own keys. */
  message: { title: string; body: string; url: string; tag: string };
}

/** A refusal in FCM's own words. */
export const fcmError = (status: number, errorCode?: string) => ({
  status,
  body: { error: { code: status, details: errorCode ? [{ "@type": "type.googleapis.com/google.firebase.fcm.v1.FcmError", errorCode }] : [] } },
});

/**
 * Firebase Cloud Messaging for the given phones, with a service account made for the run: checks the account's signed
 * request for an access token, then each send's token, project and shape, and opens the payload as the phone would.
 * Answers with the queued refusals first; anything asked of another address fails.
 */
export function fakeFcm(phones: Phone[], answers: { status: number; body?: unknown }[] = []) {
  const account = generateKeyPairSync("rsa", { modulusLength: 2048 });
  const email = "push@skilient-test.iam.gserviceaccount.com";
  const secret = JSON.stringify({
    type: "service_account",
    project_id: "skilient-test",
    private_key_id: "sa1",
    private_key: account.privateKey.export({ type: "pkcs8", format: "pem" }),
    client_email: email,
    client_id: "1",
    token_uri: "https://elsewhere.test/token",
  });
  const delivered: AppDelivered[] = [];
  const tokens: string[] = [];
  const json = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });
  const impl = (async (input: string | URL | Request, init?: RequestInit) => {
    expect(init?.redirect).toBe("error");
    if (String(input) === "https://oauth2.googleapis.com/token") {
      const form = init!.body as URLSearchParams;
      expect(form.get("grant_type")).toBe("urn:ietf:params:oauth:grant-type:jwt-bearer");
      const [h, c, sig] = form.get("assertion")!.split(".");
      expect(verify("RSA-SHA256", Buffer.from(`${h}.${c}`), account.publicKey, Buffer.from(sig!, "base64url"))).toBe(true);
      const open = (part: string) => JSON.parse(Buffer.from(part, "base64url").toString()) as Record<string, unknown>;
      expect(open(h!)).toEqual({ alg: "RS256", typ: "JWT", kid: "sa1" });
      const claims = open(c!);
      expect(claims).toMatchObject({ iss: email, aud: "https://oauth2.googleapis.com/token", scope: "https://www.googleapis.com/auth/firebase.messaging" });
      expect(Number(claims["exp"]) - Number(claims["iat"])).toBe(3600);
      tokens.push(`access-${tokens.length + 1}`);
      return json(200, { access_token: tokens.at(-1), expires_in: 3599, token_type: "Bearer" });
    }
    expect(String(input)).toBe("https://fcm.googleapis.com/v1/projects/skilient-test/messages:send");
    expect(new Headers(init?.headers).get("authorization")).toBe(`Bearer ${tokens.at(-1)}`);
    const { message } = JSON.parse(String(init?.body)) as { message: { token: string; data: Record<string, string>; android: AppDelivered["android"] } };
    expect(Object.keys(message).sort()).toEqual(["android", "data", "token"]);
    expect(Object.keys(message.data).sort()).toEqual(["p", "v"]);
    expect(message.data["v"]).toBe("1");
    expect(message.data["p"]).toMatch(/^[A-Za-z0-9_-]+$/);
    const phone = phones.find((p) => p.token === message.token);
    if (!phone) throw new Error("push to an unknown phone");
    const refusal = answers.shift();
    if (refusal) return json(refusal.status, refusal.body ?? {});
    const plain = await decryptPayload(b64urlDecode(message.data["p"]!), phone.privateKey, phone.raw, phone.auth);
    delivered.push({
      token: message.token,
      size: Buffer.byteLength(Object.entries(message.data).flat().join("")),
      android: message.android,
      message: JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(plain)) as AppDelivered["message"],
    });
    return json(200, { name: `projects/skilient-test/messages/${delivered.length}` });
  }) as typeof fetch;
  const send: FcmSender = fcmSender(parseFcmSecret(secret)!, { fetch: impl });
  return { impl, secret, send, delivered, tokens };
}

export interface Sent {
  to: string;
  subject: string;
  text: string;
  sender: string;
  /** Azure's repeatability-request-id. */
  requestId: string;
}

/** The token the fake expects (the managed identity's, in production). */
export const EMAIL_TOKEN = "test-entra-token";
export const EMAIL_ENDPOINT = "https://skilient-test.communication.azure.com";

/**
 * Azure Communication Services Email: accepts (202 with an operation id) unless a scripted answer is queued; checks the
 * bearer token and the API path; records what was sent. A repeated request id is accepted again without a second send,
 * as Azure's repeatability does.
 */
export function fakeAzureEmail(answers: { status: number; body?: Record<string, unknown>; headers?: Record<string, string> }[] = []) {
  const sent: Sent[] = [];
  const seen = new Set<string>();
  let n = 0;
  const impl = (async (input: string | URL | Request, init?: RequestInit) => {
    expect(String(input)).toBe(`${EMAIL_ENDPOINT}/emails:send?api-version=2023-03-31`);
    const headers = Object.fromEntries(new Headers(init?.headers).entries());
    expect(headers["authorization"]).toBe(`Bearer ${EMAIL_TOKEN}`);
    expect(headers["repeatability-first-sent"]).toMatch(/GMT$/);
    const body = JSON.parse(String(init?.body)) as {
      senderAddress: string;
      recipients: { to: { address: string }[] };
      content: { subject: string; plainText: string };
    };
    const a = answers.shift() ?? { status: 202, body: { id: `op-${++n}`, status: "Running" } };
    const id = headers["repeatability-request-id"]!;
    if (a.status < 300 && !seen.has(id)) {
      seen.add(id);
      sent.push({ to: body.recipients.to[0]!.address, subject: body.content.subject, text: body.content.plainText, sender: body.senderAddress, requestId: id });
    }
    return new Response(JSON.stringify(a.body ?? {}), { status: a.status, headers: { "content-type": "application/json", ...(a.headers ?? {}) } });
  }) as typeof fetch;
  return { impl, sent };
}
