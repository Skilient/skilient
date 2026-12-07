import type postgres from "postgres";

/** The newest published agreement version, or 0 (`private.current_agreement_version`). */
export async function currentAgreementVersion(db: postgres.Sql | postgres.TransactionSql): Promise<number> {
  const [row] = await db<{ v: number | null }[]>`
    select max(version) as v from identity.agreement_versions where published_at is not null and published_at <= now()`;
  return row?.v ?? 0;
}

/** The newest published agreement with its text (the agreement and terms pages). One trip. */
export async function currentAgreement(db: postgres.Sql | postgres.TransactionSql): Promise<{ version: number; title: string; summary_md: string; body_md: string } | null> {
  const [row] = await db<{ version: number; title: string; summary_md: string; body_md: string }[]>`
    select version, title, summary_md, body_md from identity.agreement_versions
     where published_at is not null and published_at <= now() order by version desc limit 1`;
  return row ?? null;
}

/** Staff roles for many users in one round trip (`private.staff_roles_of`, batched). */
export async function staffRolesOf(db: postgres.Sql, userIds: readonly string[]): Promise<Map<string, string[]>> {
  const rows = await db<{ user_id: string; roles: string[] }[]>`
    select user_id::text, array_agg(role order by role) as roles from identity.staff_roles
     where user_id = any(${[...userIds]}::uuid[]) group by user_id`;
  return new Map(rows.map((r) => [r.user_id, r.roles]));
}

/** `private.mfa_backup_codes_remaining`. */
export async function backupCodesRemaining(db: postgres.Sql, userId: string): Promise<number> {
  const [row] = await db<{ n: number }[]>`
    select count(*)::int as n from identity.mfa_backup_codes where user_id = ${userId} and used_at is null`;
  return row!.n;
}

/** The user's recent security events for Settings → Security: newest first, at most 20, no IP hashes. */
export async function recentSecurityEvents(db: postgres.Sql, userId: string) {
  return db<{ kind: string; at: string; user_agent: string | null; method: string | null; new_device: boolean }[]>`
    select kind, created_at::text as at, user_agent, meta ->> 'method' as method, coalesce((meta ->> 'new_device')::boolean, false) as new_device
      from identity.security_events where user_id = ${userId} order by created_at desc limit 20`;
}

/** The user's verified authenticators (never the secrets). */
export async function verifiedAuthenticators(db: postgres.Sql, userId: string) {
  return db<{ id: string; created_at: string; verified_at: string | null }[]>`
    select id::text, created_at::text, verified_at::text from identity.totp_factors
     where user_id = ${userId} and status = 'verified' order by created_at`;
}

/** The user's active (unrevoked) sessions for Settings → Security (UX-089): newest activity first, at most 20. */
export async function activeSessions(db: postgres.Sql, userId: string) {
  return db<{ id: string; user_agent: string | null; created_at: string; last_seen_at: string }[]>`
    select id::text, user_agent, created_at::text, last_seen_at::text from identity.sessions
     where user_id = ${userId} and revoked_at is null
     order by last_seen_at desc limit 20`;
}

/** MyAccount: the caller's own address and whether a password is set. One trip. */
export async function myAccount(db: postgres.Sql | postgres.TransactionSql, userId: string): Promise<{ email: string; has_password: boolean } | null> {
  const [row] = await db<{ email: string; has_password: boolean }[]>`
    select u.email, exists (select 1 from identity.password_credentials p where p.user_id = u.id) as has_password
      from identity.users u where u.id = ${userId}`;
  return row ?? null;
}

/** Every public email provider's domain (PersonalEmailDomains: web's signup directory): one trip. */
export async function allPersonalDomains(db: postgres.Sql | postgres.TransactionSql): Promise<string[]> {
  const rows = await db<{ domain: string }[]>`select domain from identity.personal_email_domains order by domain limit 1000`;
  return rows.map((r) => r.domain);
}

/** Which of these domains are public email providers' (CheckEmailDomains, decision 2026-11-25 W2 Q7): one trip. */
export async function personalDomains(db: postgres.Sql | postgres.TransactionSql, domains: readonly string[]): Promise<Set<string>> {
  const rows = await db<{ domain: string }[]>`
    select domain from identity.personal_email_domains where domain = any(${[...domains]}::text[])`;
  return new Set(rows.map((r) => r.domain));
}

/**
 * For each account: its address, whether it is confirmed, and whether a ban is in force now (credentials: the CV's
 * address and eligibility, the Record's claims by email hash; cv_eligible and record_waiting_count read auth.users).
 * One query.
 */
export async function emailsOf(db: postgres.Sql, userIds: readonly string[]): Promise<{ user_id: string; email: string; confirmed: boolean; banned: boolean; two_factor: boolean }[]> {
  const rows = await db<{ user_id: string; email: string; confirmed: boolean; banned: boolean; two_factor: boolean }[]>`
    select u.id::text as user_id, u.email, u.email_confirmed_at is not null as confirmed,
           coalesce(u.banned_until > now(), false) as banned,
           exists (select 1 from identity.totp_factors f where f.user_id = u.id and f.status = 'verified') as two_factor
      from identity.users u where u.id = any(${[...userIds]}::uuid[])`;
  return [...rows];
}

/**
 * For each address: the confirmed account holding it, and the universities whose email domains include its domain
 * (community's check-in by email: `check_in_email` read auth.users and university_domains). One query.
 */
export async function resolveEmails(db: postgres.Sql, emails: readonly string[]): Promise<{ email: string; user_id: string | null; university_ids: string[] }[]> {
  const rows = await db<{ email: string; user_id: string | null; university_ids: string[] }[]>`
    select e.email, u.id::text as user_id,
           coalesce((select array_agg(distinct d.university_id::text) from identity.allowed_domains d
                      where d.domain = lower(substring(e.email from '@([^@]+)$'))), '{}') as university_ids
      from unnest(${[...emails]}::text[]) as e(email)
      left join identity.users u on u.email = e.email and u.email_confirmed_at is not null`;
  return [...rows];
}
