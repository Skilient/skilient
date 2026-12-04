import type postgres from "postgres";
import type { ImportRow } from "@skilient/platform/import";
import * as billingImport from "@skilient/billing/store/import";
import * as communityImport from "@skilient/community/store/import";
import * as contentImport from "@skilient/content/store/import";
import * as credentialsImport from "@skilient/credentials/store/import";
import * as identityImport from "@skilient/identity/store/import";
import { importIdentities } from "@skilient/identity/store/import-identities";
import * as marketImport from "@skilient/market/store/import";
import * as messagingImport from "@skilient/messaging/store/import";
import * as notifyImport from "@skilient/notify/store/import";
import * as peopleImport from "@skilient/people/store/import";
import * as rankingImport from "@skilient/ranking/store/import";
import * as trustImport from "@skilient/trust/store/import";
import * as workImport from "@skilient/work/store/import";
import { buildDerivedAndCopies, type CutoverDataset } from "./copies";
import { carryOverSchedules, requeuePgmqLeftovers, type PgmqCarryoverReport, type ScheduleCarryoverReport } from "./platform-carryover";
import { buildExtractSql, stagedSchemaName } from "./sql-gen";
import { loadTableMap, mappedTargets, type MappedTarget, type TableMapDoc } from "./table-map";

/**
 * Full W14 cutover load path (docs/azure/prd.md, "Implementation plan" §2):
 *   read-only source / staging schema -> generated SQL extraction -> per-service `src/store/import.ts`
 *   (under each service's own DB role) -> event-fed copy population -> billing `entitlements-backfill`
 *   -> `pg_cron` schedule carry-over -> `pgmq` leftover re-queue.
 *
 * Rules:
 *  - NEVER writes to `sourceSql` (read-only extraction only).
 *  - Secrets (`totpKey`, `communityTicketKey`, `marketWebhookKey`) live only in memory, never written to disk.
 */
export interface CutoverSecrets {
  /** 32-byte key (`identity-totp-key`) that encrypts imported TOTP secrets. */
  totpKey: Buffer;
  /** 32-byte key (`community-ticket-key`) that seals imported society event ticket secrets. */
  communityTicketKey: Buffer;
  /** 32-byte key (`market-webhook-key`) that seals imported recruiter webhook secrets. */
  marketWebhookKey: Buffer;
}

export interface AuthExportOverride {
  users?: identityImport.ImportedUser[];
  factors?: identityImport.ImportedTotpFactor[];
  identities?: { provider: string; providerUserId: string; userId: string; email: string | null }[];
}

export interface CutoverLoadOptions {
  /** Read-only connection to the staged dump or source database. Never mutated. */
  sourceSql: postgres.Sql;
  /** Per-service connections to the target Azure Postgres (each authenticated as `svc_<name>`). */
  targetSqls: Readonly<Record<string, postgres.Sql>>;
  /** Keys used to seal secrets in transit (never persisted to disk). */
  secrets: CutoverSecrets;
  /** Optional prefix if reading from staging schemas (`<prefix>_public`, `<prefix>_private`). */
  stagingPrefix?: string;
  /** Optional pre-parsed auth exports (when `auth.*` is piped separately under two-person review). */
  authExports?: AuthExportOverride;
  /** Optional pre-loaded table map (defaults to `tools/cutover/table-map.yaml`). */
  tableMap?: TableMapDoc;
}

export interface CutoverLoadReport {
  durationMs: number;
  auth: {
    users: identityImport.ImportReport;
    totp: identityImport.TotpImportReport;
    identities: number;
    personalDomains: number;
    sanctionMarks: { imported: number; skipped: number; missingAccounts: string[] };
  };
  owned: Record<string, Record<string, number>>;
  copies: Record<string, Record<string, number>>;
  entitlementsBackfill: { subjects: number; published: number };
  schedules: ScheduleCarryoverReport;
  pgmq: PgmqCarryoverReport;
}

async function tableExists(sql: postgres.Sql, schema: string, table: string): Promise<boolean> {
  const [row] = await sql<{ ok: boolean }[]>`
    select exists(
      select 1 from information_schema.tables where table_schema = ${schema} and table_name = ${table}
    ) as ok`;
  return Boolean(row?.ok);
}

