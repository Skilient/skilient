import { createHash } from "node:crypto";
import type postgres from "postgres";
import { BUCKETS, type MemoryStore } from "@skilient/media";
import { importFiles, type ImportedFileRow } from "@skilient/media/store/import";

/**
 * W14 cutover file sync (docs/azure/prd.md, "Implementation plan" §2 & §5 "Media's files",
 * adapted from `apps/web/scripts/restore/copy-storage.mjs`).
 *
 * Copies every object across Supabase Storage's 13 buckets into the matching Azure Blob container
 * (or local E2E MemoryStore during rehearsals), preserving `(bucket, path)` 1:1, recording SHA-256
 * hashes & byte counts for Step 4 verification, and inserting one `media.files` row (`status = 'stored'`)
 * per synced object via `@skilient/media/store/import`.
 */
export const ALL_BUCKETS = Object.keys(BUCKETS) as (keyof typeof BUCKETS)[];

export interface StorageObjectMeta {
  bucket: string;
  path: string;
  ownerId: string | null;
  mime: string;
  bytes: number | null;
  createdAt: string | null;
}

export interface StorageSource {
  list(): Promise<StorageObjectMeta[]>;
  download(bucket: string, path: string): Promise<{ data: Uint8Array; mime: string }>;
}

export interface BlobTarget {
  put(bucket: string, path: string, mime: string, data: Uint8Array): Promise<void>;
  get(bucket: string, path: string): Promise<{ data: Uint8Array; mime: string } | null>;
}

export interface SyncedFileManifestEntry {
  bucket: string;
  path: string;
  ownerId: string | null;
  mime: string;
  bytes: number;
  sha256: string;
  createdAt: string | null;
}

export interface FileSyncReport {
  total: number;
  copied: number;
  skippedUnsupportedBucket: number;
  failed: string[];
  mediaRowsImported: number;
  manifest: SyncedFileManifestEntry[];
  durationMs: number;
}

export function sha256Hex(bytes: Uint8Array): string {
  return createHash("sha256").update(bytes).digest("hex");
}

/**
 * Production / staging Supabase Storage source: queries `storage.objects` (read-only) and downloads
 * each object via Supabase Storage's authenticated REST API (`GET /storage/v1/object/<bucket>/<path>`).
 */
export function supabaseStorageSource(options: {
  sourceSql: postgres.Sql;
  supabaseUrl: string;
  serviceKey: string;
  fetch?: typeof fetch;
}): StorageSource {
  const base = options.supabaseUrl.replace(/\/$/, "");
  const doFetch = options.fetch ?? fetch;
  return {
    async list() {
      const rows = await options.sourceSql<{
        bucket_id: string;
        name: string;
        owner_id: string | null;
        mime: string | null;
        size: string | number | null;
        created_at: Date | string | null;
      }[]>`
        select bucket_id, name, owner_id::text,
               metadata ->> 'mimetype' as mime,
               metadata ->> 'size' as size,
               created_at
          from storage.objects
         where bucket_id = any(${ALL_BUCKETS})
         order by bucket_id, name`;
      return rows.map((r) => ({
        bucket: r.bucket_id,
        path: r.name,
        ownerId: r.owner_id,
        mime: r.mime ?? "application/octet-stream",
        bytes: r.size != null ? Number(r.size) : null,
        createdAt: r.created_at ? new Date(r.created_at).toISOString() : null,
      }));
    },
    async download(bucket, path) {
      const encoded = path.split("/").map(encodeURIComponent).join("/");
      const res = await doFetch(`${base}/storage/v1/object/${encodeURIComponent(bucket)}/${encoded}`, {
        headers: { authorization: `Bearer ${options.serviceKey}`, apikey: options.serviceKey },
      });
      if (!res.ok) throw new Error(`supabase download ${bucket}/${path}: HTTP ${res.status}`);
      const buf = new Uint8Array(await res.arrayBuffer());
      return { data: buf, mime: res.headers.get("content-type") ?? "application/octet-stream" };
    },
  };
}

/**
 * Azure Blob Storage target using Entra ID bearer token (Managed Identity or operator CLI token;
 * never a storage account key). Mirrors `services/media/src/storage/azure.ts`.
 */
