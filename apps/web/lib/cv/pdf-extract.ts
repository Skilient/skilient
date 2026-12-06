import { normaliseCode } from "@/lib/cv/signing/sign.ts";

export type VerifyPdfTarget =
  | { kind: "code"; code: string }
  | { kind: "transcript"; id: string };

const PDF_MAGIC = [0x25, 0x50, 0x44, 0x46, 0x2d]; // %PDF-
const TRANSCRIPT_RE = /\/verify\/transcript\/([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})/i;
const VERIFY_URL_RE = /\/verify\/([A-Za-z0-9]{5}-?[A-Za-z0-9]{5})(?![A-Za-z0-9])/i;
const FOOTER_CODE_RE = /\bCode\s+([A-Za-z0-9]{5}-[A-Za-z0-9]{5})\b/i;

export function isPdfBuffer(bytes: Uint8Array): boolean {
  if (bytes.length < PDF_MAGIC.length) return false;
  for (let i = 0; i < PDF_MAGIC.length; i++) {
    if (bytes[i] !== PDF_MAGIC[i]) return false;
  }
  return true;
}

/** Extracts a Skilient CV code or Record transcript UUID from decoded PDF text/URIs. */
export function extractVerifyTargetFromText(text: string): VerifyPdfTarget | null {
  const transcript = TRANSCRIPT_RE.exec(text);
  if (transcript?.[1]) return { kind: "transcript", id: transcript[1].toLowerCase() };

  const fromUrl = VERIFY_URL_RE.exec(text);
  if (fromUrl?.[1]) {
    const code = normaliseCode(fromUrl[1]);
    if (code) return { kind: "code", code };
  }

  const fromFooter = FOOTER_CODE_RE.exec(text);
  if (fromFooter?.[1]) {
    const code = normaliseCode(fromFooter[1]);
    if (code) return { kind: "code", code };
  }

  return null;
}

function decodeLatin1(bytes: Uint8Array): string {
  // Chunk to avoid call-stack limits on large buffers.
  const chunks: string[] = [];
  const step = 0x8000;
  for (let i = 0; i < bytes.length; i += step) {
    chunks.push(String.fromCharCode(...bytes.subarray(i, Math.min(i + step, bytes.length))));
  }
  return chunks.join("");
}

async function inflateStream(data: Uint8Array): Promise<string | null> {
  if (typeof DecompressionStream === "undefined") return null;
  try {
    const ds = new DecompressionStream("deflate");
    const writer = ds.writable.getWriter();
    const reader = ds.readable.getReader();
    const chunks: Uint8Array[] = [];
    const writePromise = writer.write(new Uint8Array(data)).then(() => writer.close()).catch(() => undefined);
    try {
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        if (value) chunks.push(value);
      }
    } catch {
      // Some PDF streams include trailing padding after zlib end; keep decoded bytes if any.
    }
    await writePromise;
    if (chunks.length === 0) return null;
    const total = chunks.reduce((sum, c) => sum + c.byteLength, 0);
    const out = new Uint8Array(total);
    let offset = 0;
    for (const c of chunks) {
      out.set(c, offset);
      offset += c.byteLength;
    }
    return decodeLatin1(out);
  } catch {
    return null;
  }
}

/**
 * Inspects a Skilient CV or Record transcript PDF entirely on-device to find its verification
 * target (`/verify/<code>` or `/verify/transcript/<uuid>`). Checks uncompressed PDF bytes
 * (including `/URI` link annotations) first, then FlateDecode streams when available.
 */
export async function extractVerifyTargetFromPdf(buffer: ArrayBuffer): Promise<VerifyPdfTarget | null> {
  const bytes = new Uint8Array(buffer);
  if (!isPdfBuffer(bytes)) return null;

  const raw = decodeLatin1(bytes);
  const direct = extractVerifyTargetFromText(raw);
  if (direct) return direct;

  if (typeof DecompressionStream === "undefined") return null;

  const MAX_STREAMS = 64;
  let pos = 0;
  let checked = 0;
  while (checked < MAX_STREAMS) {
    const start = raw.indexOf("stream", pos);
    if (start < 0) break;
    let bodyStart = start + 6;
    if (raw.charCodeAt(bodyStart) === 0x0d && raw.charCodeAt(bodyStart + 1) === 0x0a) bodyStart += 2;
    else if (raw.charCodeAt(bodyStart) === 0x0a) bodyStart += 1;
    else {
      pos = bodyStart;
      continue;
    }
    const end = raw.indexOf("endstream", bodyStart);
    if (end < 0) break;
    pos = end + 9;
    checked++;

    let bodyEnd = end;
    if (bodyEnd > bodyStart && bytes[bodyEnd - 1] === 0x0a) bodyEnd--;
    if (bodyEnd > bodyStart && bytes[bodyEnd - 1] === 0x0d) bodyEnd--;

    const slice = bytes.subarray(bodyStart, bodyEnd);
    if (slice.length < 4 || slice.length > 2 * 1024 * 1024) continue;
    const text = await inflateStream(slice);
    if (!text) continue;
    const found = extractVerifyTargetFromText(text);
    if (found) return found;
  }

  return null;
}
