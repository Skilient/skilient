import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

/**
 * Notify's side of the W14 cutover import (docs/azure/notify-status.md).
 * Imports notification categories/types, notifications, prefs, push_prefs, push_subscriptions,
 * user_activity (`activity`), email_sends, and blocks copy. The app's phones (`push_devices`) have no source: the app
 * came after Supabase.
 */
// `notify.categories` and `notify.types` are migration-seeded and SELECT-only for `svc_notify`.
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "notifications", conflict: ["id"] },
  { table: "prefs", conflict: ["user_id", "category"], mode: "upsert" },
  { table: "push_prefs", conflict: ["user_id", "category"], mode: "upsert" },
  { table: "push_subscriptions", conflict: ["id"] },
  { table: "activity", conflict: ["user_id"], mode: "upsert" },
  { table: "email_sends", conflict: ["id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [{ table: "blocks", conflict: ["blocker_id", "blocked_id"], mode: "upsert" }];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "notify", OWNED_SPECS, data);
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "notify", COPY_SPECS, data);
}
