import "server-only";

import sharp from "sharp";

const MAX_BYTES = 10 * 1024 * 1024;
const TIMEOUT_MS = 3000;

/**
 * Reads one of Skilient's own public images on the server (a URL from `publicImageUrl`, so only the media host).
 * Null on any failure: callers fall back to a plain tile.
 */
async function fetchOwnImage(url: string | null): Promise<Buffer | null> {
  const base = (process.env.NEXT_PUBLIC_MEDIA_URL ?? "").replace(/\/$/, "");
  if (!url || !base || !url.startsWith(`${base}/`)) return null;
  try {
    const res = await fetch(url, { signal: AbortSignal.timeout(TIMEOUT_MS), cache: "no-store" });
    if (!res.ok) return null;
    const bytes = Buffer.from(await res.arrayBuffer());
    return bytes.length > MAX_BYTES ? null : bytes;
  } catch {
    return null;
  }
}

/**
 * A 24 px wide copy of an image as a data URL, for a teaser's blurred tile (scope 10): the browser never gets the
 * image's own URL, and 24 px is too small to show what it was.
 */
export async function blurDataUrl(url: string | null): Promise<string | null> {
  const bytes = await fetchOwnImage(url);
  if (!bytes) return null;
  try {
    const tiny = await sharp(bytes).resize({ width: 24 }).webp({ quality: 40 }).toBuffer();
    return `data:image/webp;base64,${tiny.toString("base64")}`;
  } catch {
    return null;
  }
}

/** A JPEG copy of an image, fitted inside `width` × `height`, as a data URL (Open Graph cards: Satori reads JPEG). */
export async function jpegDataUrl(url: string | null, width: number, height: number): Promise<string | null> {
  const bytes = await fetchOwnImage(url);
  if (!bytes) return null;
  try {
    const jpeg = await sharp(bytes).resize({ width, height, fit: "cover" }).jpeg({ quality: 80 }).toBuffer();
    return `data:image/jpeg;base64,${jpeg.toString("base64")}`;
  } catch {
    return null;
  }
}
