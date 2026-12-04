import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

/**
 * Content's side of the W14 cutover import (docs/azure/content-status.md).
 * Imports posts, media, events, polls, announcements, comments (parent-before-child), hides, link previews,
 * micro-survey dimensions/questions/assignments/responses, views/stats, and all event-fed copies.
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "survey_dimensions", conflict: ["dimension"], mode: "upsert" },
  { table: "survey_questions", conflict: ["id"], mode: "upsert" },
  { table: "link_previews", conflict: ["url_hash"], mode: "upsert" },
  { table: "posts", conflict: ["id"] },
  { table: "post_media", conflict: ["post_id", "position"] },
  { table: "post_events", conflict: ["post_id"] },
  { table: "event_rsvps", conflict: ["post_id", "user_id"] },
  { table: "post_polls", conflict: ["post_id"] },
  { table: "poll_options", conflict: ["post_id", "position"] },
  { table: "poll_votes", conflict: ["post_id", "user_id"] },
  { table: "announcement_meta", conflict: ["post_id"] },
  { table: "announcement_targets", conflict: null },
  { table: "post_comments", conflict: ["id"], selfRef: { id: "id", parent: "parent_id" } },
  { table: "post_hides", conflict: ["user_id", "post_id"] },
  { table: "post_views", conflict: ["post_id", "user_id"] },
  { table: "post_stats", conflict: ["post_id"], mode: "upsert" },
  { table: "post_survey_counts", conflict: ["post_id", "dimension"], mode: "upsert" },
  { table: "survey_assignments", conflict: ["post_id", "user_id"] },
  { table: "survey_responses", conflict: ["post_id", "user_id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "members", conflict: ["user_id"], mode: "upsert" },
  { table: "friendships", conflict: ["user_id_a", "user_id_b"], mode: "upsert" },
  { table: "blocks", conflict: ["blocker_id", "blocked_id"], mode: "upsert" },
  { table: "mutes", conflict: ["user_id", "muted_id"], mode: "upsert" },
  { table: "ventures", conflict: ["venture_id"], mode: "upsert" },
  { table: "group_members", conflict: ["kind", "group_id", "user_id"], mode: "upsert" },
  { table: "venture_follows", conflict: ["venture_id", "user_id"], mode: "upsert" },
  { table: "user_skills", conflict: ["user_id", "skill_id"], mode: "upsert" },
  { table: "societies", conflict: ["society_id"], mode: "upsert" },
  { table: "uni_seats", conflict: ["user_id", "university_id"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
  { table: "entitlements", conflict: ["subject_id", "key"], mode: "upsert" },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "content", OWNED_SPECS, data);
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "content", COPY_SPECS, data);
}