async function extractTable(
  sourceSql: postgres.Sql,
  mapping: MappedTarget,
  stagingPrefix?: string,
): Promise<ImportRow[]> {
  const [srcSchema, srcTable] = mapping.source.split(".") as [string, string];
  const staged = stagedSchemaName(srcSchema, stagingPrefix);
  if (!(await tableExists(sourceSql, staged, srcTable))) return [];

  const cols = await sourceSql<{ column_name: string; data_type: string }[]>`
    select column_name, data_type from information_schema.columns
     where table_schema = ${staged} and table_name = ${srcTable} and is_generated = 'NEVER'
     order by ordinal_position`;
  const columnTypes = Object.fromEntries(cols.map((c) => [c.column_name, c.data_type]));
  const selectSql = buildExtractSql(mapping, {
    stagingPrefix,
    sourceColumns: cols.map((c) => c.column_name),
    columnTypes,
  });
  return sourceSql.unsafe<ImportRow[]>(selectSql);
}

function toIso(v: unknown): string | null {
  if (v == null) return null;
  if (v instanceof Date) return Number.isNaN(v.getTime()) ? null : v.toISOString();
  const d = new Date(String(v));
  return Number.isNaN(d.getTime()) ? null : d.toISOString();
}

async function extractAuthFromSource(sourceSql: postgres.Sql): Promise<AuthExportOverride> {
  const out: AuthExportOverride = {};
  if (await tableExists(sourceSql, "auth", "users")) {
    const rows = await sourceSql<ImportRow[]>`
      select id::text, email, encrypted_password, email_confirmed_at, created_at, last_sign_in_at, banned_until
        from auth.users
       where email is not null`;
    out.users = rows.map((r) => ({
      id: String(r.id),
      email: String(r.email),
      encrypted_password: r.encrypted_password != null ? String(r.encrypted_password) : null,
      email_confirmed_at: toIso(r.email_confirmed_at),
      created_at: toIso(r.created_at) ?? new Date().toISOString(),
      last_sign_in_at: toIso(r.last_sign_in_at),
      banned_until: toIso(r.banned_until),
    }));
  }
  if (await tableExists(sourceSql, "auth", "mfa_factors")) {
    const rows = await sourceSql<ImportRow[]>`
      select id::text, user_id::text, factor_type::text, status::text, secret
        from auth.mfa_factors`;
    out.factors = rows.map((r) => ({
      id: String(r.id),
      user_id: String(r.user_id),
      factor_type: String(r.factor_type),
      status: String(r.status),
      secret: r.secret != null ? String(r.secret) : null,
    }));
  }
  if (await tableExists(sourceSql, "auth", "identities")) {
    const rows = await sourceSql<ImportRow[]>`
      select provider::text, provider_id::text, user_id::text, email::text
        from auth.identities
       where provider = 'google'`;
    out.identities = rows.map((r) => ({
      provider: String(r.provider),
      providerUserId: String(r.provider_id),
      userId: String(r.user_id),
      email: r.email != null ? String(r.email) : null,
    }));
  }
  return out;
}

