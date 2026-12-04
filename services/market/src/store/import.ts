import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";
import { sealSecret } from "../domain/webhooks";

/**
 * Market's side of the W14 cutover import (docs/azure/market-status.md).
 * Imports recruiter organisations, talent, jobs, competitions, API tokens/webhooks, university core/ecosphere/fairs,
 * Openings, recruiter preferences (from people's profiles columns, Q11), university owners (from universities columns),
 * and seals each webhook's stored plaintext secret under `market-webhook-key` (AES-256-GCM, AAD = webhook id).
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "organizations", conflict: ["id"] },
  { table: "org_members", conflict: ["org_id", "user_id"] },
  { table: "org_invites", conflict: ["id"] },
  { table: "org_events", conflict: ["id"] },
  { table: "org_spam_reviews", conflict: ["id"] },
  { table: "company_blocks", conflict: ["student_id", "org_id"] },
  { table: "sales_leads", conflict: ["id"] },
  { table: "recruiter_prefs", conflict: ["user_id"], mode: "upsert" },
  { table: "talent_index", conflict: ["student_id"], mode: "upsert" },
  { table: "search_audit", conflict: ["id"] },
  { table: "saved_searches", conflict: ["id"] },
  { table: "recruiter_shortlists", conflict: ["id"] },
  { table: "shortlist_items", conflict: ["id"] },
  { table: "recruiter_notes", conflict: ["id"] },
  { table: "profile_views", conflict: ["id"] },
  { table: "contact_requests", conflict: ["id"] },
  { table: "job_posts", conflict: ["id"] },
  { table: "job_invites", conflict: ["job_id", "student_id"] },
  { table: "job_applications", conflict: ["id"] },
  { table: "application_events", conflict: ["id"] },
  { table: "hires", conflict: ["id"] },
  { table: "hire_outcomes", conflict: ["hire_id"] },
  { table: "competitions", conflict: ["id"] },
  { table: "competition_teams", conflict: ["id"] },
  { table: "competition_team_members", conflict: ["team_id", "student_id"] },
  { table: "competition_judges", conflict: ["competition_id", "teacher_id"] },
  { table: "competition_judge_scores", conflict: ["team_id", "judge_id"] },
  { table: "competition_awards", conflict: ["student_id", "competition_id", "skill_id"] },
  { table: "api_tokens", conflict: ["id"] },
  { table: "api_webhooks", conflict: ["id"] },
  { table: "api_webhook_deliveries", conflict: ["id"] },
  { table: "university_owners", conflict: ["university_id"], mode: "upsert" },
  { table: "university_admins", conflict: ["user_id"] },
  { table: "university_admin_invites", conflict: ["id"] },
  { table: "university_claims", conflict: ["id"] },
  { table: "university_domain_requests", conflict: ["id"] },
  { table: "final_year_batch_requests", conflict: ["id"] },
  { table: "university_audit_log", conflict: ["id"] },
  { table: "university_slug_history", conflict: ["slug"] },
  { table: "ecosphere_config", conflict: ["university_id"], mode: "upsert" },
  { table: "ecosphere_pages", conflict: ["id"] },
  { table: "university_badges", conflict: ["id"] },
  { table: "badge_awards", conflict: ["id"] },
  { table: "semesters", conflict: ["id"] },
  { table: "university_questions", conflict: ["id"] },
  { table: "university_question_answers", conflict: ["question_id", "user_id"] },
  { table: "university_hides", conflict: ["id"] },
  { table: "uni_events", conflict: ["id"] },
  { table: "uni_event_registrations", conflict: ["event_id", "user_id"] },
  { table: "job_fairs", conflict: ["id"] },
  { table: "job_fair_invites", conflict: ["id"] },
  { table: "job_fair_booths", conflict: ["id"] },
  { table: "job_fair_queue", conflict: ["id"] },
  { table: "job_fair_slots", conflict: ["id"] },
  { table: "student_record_access_log", conflict: ["id"] },
  { table: "uni_stats", conflict: ["university_id", "area"], mode: "upsert" },
  { table: "openings_weekly", conflict: ["university_id"], mode: "upsert" },
  { table: "openings_seen", conflict: ["user_id", "category"], mode: "upsert" },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "members", conflict: ["user_id"], mode: "upsert" },
  { table: "skills", conflict: ["id"], mode: "upsert" },
  { table: "sanctions", conflict: ["sanction_id"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
  { table: "entitlements", conflict: ["subject_id", "key"], mode: "upsert" },
];

export async function importOwned(
  sql: postgres.Sql,
  data: Readonly<Record<string, readonly ImportRow[] | undefined>>,
  options: { webhookKey?: Buffer } = {},
) {
  const transformed: Record<string, readonly ImportRow[] | undefined> = { ...data };
  if (data.api_webhooks && data.api_webhooks.length > 0) {
    if (!options.webhookKey || options.webhookKey.length !== 32) {
      throw new Error("market-webhook-key (32 bytes) is required when importing api_webhooks");
    }
    const key = options.webhookKey;
    transformed.api_webhooks = data.api_webhooks.map((row) => {
      if (row.secret_sealed != null) return row;
      const plain = String(row.secret ?? "");
      if (!plain) throw new Error(`api_webhooks row ${String(row.id)} has no secret to seal`);
      const { secret: _drop, ...rest } = row;
      return { ...rest, secret_sealed: sealSecret(key, plain, String(row.id)) };
    });
  }
  return importServiceTables(sql, "market", OWNED_SPECS, transformed);
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "market", COPY_SPECS, data);
}
