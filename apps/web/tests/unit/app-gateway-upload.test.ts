import http from "node:http";
import type { AddressInfo } from "node:net";
import { Code } from "@connectrpc/connect";
import sharp from "sharp";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import { GET as links } from "@/app/.well-known/assetlinks.json/route";
import { GET as config } from "@/app/api/app/config/route";
import { POST as upload } from "@/app/api/app/upload/route";
import { refusal, startWorld, type World } from "./app-gateway-support";

let world: World;
let storage: http.Server;
let storageUrl = "";
const stored: { path: string; headers: http.IncomingHttpHeaders; bytes: Buffer }[] = [];
let photo: Buffer;

beforeAll(async () => {
  world = await startWorld();
  storage = http.createServer((req, res) => {
    const chunks: Buffer[] = [];
    req.on("data", (c: Buffer) => chunks.push(c));
    req.on("end", () => {
      stored.push({ path: req.url ?? "", headers: req.headers, bytes: Buffer.concat(chunks) });
      res.writeHead(req.url === "/full" ? 507 : 201).end();
    });
  });
  await new Promise<void>((resolve) => storage.listen(0, "127.0.0.1", resolve));
  storageUrl = `http://127.0.0.1:${(storage.address() as AddressInfo).port}`;
  photo = await sharp({ create: { width: 2400, height: 1600, channels: 3, background: "#c03910" } })
    .withExif({ IFD0: { Copyright: "private" }, IFD3: { GPSLatitude: "33/1 41/1 0/1" } })
    .jpeg()
    .toBuffer();
});
afterAll(async () => {
  await world.close();
  await new Promise<void>((resolve) => storage.close(() => resolve()));
});
beforeEach(() => {
  world.reset();
  stored.length = 0;
  world.fakes["MediaService/CreateUpload"] = () => ({ path: "u/1.webp", url: `${storageUrl}/put`, headers: { "x-ms-blob-type": "BlockBlob" } });
});

const THREAD = "0190a000-0000-7000-8000-0000000000bb";

async function send(query: string, body: Buffer, options: { claims?: Parameters<World["token"]>[0]; type?: string; headers?: Record<string, string> } = {}) {
  const response = await upload(
    new Request(`https://pr-1.skilient.com/api/app/upload?${query}`, {
      method: "POST",
      headers: { authorization: `Bearer ${await world.token(options.claims)}`, "content-type": options.type ?? "image/jpeg", ...options.headers },
      body: new Uint8Array(body),
    }),
  );
  const json = (await response.json()) as Record<string, unknown>;
  return { status: response.status, json, error: json.error as { service: string; reason: string; values: unknown[] } | undefined };
}

