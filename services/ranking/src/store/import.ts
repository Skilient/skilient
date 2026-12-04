import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

/**
 * Ranking's side of the W14 cutover import (docs/azure/ranking-status.md).
 * Imports ranking_scores, ranking_snapshots, anti_gaming_flags, ranking_adjustments, exam_periods,
 * ranking_runs, and populates all event-fed copy tables from the owners' current rows.
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "exam_periods", conflict: ["id"] },
  { table: "ranking_runs", conflict: ["id"] },
  { table: "ranking_scores", conflict: ["user_id"], mode: "upsert" },
  { table: "ranking_snapshots", conflict: ["user_id", "week"] },
  { table: "anti_gaming_flags", conflict: ["id"] },
  { table: "ranking_adjustments", conflict: ["id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "members", conflict: ["user_id"], mode: "upsert" },
  { table: "friendships", conflict: ["user_id_a", "user_id_b"], mode: "upsert" },
  { table: "blocks", conflict: ["blocker_id", "blocked_id"], mode: "upsert" },
  { table: "ventures", conflict: ["venture_id"], mode: "upsert" },
  { table: "venture_completions", conflict: ["venture_id"], mode: "upsert" },
  { table: "venture_completion_members", conflict: ["venture_id", "user_id"], mode: "upsert" },
  { table: "contributions", conflict: ["id"], mode: "upsert" },
  { table: "confirmations", conflict: ["contribution_id", "confirmer_id"], mode: "upsert" },
  { table: "pull_requests", conflict: ["user_id", "repo_id", "number"], mode: "upsert" },
  { table: "applications", conflict: ["id"], mode: "upsert" },
  { table: "user_skills", conflict: ["user_id", "skill_id"], mode: "upsert" },
  { table: "endorsements", conflict: ["id"], mode: "upsert" },
  { table: "credentials", conflict: ["id"], mode: "upsert" },
  { table: "posts", conflict: ["id"], mode: "upsert" },
  { table: "survey_responses", conflict: ["post_id", "user_id"], mode: "upsert" },
  { table: "societies", conflict: ["society_id"], mode: "upsert" },
  { table: "record_entries", conflict: ["id"], mode: "upsert" },
  { table: "formulas", conflict: ["version"], mode: "upsert" },
  { table: "published", conflict: ["user_id", "key"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "ranking", OWNED_SPECS, data);
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "ranking", COPY_SPECS, data);
}
