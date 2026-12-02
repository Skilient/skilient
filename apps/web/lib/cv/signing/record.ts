/**
 * The Record's signing (PRD 5.30): RecordEntryV1, signed by the cv-sign Edge Function with the
 * CV signing key and the same RFC 8785 canonical JSON. The envelope is
 * {v: 1, type: "record_entry", code, key_id, issued_at, entry}; the signature is Ed25519 over
 * the SHA-256 of its canonical bytes, as for CVs. Codes share the /verify namespace with CVs.
 * Web APIs only: shared by the Edge Function, the verify page and the Node tests.
 */
import { canonicalBytes } from "./canonical.ts";
import { fromBase64Url, isoSeconds, newCode, sha256, toBase64Url, type SignatureCheck } from "./sign.ts";

export interface RecordEnvelope {
  v: 1;
  type: "record_entry";
  code: string;
  key_id: string;
  issued_at: string;
  entry: Record<string, unknown>;
}

/** The envelope a sealed entry was signed as, rebuilt from its columns. */
export function recordEnvelopeOf(row: { code: string; key_id: string; signed_at: string | Date; payload: Record<string, unknown> }): RecordEnvelope {
  return { v: 1, type: "record_entry", code: row.code, key_id: row.key_id, issued_at: isoSeconds(row.signed_at), entry: row.payload };
}

function hex(bytes: Uint8Array): string {
  return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
}

function fromHex(text: string): Uint8Array {
  return Uint8Array.from(text.match(/../g) ?? [], (h) => parseInt(h, 16));
}

export async function recordEnvelopeHash(envelope: RecordEnvelope): Promise<string> {
  return hex(await sha256(canonicalBytes(envelope)));
}

export async function signRecordEnvelope(envelope: RecordEnvelope, privateKeyPkcs8: string): Promise<{ hash: string; signature: string }> {
  const key = await crypto.subtle.importKey(
    "pkcs8",
    Uint8Array.from(atob(privateKeyPkcs8), (c) => c.charCodeAt(0)) as BufferSource,
    { name: "Ed25519" },
    false,
    ["sign"],
  );
  const hash = await recordEnvelopeHash(envelope);
  const signature = new Uint8Array(await crypto.subtle.sign({ name: "Ed25519" }, key, fromHex(hash) as BufferSource));
  return { hash, signature: toBase64Url(signature) };
}

export async function checkRecordEnvelope(envelope: RecordEnvelope, storedHash: string, signature: string, publicKey: string): Promise<SignatureCheck> {
  const hash = await recordEnvelopeHash(envelope);
  if (hash !== storedHash) return "hash_mismatch";
  try {
    const key = await crypto.subtle.importKey("raw", fromBase64Url(publicKey) as BufferSource, { name: "Ed25519" }, false, ["verify"]);
    const ok = await crypto.subtle.verify({ name: "Ed25519" }, key, fromBase64Url(signature) as BufferSource, fromHex(hash) as BufferSource);
    return ok ? "valid" : "bad_signature";
  } catch {
    return "bad_signature";
  }
}

