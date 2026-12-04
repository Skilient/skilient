import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

/**
 * Work's side of the W14 cutover import (docs/azure/work-status.md).
 * Imports ventures, applications, contributions, GitHub metadata (tokens are dropped per decision 2026-11-26),
 * skills, endorsements, credentials, review flags, code checks, paths, tasks, swaps, and event-fed copies.
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "skills", conflict: ["id"], mode: "upsert", selfRef: { id: "id", parent: "parent_id" } },
  { table: "recognised_issuers", conflict: ["id"], mode: "upsert" },
  { table: "code_check_prompts", conflict: ["id"], mode: "upsert" },
  { table: "paths", conflict: ["role"], mode: "upsert" },
  { table: "path_skills", conflict: ["role", "skill_id"], mode: "upsert" },
  { table: "proof_tasks", conflict: ["id"], mode: "upsert" },
  { table: "ventures", conflict: ["id"] },
  { table: "venture_roles", conflict: ["id"] },
  { table: "venture_questions", conflict: ["venture_id", "position"] },
  { table: "venture_members", conflict: ["venture_id", "user_id"] },
  { table: "venture_invites", conflict: ["id"] },
  { table: "venture_follows", conflict: ["venture_id", "user_id"] },
  { table: "venture_deliverables", conflict: ["id"] },
  { table: "venture_updates", conflict: ["id"] },
  { table: "venture_update_media", conflict: ["update_id", "position"] },
  { table: "applications", conflict: ["id"] },
  { table: "application_messages", conflict: ["id"] },
  { table: "contributions", conflict: ["id"], selfRef: { id: "id", parent: "corrects_id" } },
  { table: "contribution_confirmations", conflict: ["contribution_id", "confirmer_id"] },
  { table: "venture_completions", conflict: ["venture_id"] },
  { table: "venture_completion_members", conflict: ["venture_id", "user_id"] },
  { table: "github_accounts", conflict: ["user_id"] },
  { table: "github_installations", conflict: ["installation_id"] },
  { table: "github_user_installations", conflict: ["user_id", "installation_id"] },
  { table: "github_repos", conflict: ["repo_id"] },
  { table: "github_user_repos", conflict: ["user_id", "repo_id"] },
  { table: "github_commits", conflict: ["user_id", "repo_id", "sha"] },
  { table: "github_commit_blobs", conflict: ["blob_sha", "user_id", "repo_id", "sha"] },
  { table: "github_upstream_blobs", conflict: ["repo_id", "blob_sha"] },
  { table: "github_pull_requests", conflict: ["user_id", "repo_github_id", "number"] },
  { table: "github_pr_skills", conflict: ["user_id", "repo_github_id", "number", "skill_id"] },
  { table: "github_sync_jobs", conflict: ["id"] },
  { table: "github_webhook_events", conflict: ["delivery_id"] },
  { table: "github_link_clashes", conflict: ["id"] },
  { table: "user_skills", conflict: ["user_id", "skill_id"], mode: "upsert" },
  { table: "skill_evidence", conflict: ["id"] },
  { table: "endorsements", conflict: ["id"] },
  { table: "credentials", conflict: ["id"] },
  { table: "review_flags", conflict: ["id"] },
  { table: "review_flag_commits", conflict: ["flag_id", "user_id", "repo_id", "sha"] },
  { table: "code_checks", conflict: ["id"] },
  { table: "path_follows", conflict: ["user_id", "role"] },
  { table: "task_attempts", conflict: ["id"] },
  { table: "task_reviews", conflict: ["id"] },
  { table: "swaps", conflict: ["id"], deferredSelfRef: { id: "id", columns: ["mutual_of"] } },
  { table: "swap_offers", conflict: ["user_id", "skill_id"] },
  { table: "swap_wants", conflict: ["user_id", "skill_id"] },
  { table: "swap_sessions", conflict: ["id"] },
  { table: "swap_notes", conflict: ["id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "members", conflict: ["user_id"], mode: "upsert" },
  { table: "friendships", conflict: ["user_id_a", "user_id_b"], mode: "upsert" },
  { table: "blocks", conflict: ["blocker_id", "blocked_id"], mode: "upsert" },
  { table: "competition_awards", conflict: ["student_id", "competition_id", "skill_id"], mode: "upsert" },
  { table: "ranking_tiers", conflict: ["user_id"], mode: "upsert" },
  { table: "ranking_flags", conflict: ["flag_id"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "work", OWNED_SPECS, data);
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "work", COPY_SPECS, data);
}
