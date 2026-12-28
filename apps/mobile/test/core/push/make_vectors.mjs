// Writes push_vectors.json: pushes encrypted by notify's own code to a phone key made up for the test. Run it from the
// repository root when services/notify/src/domain/webpush.ts changes: node apps/mobile/test/core/push/make_vectors.mjs
import { writeFileSync } from "node:fs";
import { b64urlEncode, encryptPayload } from "../../../../../services/notify/src/domain/webpush.ts";

const pair = await crypto.subtle.generateKey({ name: "ECDH", namedCurve: "P-256" }, true, ["deriveBits"]);
const point = b64urlEncode(new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey)));
const { d } = await crypto.subtle.exportKey("jwk", pair.privateKey);
const shared = b64urlEncode(crypto.getRandomValues(new Uint8Array(16)));

const messages = [
  { title: "Ayesha Khan", body: "Are we still on for 4?", url: "/chat/00000000-0000-4000-8000-0000000000c1", tag: "thread:00000000-0000-4000-8000-0000000000c1" },
  { title: "Your event starts in an hour", body: "Ideathon 2026 · Main Hall", url: "/events/00000000-0000-4000-8000-0000000000e1", tag: "event00000000000040008000" },
  { title: "نیا پیغام", body: "کل ملتے ہیں 🎉", url: "/chat/00000000-0000-4000-8000-0000000000c2", tag: "thread:00000000-0000-4000-8000-0000000000c2" },
];
const pushes = [];
for (const message of messages) {
  const body = await encryptPayload({ endpoint: "", p256dh: point, auth: shared }, new TextEncoder().encode(JSON.stringify(message)));
  pushes.push({ message, body: b64urlEncode(body) });
}
writeFileSync(new URL("./push_vectors.json", import.meta.url), `${JSON.stringify({ phone: { d, point, shared }, pushes }, null, 2)}\n`);