describe("POST /api/app/upload", () => {
  it("re-encodes a post's image to WebP without its location, and stores it with the app's token", async () => {
    const reply = await send("kind=post", photo, { headers: { "idempotency-key": "7b1d3c9e-0f0a-4a55-8c3e-5a2f6d7e8f90" } });
    expect(reply).toMatchObject({ status: 200, json: { path: "u/1.webp", width: 2000, height: 1333 } });
    const [call] = world.callsTo("MediaService/CreateUpload");
    expect(call!.message).toMatchObject({ bucket: "post-media", mime: "image/webp", folder: "", bytes: BigInt(stored[0]!.bytes.byteLength) });
    expect(call!.headers.get("authorization")).toMatch(/^Bearer /);
    // Media refuses to repeat a link, so a retried upload needs a key of its own.
    expect(call!.headers.get("idempotency-key")).not.toBe("7b1d3c9e-0f0a-4a55-8c3e-5a2f6d7e8f90");
    expect(stored[0]!.headers).toMatchObject({ "content-type": "image/webp", "x-ms-blob-type": "BlockBlob" });
    const meta = await sharp(stored[0]!.bytes).metadata();
    expect([meta.format, meta.exif]).toEqual(["webp", undefined]);
  });

  it("puts a chat image in the thread's folder, and needs the thread", async () => {
    expect((await send(`kind=chat&thread=${THREAD}`, photo)).status).toBe(200);
    expect(world.callsTo("MediaService/CreateUpload")[0]!.message).toMatchObject({ bucket: "chat-media", folder: THREAD });
    expect((await send("kind=chat", photo)).error).toMatchObject({ service: "app", reason: "invalid_input", values: ["thread"] });
    expect((await send("kind=toString", photo)).error).toMatchObject({ reason: "invalid_input", values: ["kind"] });
  });

  it("takes a profile photo while onboarding, but not a post's image", async () => {
    const claims = { gate: { onboarding_complete: false, onboarding_step: 2 } };
    expect(await send("kind=avatar", photo, { claims })).toMatchObject({ status: 200, json: { width: 512, height: 512 } });
    expect(await send("kind=post", photo, { claims })).toMatchObject({ status: 412, error: { reason: "gate", values: ["onboarding:profile"] } });
    expect(await send("kind=avatar", photo, { claims: { gate: { agreement_accepted: false } } })).toMatchObject({ status: 412, error: { values: ["agreement"] } });
    expect(await send("kind=avatar", photo, { claims: { gate: { role: "recruiter" } } })).toMatchObject({ status: 403, error: { reason: "use_website" } });
    expect(await send("kind=avatar", photo, { claims: { expired: true } })).toMatchObject({ status: 401, error: { reason: "token_invalid" } });
  });

  it("refuses what isn't an image, by its type and by its bytes, and what is too large", async () => {
    expect(await send("kind=post", photo, { type: "image/gif" })).toMatchObject({ status: 400, error: { service: "app", reason: "not_an_image" } });
    expect(await send("kind=post", Buffer.from("<svg/>"))).toMatchObject({ status: 400, error: { reason: "not_an_image" } });
    expect(await send("kind=post", Buffer.alloc(5 * 1024 * 1024 + 1))).toMatchObject({ status: 400, error: { reason: "too_large" } });
    expect(world.calls).toEqual([]);
  });

  it("says when storing failed, and passes a revoked token on so the app refreshes", async () => {
    world.fakes["MediaService/CreateUpload"] = () => ({ path: "u/1.webp", url: `${storageUrl}/full`, headers: {} });
    expect(await send("kind=post", photo)).toMatchObject({ status: 503, error: { service: "app", reason: "upload_failed" } });
    expect(world.logs[0]).toMatchObject({ action: "app.upload", outcome: "error", error_code: "storage_507", kind: "post" });
    world.fakes["MediaService/CreateUpload"] = () => {
      throw refusal(Code.Unauthenticated, "user_token_invalid");
    };
    expect(await send("kind=post", photo)).toMatchObject({ status: 401, error: { service: "media", reason: "user_token_invalid" } });
  });
});

describe("GET /api/app/config", () => {
  it("needs no token, is cached for a minute and asks for the portals once", async () => {
    Object.assign(process.env, { NEXT_PUBLIC_REALTIME_URL: "https://pr-1-rt.skilient.com", NEXT_PUBLIC_MEDIA_URL: "https://media.example", APP_MIN_BUILD_ANDROID: "7" });
    world.fakes["MarketService/PortalsState"] = () => ({ recruiter: true, university: false });
    const read = () => config(new Request("https://pr-1.skilient.com/api/app/config"));
    const response = await read();
    expect(response.headers.get("cache-control")).toBe("public, max-age=60");
    expect(await response.json()).toEqual({ realtime_url: "https://pr-1-rt.skilient.com", media_url: "https://media.example", min_build: 7, portals: { recruiter: true, university: false } });
    process.env.APP_MIN_BUILD_ANDROID = "seven";
    expect(((await (await read()).json()) as { min_build: number }).min_build).toBe(0);
    expect(world.callsTo("MarketService/PortalsState")).toHaveLength(1);
  });
});

describe("GET /.well-known/assetlinks.json", () => {
  const read = async () => (await links(new Request("https://pr-1.skilient.com/.well-known/assetlinks.json"))).json();

  it("is an empty list until the fingerprints are set", async () => {
    delete process.env.APP_LINK_FINGERPRINTS;
    expect(await read()).toEqual([]);
  });

  it("lists each package with its own keys, and ignores anything malformed", async () => {
    const [a, b] = [Array(32).fill("AB").join(":"), Array(32).fill("0F").join(":")];
    process.env.APP_LINK_FINGERPRINTS = `com.skilient.app.preview=${a}, com.skilient.app=${b.toLowerCase()},com.skilient.app=short,com.evil.app=${a}`;
    expect(await read()).toEqual(
      [["com.skilient.app.preview", a], ["com.skilient.app", b]].map(([name, key]) => ({
        relation: ["delegate_permission/common.handle_all_urls"],
        target: { namespace: "android_app", package_name: name, sha256_cert_fingerprints: [key] },
      })),
    );
    delete process.env.APP_LINK_FINGERPRINTS;
  });
});
