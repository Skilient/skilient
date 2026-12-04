import type postgres from "postgres";
import { importServiceTables, type ImportRow, type TableImportSpec } from "@skilient/platform/import";

/**
 * Trust's side of the W14 cutover import (docs/azure/trust-status.md).
 * Imports all config keys and every config version (earlier versions + current),
 * report cases, reports & copied messages, sanctions, appeals, audit log, feedback,
 * view sessions, alert state, analytics once markers, metric snapshots, service signals, and web vitals.
 */
// `trust.config_keys` is migration-seeded and SELECT-only for `svc_trust`; `trust.config` is append-only (SELECT, INSERT).
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "config", conflict: ["key", "version"], mode: "ignore" },
  { table: "report_cases", conflict: ["id"] },
  { table: "reports", conflict: ["id"] },
  { table: "report_messages", conflict: ["report_id", "message_id"] },
  { table: "sanctions", conflict: ["id"] },
  { table: "appeals", conflict: ["id"] },
  { table: "audit_log", conflict: ["id"] },
  { table: "feedback", conflict: ["id"] },
  { table: "view_sessions", conflict: ["id"] },
  { table: "alert_state", conflict: ["key"], mode: "upsert" },
  { table: "analytics_once", conflict: ["user_id", "name"] },
  { table: "metric_snapshots", conflict: ["metric", "taken_at", "label"], mode: "upsert" },
  { table: "service_signals", conflict: ["id"] },
  { table: "web_vitals", conflict: ["id"] },
];

export async function importOwned(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "trust", OWNED_SPECS, data);
}
