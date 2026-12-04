import type postgres from "postgres";
import { importServiceTables, importTableRows, type ImportRow, type TableImportSpec } from "@skilient/platform/import";
import { sealSecret } from "../domain/ticket";

/**
 * Community's side of the W14 cutover import (docs/azure/community-status.md).
 * Imports societies, inductions, society events, registrations, tickets, check-ins, payments, and volunteer logs.
 * Special cases:
 *  - Each society event's raw 32-byte ticket secret is sealed under `community-ticket-key` (AES-256-GCM, AAD = event_id).
 *  - `event_payments` maps legacy `case_id != null` to `disputed_at`.
 */
const OWNED_SPECS: readonly TableImportSpec[] = [
  { table: "societies", conflict: ["id"] },
  { table: "society_requests", conflict: ["id"] },
  { table: "society_terms", conflict: ["id"] },
  { table: "society_members", conflict: ["society_id", "user_id"] },
  { table: "society_invites", conflict: ["id"] },
  { table: "society_join_requests", conflict: ["society_id", "user_id"] },
  { table: "society_follows", conflict: ["society_id", "user_id"] },
  { table: "society_audit_log", conflict: ["id"] },
  { table: "society_payment_methods", conflict: ["id"], selfRef: { id: "id", parent: "replaces_id" } },
  { table: "induction_rounds", conflict: ["id"] },
  { table: "induction_roles", conflict: ["id"] },
  { table: "induction_questions", conflict: ["round_id", "position"] },
  { table: "induction_applications", conflict: ["id"] },
  { table: "events", conflict: ["id"] },
  { table: "event_cohosts", conflict: ["event_id", "society_id"] },
  { table: "event_staff", conflict: ["event_id", "user_id"] },
  { table: "event_ticket_types", conflict: ["id"] },
  { table: "event_questions", conflict: ["event_id", "position"] },
  { table: "event_teams", conflict: ["id"] },
  { table: "event_registrations", conflict: ["id"] },
  { table: "event_payments", conflict: ["id"] },
  { table: "event_sessions", conflict: ["id"] },
  { table: "event_checkins", conflict: ["id"] },
  { table: "event_email_attendees", conflict: ["id"] },
  { table: "event_feedback", conflict: ["event_id", "user_id"] },
  { table: "event_messages", conflict: ["id"] },
  { table: "event_results", conflict: ["id"] },
  { table: "event_issuances", conflict: ["event_id"] },
  { table: "volunteer_logs", conflict: ["event_id", "user_id"] },
];

const COPY_SPECS: readonly TableImportSpec[] = [
  { table: "members", conflict: ["user_id"], mode: "upsert" },
  { table: "friendships", conflict: ["user_id_a", "user_id_b"], mode: "upsert" },
  { table: "config", conflict: ["key"], mode: "upsert" },
];

export interface ImportedEventSecret {
  event_id: string;
  /** Raw 32-byte secret as Buffer, Uint8Array, Postgres hex string (`\\x...`), or hex/base64 string. */
  secret: Buffer | Uint8Array | string;
}

function toSecretBytes(raw: Buffer | Uint8Array | string): Buffer {
  if (Buffer.isBuffer(raw)) return raw;
  if (raw instanceof Uint8Array) return Buffer.from(raw);
  if (raw.startsWith("\\x") || raw.startsWith("0x")) return Buffer.from(raw.slice(2), "hex");
  if (/^[0-9a-f]{64}$/i.test(raw)) return Buffer.from(raw, "hex");
  return Buffer.from(raw, "base64");
}

export async function importEventSecrets(
  sql: postgres.Sql,
  ticketKey: Buffer,
  secrets: readonly ImportedEventSecret[],
): Promise<number> {
  if (ticketKey.length !== 32) throw new Error("community-ticket-key must be 32 bytes");
  if (secrets.length === 0) return 0;
  let inserted = 0;
  await sql.begin(async (tx) => {
    for (const s of secrets) {
      const sealed = sealSecret(ticketKey, toSecretBytes(s.secret), s.event_id);
      const res = await tx`
        insert into community.event_secrets (event_id, sealed)
        values (${s.event_id}, ${sealed})
        on conflict (event_id) do nothing`;
      inserted += res.count;
    }
  });
  return inserted;
}

export async function importOwned(
  sql: postgres.Sql,
  data: Readonly<Record<string, readonly ImportRow[] | undefined>>,
  options: { ticketKey?: Buffer; eventSecrets?: readonly ImportedEventSecret[] } = {},
) {
  const transformed: Record<string, readonly ImportRow[] | undefined> = { ...data };
  if (data.event_payments) {
    transformed.event_payments = data.event_payments.map((r) => {
      const { case_id, ...rest } = r;
      return {
        ...rest,
        disputed_at: r.disputed_at ?? (case_id ? (r.updated_at ?? r.created_at ?? new Date().toISOString()) : null),
      };
    });
  }
  const counts = await importServiceTables(sql, "community", OWNED_SPECS, transformed);
  if (options.eventSecrets && options.eventSecrets.length > 0) {
    if (!options.ticketKey) throw new Error("community-ticket-key is required when importing event_secrets");
    counts.event_secrets = await importEventSecrets(sql, options.ticketKey, options.eventSecrets);
  } else {
    counts.event_secrets = 0;
  }
  return counts;
}

export async function importCopies(sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) {
  return importServiceTables(sql, "community", COPY_SPECS, data);
}

export { importTableRows };