export async function runCutoverLoad(options: CutoverLoadOptions): Promise<CutoverLoadReport> {
  const startedAt = Date.now();
  const doc = options.tableMap ?? loadTableMap();
  const targets = mappedTargets(doc);
  const { sourceSql, targetSqls, secrets, stagingPrefix } = options;

  // 1. Extract all mapped public & private tables from source (read-only) grouped by target service + table.
  const byService: Record<string, Record<string, ImportRow[]>> = {};
  const bySourceTable: Record<string, ImportRow[]> = {};
  for (const m of targets) {
    if (!m.source.startsWith("public.") && !m.source.startsWith("private.")) continue;
    const rows = await extractTable(sourceSql, m, stagingPrefix);
    const targetTable = m.target.split(".")[1]!;
    (byService[m.service] ??= {})[targetTable] = rows;
    const [, srcName] = m.source.split(".") as [string, string];
    if (!m.splitWhen) bySourceTable[srcName] = rows;
  }

  // Also read full raw rows for split-column derivation (universities, organizations, profiles, sanctions)
  // because column_drops on the primary target omit split-out columns (e.g. billing_ntn, owner_id, availability).
  const rawTable = async (schema: string, name: string): Promise<ImportRow[]> => {
    const staged = stagedSchemaName(schema, stagingPrefix);
    if (!(await tableExists(sourceSql, staged, name))) return [];
    return sourceSql.unsafe<ImportRow[]>(`select * from "${staged}"."${name}"`);
  };
  const [rawUniversities, rawOrgs, rawProfiles, rawSanctions, rawEventSecrets] = await Promise.all([
    rawTable("public", "universities"),
    rawTable("public", "organizations"),
    rawTable("public", "profiles"),
    rawTable("public", "sanctions"),
    rawTable("private", "event_secrets"),
  ]);

  // 2. Auth extraction (piped export overrides or read-only auth.* tables in local rehearsals)
  const sourceAuth = options.authExports ?? (await extractAuthFromSource(sourceSql));
  const authUsers = sourceAuth.users ?? [];
  const authFactors = sourceAuth.factors ?? [];
  const authIdentities = sourceAuth.identities ?? [];

  // 3. Build derived owner tables + all event-fed copies from owners' source rows
  const dataset: Partial<CutoverDataset> = {
    universities: rawUniversities,
    university_domains: bySourceTable.university_domains ?? [],
    profiles: rawProfiles,
    onboarding_state: bySourceTable.onboarding_state ?? [],
    friend_requests: bySourceTable.friend_requests ?? [],
    friendships: bySourceTable.friendships ?? [],
    blocks: bySourceTable.blocks ?? [],
    user_mutes: bySourceTable.user_mutes ?? [],
    platform_config: bySourceTable.platform_config ?? [],
    sanctions: rawSanctions,
    ventures: bySourceTable.ventures ?? [],
    venture_members: bySourceTable.venture_members ?? [],
    venture_follows: bySourceTable.venture_follows ?? [],
    venture_completions: bySourceTable.venture_completions ?? [],
    venture_completion_members: bySourceTable.venture_completion_members ?? [],
    contributions: bySourceTable.contributions ?? [],
    contribution_confirmations: bySourceTable.contribution_confirmations ?? [],
    github_pull_requests: bySourceTable.github_pull_requests ?? [],
    application_threads: bySourceTable.application_threads ?? [],
    swaps: bySourceTable.swaps ?? [],
    skills: bySourceTable.skills ?? [],
    user_skills: bySourceTable.user_skills ?? [],
    endorsements: bySourceTable.endorsements ?? [],
    credentials: bySourceTable.credentials ?? [],
    recognised_issuers: bySourceTable.recognised_issuers ?? [],
    posts: bySourceTable.posts ?? [],
    micro_survey_responses: bySourceTable.micro_survey_responses ?? [],
    societies: bySourceTable.societies ?? [],
    society_members: bySourceTable.society_members ?? [],
    record_entries: bySourceTable.record_entries ?? [],
    ranking_scores: bySourceTable.ranking_scores ?? [],
    anti_gaming_flags: bySourceTable.anti_gaming_flags ?? [],
    organizations: rawOrgs,
    org_members: bySourceTable.org_members ?? [],
    competition_awards: bySourceTable.competition_awards ?? [],
    university_admins: bySourceTable.university_admins ?? [],
    notifications: bySourceTable.notifications ?? [],
  };
  const derived = buildDerivedAndCopies(dataset);

  // Inject derived owner rows into market & billing
  (byService.market ??= {}).recruiter_prefs = derived.extra.market_recruiter_prefs;
  byService.market.university_owners = derived.extra.market_university_owners;
  (byService.billing ??= {}).details = derived.extra.billing_details;

  // 4. Import each service's owned tables in strict `import_order`, under each service's own DB role
  const owned: Record<string, Record<string, number>> = {};

  // 4a. Identity
  const idSql = targetSqls.identity;
  if (!idSql) throw new Error("missing target DB connection for identity");
  const usersReport = await identityImport.importUsers(idSql, authUsers);
  if (usersReport.unknownHashes.length > 0) {
    throw new Error(`cutover aborted: ${usersReport.unknownHashes.length} unknown password hash format(s)`);
  }
  const totpReport = await identityImport.importTotpFactors(idSql, secrets.totpKey, authFactors);
  if (totpReport.unknownSecrets.length > 0) {
    throw new Error(`cutover aborted: ${totpReport.unknownSecrets.length} unreadable TOTP secret(s)`);
  }
  const idGoogle = authIdentities.length > 0 ? await importIdentities(idSql, authIdentities) : { identities: 0, skipped: 0, missingUsers: [] };
  if (idGoogle.missingUsers.length > 0) {
    throw new Error(`cutover aborted: ${idGoogle.missingUsers.length} Google identity row(s) reference missing users`);
  }
  const personalDomains = await identityImport.importPersonalDomains(
    idSql,
    (byService.identity?.personal_email_domains ?? []).map((r) => String(r.domain)),
  );
  const sanctionMarks = await identityImport.importSanctionMarks(
    idSql,
    rawSanctions.map((s) => ({
      id: String(s.id),
      user_id: s.user_id != null ? String(s.user_id) : null,
      kind: String(s.kind),
      until: toIso(s.until),
      reason: String(s.reason ?? ""),
      staff_id: String(s.staff_id),
      created_at: toIso(s.created_at) ?? new Date().toISOString(),
      lifted_at: toIso(s.lifted_at),
      lifted_by: s.lifted_by != null ? String(s.lifted_by) : null,
      lift_reason: s.lift_reason != null ? String(s.lift_reason) : null,
    })),
  );
  owned.identity = await identityImport.importOwned(idSql, byService.identity ?? {});

  // 4b. People (universities -> profiles + onboarding -> social/UI tables)
  const peopleSql = targetSqls.people;
  if (!peopleSql) throw new Error("missing target DB connection for people");
  const uniRes = await peopleImport.importUniversities(peopleSql, {
    universities: byService.people?.universities ?? [],
    domains: byService.people?.university_domains ?? [],
    departments: byService.people?.departments ?? [],
    programmes: byService.people?.programmes ?? [],
  });
  const profRes = await peopleImport.importProfiles(peopleSql, {
    profiles: byService.people?.profiles ?? [],
    onboarding: byService.people?.onboarding_state ?? [],
    emails: authUsers.map((u) => ({ user_id: u.id, email: u.email })),
  });
  const peopleRest = await peopleImport.importOwned(peopleSql, byService.people ?? {});
  owned.people = {
    universities: uniRes.universities,
    university_domains: uniRes.domains,
    departments: uniRes.departments,
    programmes: uniRes.programmes,
    profiles: profRes.profiles,
    onboarding_state: profRes.onboarding,
    ...peopleRest,
  };

  // 4c. Trust, Content, Messaging, Work, Community, Credentials, Ranking, Notify, Market, Billing
  if (targetSqls.trust) owned.trust = await trustImport.importOwned(targetSqls.trust, byService.trust ?? {});
  if (targetSqls.content) owned.content = await contentImport.importOwned(targetSqls.content, byService.content ?? {});
  if (targetSqls.messaging) owned.messaging = await messagingImport.importOwned(targetSqls.messaging, byService.messaging ?? {});
  if (targetSqls.work) owned.work = await workImport.importOwned(targetSqls.work, byService.work ?? {});

  if (targetSqls.community) {
    const communityEventIds = new Set((byService.community?.events ?? []).map((e) => String(e.id)));
    const eventSecrets: communityImport.ImportedEventSecret[] = rawEventSecrets
      .filter((s) => communityEventIds.has(String(s.event_id)) && s.secret != null)
      .map((s) => ({ event_id: String(s.event_id), secret: s.secret as Buffer | Uint8Array | string }));
    owned.community = await communityImport.importOwned(targetSqls.community, byService.community ?? {}, {
      ticketKey: secrets.communityTicketKey,
      eventSecrets,
    });
  }

  if (targetSqls.credentials) owned.credentials = await credentialsImport.importOwned(targetSqls.credentials, byService.credentials ?? {});
  if (targetSqls.ranking) owned.ranking = await rankingImport.importOwned(targetSqls.ranking, byService.ranking ?? {});
  if (targetSqls.notify) owned.notify = await notifyImport.importOwned(targetSqls.notify, byService.notify ?? {});

  if (targetSqls.market) {
    // Re-attach raw plaintext webhook secrets onto extracted rows (preserving microsecond timestamps) for sealing under market-webhook-key
    const rawWebhooks = await rawTable("public", "api_webhooks");
    const secretById = new Map(rawWebhooks.map((w) => [String(w.id), w.secret]));
    const webhooksWithSecret = (byService.market?.api_webhooks ?? []).map((w) => {
      const { secret_sealed: _renamedPlain, ...rest } = w;
      return { ...rest, secret: secretById.get(String(w.id)) ?? _renamedPlain };
    });
    const marketData = { ...(byService.market ?? {}), ...(webhooksWithSecret.length > 0 ? { api_webhooks: webhooksWithSecret } : {}) };
    owned.market = await marketImport.importOwned(targetSqls.market, marketData, { webhookKey: secrets.marketWebhookKey });
  }

  if (targetSqls.billing) owned.billing = await billingImport.importOwned(targetSqls.billing, byService.billing ?? {});

  // 5. Populate every service's event-fed copy tables from the owners' imported rows
  const copies: Record<string, Record<string, number>> = {};
  const copyImporters: Record<string, (sql: postgres.Sql, data: Readonly<Record<string, readonly ImportRow[] | undefined>>) => Promise<Record<string, number>>> = {
    identity: identityImport.importCopies,
    people: peopleImport.importCopies,
    content: contentImport.importCopies,
    messaging: messagingImport.importCopies,
    work: workImport.importCopies,
    community: communityImport.importCopies,
    credentials: credentialsImport.importCopies,
    ranking: rankingImport.importCopies,
    notify: notifyImport.importCopies,
    market: marketImport.importCopies,
    billing: billingImport.importCopies,
  };

  for (const [svc, fn] of Object.entries(copyImporters)) {
    const svcSql = targetSqls[svc];
    if (!svcSql) continue;
    copies[svc] = await fn(svcSql, derived.copies[svc] ?? {});
  }

  // 6. Run billing's `entitlements-backfill` once and sync published entitlements to content, credentials, and market
  let backfillSummary = { subjects: 0, published: 0 };
  if (targetSqls.billing) {
    const bf = await billingImport.runEntitlementsBackfill(targetSqls.billing);
    backfillSummary = { subjects: bf.subjects, published: bf.published.length };
    const entRows: ImportRow[] = bf.published.map((r) => ({ subject_id: r.subject_id, key: r.key, value: r.value }));
    if (entRows.length > 0) {
      if (targetSqls.content) {
        const res = await contentImport.importCopies(targetSqls.content, { entitlements: entRows });
        copies.content = { ...copies.content, ...res };
      }
      if (targetSqls.credentials) {
        const res = await credentialsImport.importCopies(targetSqls.credentials, { entitlements: entRows });
        copies.credentials = { ...copies.credentials, ...res };
      }
      if (targetSqls.market) {
        const res = await marketImport.importCopies(targetSqls.market, { entitlements: entRows });
        copies.market = { ...copies.market, ...res };
      }
    }
  }

  // 7. Carry over pg_cron last-run times into platform.schedules & re-queue any pgmq leftovers as platform.jobs
  const schedules = await carryOverSchedules(sourceSql, targetSqls, doc);
  const pgmq = await requeuePgmqLeftovers(sourceSql, targetSqls, doc);

  return {
    durationMs: Date.now() - startedAt,
    auth: {
      users: usersReport,
      totp: totpReport,
      identities: idGoogle.identities,
      personalDomains,
      sanctionMarks,
    },
    owned,
    copies,
    entitlementsBackfill: backfillSummary,
    schedules,
    pgmq,
  };
}
