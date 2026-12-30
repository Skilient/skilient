import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import MANIFEST from "./photos.json";

/**
 * The demo world's pictures: photos.json names a free stock photo for each slot (its page, photographer and the
 * address of the file). Nothing is stored in the repository: the seed fetches each one, already cropped and in WebP.
 */
export interface Photo {
  url: string;
  page: string;
  by: string;
}
export interface Manifest {
  scenes: Record<string, Photo[]>;
  faces: { f: Photo[]; m: Photo[] };
  others: Photo[];
}
export const photos = MANIFEST as Manifest;

export interface Image {
  bytes: Uint8Array;
  width: number;
  height: number;
}
export const SIZES = { avatar: [512, 512], cover: [1600, 640], wide: [1600, 900], post: [1440, 1080], logo: [512, 512] } as const;
export type Size = keyof typeof SIZES;

const CACHE = process.env["DEMO_PHOTO_CACHE"] ?? "";

/** The photo at `size`, or null when it can't be had: the world is built without that picture. */
export async function fetchPhoto(photo: Photo | undefined, size: Size): Promise<Image | null> {
  if (!photo) return null;
  const [width, height] = SIZES[size];
  // Pexels crops and converts by itself; any other host's photo goes through a public image proxy that does.
  const pexels = new URL(photo.url).hostname === "images.pexels.com";
  const url = new URL(pexels ? photo.url : "https://images.weserv.nl/");
  const params = pexels ? { auto: "compress", cs: "tinysrgb", fit: "crop", w: width, h: height, fm: "webp", q: 72 } : { url: photo.url, fit: "cover", a: "attention", w: width, h: height, output: "webp", q: 74 };
  for (const [k, v] of Object.entries(params)) url.searchParams.set(k, String(v));
  const file = CACHE ? join(CACHE, `${new URL(photo.url).pathname.replace(/[^a-z0-9]+/gi, "_")}-${size}.webp`) : "";
  if (file && existsSync(file)) return { bytes: new Uint8Array(readFileSync(file)), width, height };
  for (let i = 0; i < 4; i++) {
    try {
      const r = await fetch(url, { signal: AbortSignal.timeout(20_000) });
      if (r.ok && r.headers.get("content-type") === "image/webp") {
        const bytes = new Uint8Array(await r.arrayBuffer());
        if (file) {
          mkdirSync(CACHE, { recursive: true });
          writeFileSync(file, bytes);
        }
        return { bytes, width, height };
      }
      if (r.status === 404) return null;
    } catch {
      // try again
    }
    await new Promise((done) => setTimeout(done, 500 * 2 ** i));
  }
  return null;
}
