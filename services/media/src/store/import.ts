import type postgres from "postgres";
import { BUCKETS, folderOf, isBucket } from "../domain/buckets";

/**
 * Media's side of the W14 cutover file sync (docs/azure/media-status.md, prd.md §5 "Media's files").
 * Records one `media.files` row per synced Storage object with `status = 'stored'`, keeping the exact
 * bucket, path, uploader (`owner_id`), mime type, and byte size.
 */
export interface ImportedFileRow {
  bucket: string;
  path: string;
  owner_id: string | null;
  mime: string;
  bytes: number;
  created_at?: string | null;
}

export interface MediaImportReport {
  imported: number;
  skipped: number;
}

export async function importFiles(sql: postgres.Sql, files: readonly ImportedFileRow[]): Promise<MediaImportReport> {
  let imported = 0;
  let skipped = 0;
  await sql.begin(async (tx) => {
    for (const f of files) {
      if (!isBucket(f.bucket)) {
        skipped++;
        continue;
      }
      const b = BUCKETS[f.bucket];
      const mime = f.mime === "application/pdf" || f.mime === "image/webp" ? f.mime : b.mimes[0]!;
      const folder = folderOf(f.bucket, f.path);
      const createdAt = f.created_at ?? new Date().toISOString();
      const res = await tx`
        insert into media.files (bucket, path, folder, owner_id, mime, max_bytes, bytes, status, created_at, stored_at)
        values (${f.bucket}, ${f.path}, ${folder}, ${f.owner_id}, ${mime}, ${b.maxBytes}, ${f.bytes}, 'stored', ${createdAt}, ${createdAt})
        on conflict (bucket, path) do update set
          bytes = excluded.bytes,
          mime = excluded.mime,
          status = 'stored',
          stored_at = coalesce(media.files.stored_at, excluded.stored_at)`;
      imported += res.count;
    }
  });
  return { imported, skipped };
}
