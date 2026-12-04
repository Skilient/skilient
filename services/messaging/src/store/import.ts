import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

/**
 * Messaging's side of the W14 cutover import (docs/azure/messaging-status.md).
 * Imports threads, members, messages (replied-to before replies), reactions, pins,
 * and copies from people and work.
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "threads", conflict: ["id"] },
  { table: "members", conflict: ["thread_id", "user_id"] },
  { table: "messages", conflict: ["id"], selfRef: { id: "id", parent: "reply_to_id" } },
  { table: "reactions", conflict: ["message_id", "user_id"] },
  { table: "pins", conflict: ["message_id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "profiles", conflict: ["user_id"], mode: "upsert" },
  { table: "friendships", conflict: ["user_id_a", "user_id_b"], mode: "upsert" },
  { table: "blocks", conflict: ["blocker_id", "blocked_id"], mode: "upsert" },
  { table: "ventures", conflict: ["venture_id"], mode: "upsert" },
  { table: "dm_allowances", conflict: ["user_id_a", "user_id_b", "reason"], mode: "upsert" },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "messaging", OWNED_SPECS, data);
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "messaging", COPY_SPECS, data);
}
