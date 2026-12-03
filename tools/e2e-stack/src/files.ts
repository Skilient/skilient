import { createHash } from "node:crypto";
import { createServer, type Server } from "node:http";
import { BUCKETS, memoryStore, type MemoryStore } from "@skilient/media";

const BREACHED = ["password", "password123", "password1234", "12345678", "123456789012", "qwerty123456"].map((p) =>
  createHash("sha1").update(p, "utf8").digest("hex").toUpperCase(),
);

/**
 * Media's store for the E2E stack: media's in-memory store (decisions 2026-11-28, W9: no Azurite) served over
 * HTTP, so the browser PUTs uploads to signed links and loads images, as it does from Blob Storage. Links are
 * `http://127.0.0.1:<port>/<bucket>/<path>?op=&exp=&sig=`, checked by the memory store's HMAC; public buckets
 * read without a signature, private ones only with a signed link. Test-only: never part of the image.
 */
export interface FileServer {
  store: MemoryStore;
  url: string;
  close(): Promise<void>;
}

export async function startFileServer(port: number): Promise<FileServer> {
  const inner = memoryStore();
  const base = `http://127.0.0.1:${port}`;
  const toHttp = (memory: string) => memory.replace(/^memory:\/\//, `${base}/`);
  const toMemory = (http: string) => {
    const u = new URL(http);
    const [, bucket, ...rest] = u.pathname.split("/");
    return `memory://${bucket}/${rest.join("/")}${u.search}`;
  };
  const store: MemoryStore = {
    ...inner,
    get files() {
      return inner.files;
    },
    get removed() {
      return inner.removed;
    },
    failNext: 0,
    uploadLink: async (bucket, path, mime, at) => {
      const link = await inner.uploadLink(bucket, path, mime, at);
      return { url: toHttp(link.url), headers: link.headers };
    },
    downloadLink: async (bucket, path, at) => toHttp(await inner.downloadLink(bucket, path, at)),
    publicUrl: (bucket, path) => toHttp(inner.publicUrl(bucket, path)),
    head: (bucket, path) => inner.head(bucket, path),
    put: (bucket, path, mime, data) => inner.put(bucket, path, mime, data),
    remove: (bucket, paths) => inner.remove(bucket, paths),
    upload: (url, bytes, mime) => inner.upload(toMemory(url), bytes, mime),
    read: (url) => inner.read(toMemory(url)),
  };

  const cors = { "access-control-allow-origin": "*", "access-control-allow-methods": "GET, PUT, OPTIONS", "access-control-allow-headers": "content-type, x-ms-blob-type" };
  const server: Server = createServer((req, res) => {
    const url = `${base}${req.url ?? "/"}`;
    if (req.method === "OPTIONS") return void res.writeHead(204, cors).end();
    if (req.method === "PUT") {
      const chunks: Buffer[] = [];
      req.on("data", (c: Buffer) => chunks.push(c));
      req.on("end", () => {
        try {
          store.upload(url, new Uint8Array(Buffer.concat(chunks)), req.headers["content-type"] ?? "application/octet-stream");
          res.writeHead(201, cors).end();
        } catch {
          res.writeHead(403, cors).end();
        }
      });
      return;
    }
    if (req.method === "GET" || req.method === "HEAD") {
      const u = new URL(url);
      const hibp = /^\/_hibp\/range\/([0-9A-F]{5})$/.exec(u.pathname)?.[1];
      if (hibp) {
        const lines = BREACHED.filter((h) => h.startsWith(hibp)).map((h) => `${h.slice(5)}:42`);
        lines.push("0000000000000000000000000000000000A:0", "0000000000000000000000000000000000B:0");
        return void res.writeHead(200, { "content-type": "text/plain" }).end(lines.join("\r\n"));
      }
      const bucket = u.pathname.split("/")[1] ?? "";
      const isPublic = (BUCKETS as Record<string, { public: boolean }>)[bucket]?.public === true;
      if (!u.search && !isPublic) return void res.writeHead(403, cors).end();
      const bytes = store.read(url);
      if (!bytes) return void res.writeHead(404, cors).end();
      const mime = inner.files.get(`${bucket}/${u.pathname.split("/").slice(2).join("/")}`)?.mime ?? "application/octet-stream";
      const extra: Record<string, string> = bucket === "cv-exports" ? { "content-disposition": 'attachment; filename="skilient-cv.pdf"' } : {};
      res.writeHead(200, { ...cors, ...extra, "content-type": mime, "cache-control": "no-store" });
      return void res.end(req.method === "HEAD" ? undefined : Buffer.from(bytes));
    }
    res.writeHead(405, cors).end();
  });
  await new Promise<void>((resolve) => server.listen(port, "127.0.0.1", resolve));
  return { store, url: base, close: () => new Promise((r) => server.close(() => r())) };
}
