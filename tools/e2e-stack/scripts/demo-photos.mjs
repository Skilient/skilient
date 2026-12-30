// Finds candidate photos for the demo world's picture slots (src/demo/photos.json), from free stock only:
//   node tools/e2e-stack/scripts/demo-photos.mjs search <work dir>          Unsplash; UNSPLASH_KEY_FILE holds the free key
//   node tools/e2e-stack/scripts/demo-photos.mjs sheets <work dir>          numbered contact sheets to choose from
//   node tools/e2e-stack/scripts/demo-photos.mjs write <work dir>           photos.json from the choices in picks.json
// Search results are kept in the work dir, so a second run only asks for what is missing.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { join } from "node:path";
import { QUERIES, FACES, OTHERS, PAGES } from "./demo-photo-queries.mjs";

const [, , command, dir] = process.argv;
const sharp = createRequire(new URL("../../../apps/web/package.json", import.meta.url))("sharp");
const keyFile = process.env.UNSPLASH_KEY_FILE ?? "";
const key = keyFile && existsSync(keyFile) ? readFileSync(keyFile, "utf8").trim() : "";
const source = "unsplash";
mkdirSync(join(dir, source), { recursive: true });
const slug = (q) => q.replace(/[^a-z0-9]+/gi, "-");

async function search(query, page, portrait) {
  const file = join(dir, source, `${slug(query)}-${page}.json`);
  if (existsSync(file)) return JSON.parse(readFileSync(file, "utf8"));
  if (!key) throw new Error("set UNSPLASH_KEY_FILE to a file holding a free Unsplash access key");
  const url = `https://api.unsplash.com/search/photos?${new URLSearchParams({ query, per_page: "30", page, content_filter: "high", orientation: portrait ? "squarish" : "landscape" })}`;
  const r = await fetch(url, { headers: { authorization: `Client-ID ${key}`, "accept-version": "v1" }, signal: AbortSignal.timeout(20_000) });
  if (r.status === 403) throw new Error("this hour's searches are used up: run it again in an hour, what was found is kept");
  if (!r.ok) throw new Error(`Unsplash answered ${r.status}`);
  const d = await r.json();
  const found = d.results.filter((p) => !p.premium && !p.plus).map((p) => ({ url: p.urls.raw.split("?")[0], thumb: `${p.urls.raw.split("?")[0]}?w=240&h=240&fit=crop&crop=faces&fm=jpg&q=60`, page: p.links.html, by: p.user.name }));
  writeFileSync(file, JSON.stringify(found));
  return found;
}

if (command === "search") {
  if (process.argv[4] !== "scenes") for (const f of ["f", "m"]) for (const q of FACES[f]) for (let p = 1; p <= PAGES; p++) console.log(`${f} ${q} ${p}`, (await search(q, p, true)).length);
  for (const q of new Set([...Object.values(QUERIES), ...OTHERS])) console.log(q, (await search(q, 1, false)).length);
}

const load = (q, p = 1) => {
  const file = join(dir, source, `${slug(q)}-${p}.json`);
  return existsSync(file) ? JSON.parse(readFileSync(file, "utf8")) : [];
};
const facesOf = (g) => {
  const seen = new Set();
  return FACES[g].flatMap((q) => [1, 2].flatMap((p) => load(q, p))).filter((p) => !seen.has(p.url) && seen.add(p.url));
};

if (command === "sheets") {
  const sheet = async (name, cells, cols, w, h) => {
    const tiles = [];
    let at = 0;
    await Promise.all(Array.from({ length: 12 }, async () => {
      while (at < cells.length) {
        const i = at++;
        const r = await fetch(cells[i].photo.thumb, { signal: AbortSignal.timeout(20_000) }).catch(() => null);
        if (!r?.ok) continue;
        const label = Buffer.from(`<svg width="${w}" height="16"><rect width="${w}" height="16" fill="#000"/><text x="3" y="12" font-size="11" font-family="sans-serif" fill="#fff">${cells[i].label.replace(/&/g, "+")}</text></svg>`);
        try {
          const img = await sharp(Buffer.from(await r.arrayBuffer())).resize(w, h, { fit: "cover", position: "attention" }).composite([{ input: label, left: 0, top: 0 }]).toBuffer();
          tiles.push({ input: img, left: (i % cols) * w, top: Math.floor(i / cols) * h });
        } catch {
          // not an image sharp reads
        }
      }
    }));
    await sharp({ create: { width: cols * w, height: Math.ceil(cells.length / cols) * h, channels: 3, background: "#fff" } }).composite(tiles).jpeg({ quality: 78 }).toFile(join(dir, `${name}.jpg`));
    console.log(name, cells.length);
  };
  const only = process.argv[4] ?? "";
  if (!only || only === "faces") for (const g of ["f", "m"]) {
    const all = facesOf(g);
    for (let i = 0; i * 120 < all.length; i++) await sheet(`faces-${g}-${i}`, all.slice(i * 120, (i + 1) * 120).map((photo, n) => ({ photo, label: String(i * 120 + n) })), 15, 100, 116);
  }
  if (!only || only === "scenes") {
    const cells = [...new Set([...Object.values(QUERIES), ...OTHERS])].flatMap((q) => load(q).slice(0, 14).concat(Array(14).fill(null)).slice(0, 14).map((photo, n) => ({ photo: photo ?? { thumb: "http://127.0.0.1:1/" }, label: n === 0 ? `0 ${q}` : String(n) })));
    for (let i = 0; i * 98 < cells.length; i++) await sheet(`scenes-${i}`, cells.slice(i * 98, (i + 1) * 98), 14, 140, 100);
  }
}

// picks.json: slots {name: [search, first choice, second choice?]}, faces {f, m: numbers on the sheets, in the order
// people are made}, safe [searches whose every photo has nobody in it], some {search: the numbers that don't}.
if (command === "write") {
  const picks = JSON.parse(readFileSync(join(dir, "picks.json"), "utf8"));
  const keep = ({ url, page, by }) => ({ url, page, by });
  const scenes = Object.fromEntries(Object.entries(picks.slots).map(([slot, [query, ...numbers]]) => [slot, numbers.map((n) => keep(load(query)[n]))]));
  const faces = Object.fromEntries(["f", "m"].map((g) => [g, picks.faces[g].map((n) => keep(facesOf(g)[n]))]));
  const piles = [...picks.safe.map((q) => load(q)), ...Object.entries(picks.some).map(([q, numbers]) => numbers.map((n) => load(q)[n]))].map((pile) => pile.filter(Boolean));
  // One from each search in turn, so people side by side don't all have mountains.
  const others = [];
  const seen = new Set();
  for (let i = 0; i < 30; i++) for (const pile of piles) if (pile[i] && !seen.has(pile[i].url) && seen.add(pile[i].url)) others.push(keep(pile[i]));
  writeFileSync(new URL("../src/demo/photos.json", import.meta.url), JSON.stringify({ scenes, faces, others }, null, 1) + "\n");
  console.log("scenes", Object.keys(scenes).length, "faces", faces.f.length, faces.m.length, "others", others.length);
}