export function azureBlobTarget(options: {
  blobUrl: string;
  getBearerToken: () => Promise<string>;
  fetch?: typeof fetch;
}): BlobTarget {
  const base = options.blobUrl.replace(/\/$/, "");
  const doFetch = options.fetch ?? fetch;
  const VERSION = "2022-11-02";
  const encodePath = (p: string) => p.split("/").map(encodeURIComponent).join("/");

  return {
    async put(bucket, path, mime, data) {
      const token = await options.getBearerToken();
      const res = await doFetch(`${base}/${encodeURIComponent(bucket)}/${encodePath(path)}`, {
        method: "PUT",
        headers: {
          authorization: `Bearer ${token}`,
          "x-ms-version": VERSION,
          "x-ms-blob-type": "BlockBlob",
          "content-type": mime,
        },
        body: Buffer.from(data),
      });
      if (!res.ok) throw new Error(`azure blob put ${bucket}/${path}: HTTP ${res.status}`);
    },
    async get(bucket, path) {
      const token = await options.getBearerToken();
      const res = await doFetch(`${base}/${encodeURIComponent(bucket)}/${encodePath(path)}`, {
        method: "GET",
        headers: { authorization: `Bearer ${token}`, "x-ms-version": VERSION },
      });
      if (res.status === 404) return null;
      if (!res.ok) throw new Error(`azure blob get ${bucket}/${path}: HTTP ${res.status}`);
      const data = new Uint8Array(await res.arrayBuffer());
      return { data, mime: res.headers.get("content-type") ?? "application/octet-stream" };
    },
  };
}

/** Local rehearsal adapter over `@skilient/media`'s `MemoryStore` (used by `tools/e2e-stack`). */
export function memoryBlobTarget(store: MemoryStore): BlobTarget {
  return {
    async put(bucket, path, mime, data) {
      await store.put(bucket, path, mime, data);
    },
    async get(bucket, path) {
      const entry = store.files.get(`${bucket}/${path}`);
      if (!entry) return null;
      return { data: entry.bytes, mime: entry.mime };
    },
  };
}

/** In-memory source for unit tests and local rehearsals. */
export function memoryStorageSource(
  objects: readonly { bucket: string; path: string; ownerId?: string | null; mime: string; data: Uint8Array; createdAt?: string | null }[],
): StorageSource {
  const map = new Map(objects.map((o) => [`${o.bucket}/${o.path}`, o]));
  return {
    async list() {
      return objects.map((o) => ({
        bucket: o.bucket,
        path: o.path,
        ownerId: o.ownerId ?? null,
        mime: o.mime,
        bytes: o.data.byteLength,
        createdAt: o.createdAt ?? null,
      }));
    },
    async download(bucket, path) {
      const hit = map.get(`${bucket}/${path}`);
      if (!hit) throw new Error(`missing source object ${bucket}/${path}`);
      return { data: hit.data, mime: hit.mime };
    },
  };
}

export async function syncStorageFiles(options: {
  source: StorageSource;
  target: BlobTarget;
  mediaSql: postgres.Sql;
  concurrency?: number;
}): Promise<FileSyncReport> {
  const startedAt = Date.now();
  const objects = await options.source.list();
  const manifest: SyncedFileManifestEntry[] = [];
  const mediaRows: ImportedFileRow[] = [];
  const failed: string[] = [];
  let skippedUnsupportedBucket = 0;

  const valid = objects.filter((o) => {
    if (!Object.hasOwn(BUCKETS, o.bucket)) {
      skippedUnsupportedBucket++;
      return false;
    }
    return true;
  });

  const concurrency = Math.max(1, options.concurrency ?? 8);
  let cursor = 0;
  async function worker(): Promise<void> {
    while (cursor < valid.length) {
      const obj = valid[cursor++]!;
      let lastErr: unknown;
      let ok = false;
      for (let attempt = 1; attempt <= 3; attempt++) {
        try {
          const downloaded = await options.source.download(obj.bucket, obj.path);
          const mime = obj.mime && obj.mime !== "application/octet-stream" ? obj.mime : downloaded.mime;
          await options.target.put(obj.bucket, obj.path, mime, downloaded.data);
          const bytes = downloaded.data.byteLength;
          const sha256 = sha256Hex(downloaded.data);
          manifest.push({
            bucket: obj.bucket,
            path: obj.path,
            ownerId: obj.ownerId,
            mime,
            bytes,
            sha256,
            createdAt: obj.createdAt,
          });
          mediaRows.push({
            bucket: obj.bucket,
            path: obj.path,
            owner_id: obj.ownerId,
            mime,
            bytes,
            created_at: obj.createdAt,
          });
          ok = true;
          break;
        } catch (err) {
          lastErr = err;
          if (attempt < 3) await new Promise((r) => setTimeout(r, attempt * 1000));
        }
      }
      if (!ok) {
        failed.push(`${obj.bucket}/${obj.path}: ${lastErr instanceof Error ? lastErr.message : String(lastErr)}`);
      }
    }
  }

  await Promise.all(Array.from({ length: Math.min(concurrency, valid.length || 1) }, () => worker()));
  manifest.sort((a, b) => `${a.bucket}/${a.path}`.localeCompare(`${b.bucket}/${b.path}`));

  const mediaRes = mediaRows.length > 0 ? await importFiles(options.mediaSql, mediaRows) : { imported: 0, skipped: 0 };
  return {
    total: objects.length,
    copied: manifest.length,
    skippedUnsupportedBucket,
    failed,
    mediaRowsImported: mediaRes.imported,
    manifest,
    durationMs: Date.now() - startedAt,
  };
}
