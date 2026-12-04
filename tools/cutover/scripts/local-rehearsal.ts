/**
 * Local end-to-end cutover rehearsal runner (W14, docs/azure/prd.md §3–§6).
 *
 * Clones the local Supabase 256-table schema (`127.0.0.1:54322/postgres`) into an isolated scratch
 * database `cutover_rehearsal_src` (never touches `postgres` or production!), seeds rich synthetic rows
 * across all 13 services (bcrypt + TOTP accounts, posts/comments, chat, ventures/applications, societies,
 * split society & university events + secrets, Ed25519-signed CVs & Record entries, orgs & webhooks,
 * billing plans/invoices/counters/grants, trust config v1+v2, pgmq leftover, 13 Storage buckets),
 * then executes:
 *   1. Full Rehearsal #1 -> fresh Azure Postgres 17 + live HTTP/2 core-a & core-b hosts (timed freeze -> verified)
 *   2. Full Rehearsal #2 -> second fresh Azure Postgres 17 + live HTTP/2 hosts (timed freeze -> verified)
 *   3. Rollback Rehearsal -> post-cutover Azure writes -> reverse-copy -> unfreeze -> verified back in Supabase
 *
 * Usage: tsx tools/cutover/scripts/local-rehearsal.ts
 */
import { execFileSync } from "node:child_process";
import { createHmac, generateKeyPairSync, randomBytes } from "node:crypto";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import postgres from "postgres";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { createHost, type Host } from "@skilient/host";
import { memoryStore, testing as mediaTesting } from "@skilient/media";
import { createLogger, createSecrets, createUserTokenVerifier, serviceKeysFrom } from "@skilient/platform";
import { createClientFactory, startCall } from "@skilient/platform/client";
import { migrate, PLATFORM_MIGRATIONS, readMigrations } from "@skilient/platform/db";
import { cvEnvelopeOf, generateSigningKey, newCode, recordEnvelopeOf, sign } from "@skilient/credentials/signing/sign";
import { ALL_BUCKETS, memoryBlobTarget, memoryStorageSource, syncStorageFiles } from "../src/file-sync";
import { freezeSupabase, unfreezeSupabase } from "../src/freeze";
import { runCutoverLoad } from "../src/load";
import { runReverseCopy } from "../src/rollback";
import { loadTableMap } from "../src/table-map";
import { verifyCutover } from "../src/verify";
import { MIN_ROWS_PER_TABLE, seedAllMappedTables } from "./seed-all-tables";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "../../..");
const SUPA_BASE_URL = process.env.LOCAL_SUPABASE_DB_URL ?? "postgresql://postgres:postgres@127.0.0.1:54322";
const SCRATCH_DB = "cutover_rehearsal_src";

const GROUPS = {
  "core-a": ["identity", "people", "content", "notify", "trust", "media"],
  "core-b": ["messaging", "work", "ranking", "community", "credentials", "market", "billing"],
} as const;
const SERVICES = [...GROUPS["core-a"], ...GROUPS["core-b"]];

const B32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
function base32Encode(bytes: Uint8Array): string {
  let out = "", buf = 0, bits = 0;
  for (const b of bytes) {
    buf = (buf << 8) | b;
    bits += 8;
    while (bits >= 5) { out += B32[(buf >>> (bits - 5)) & 31]; bits -= 5; }
  }
  if (bits > 0) out += B32[(buf << (5 - bits)) & 31];
  return out;
}
function totpNow(secret: Uint8Array): string {
  const step = Math.floor(Date.now() / 1000 / 30);
  const msg = Buffer.alloc(8);
  msg.writeBigUInt64BE(BigInt(step));
  const mac = createHmac("sha1", secret).update(msg).digest();
  const off = mac[mac.length - 1]! & 0x0f;
  const bin = ((mac[off]! & 0x7f) << 24) | (mac[off + 1]! << 16) | (mac[off + 2]! << 8) | mac[off + 3]!;
  return String(bin % 1_000_000).padStart(6, "0");
}

const docker = (...args: string[]) => execFileSync("docker", args, { encoding: "utf8" }).trim();
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

async function waitFor(what: string, check: () => Promise<boolean>, tries = 60): Promise<void> {
  for (let i = 0; i < tries; i++) {
    try { if (await check()) return; } catch { /* retry */ }
    await sleep(300);
  }
  throw new Error(`${what} never became ready`);
}

interface SeedFixture {
  studentId: string;
  student2Id: string;
  recruiterId: string;
  staffId: string;
  studentEmail: string;
  studentPassword: string;
  studentTotpSecret: Buffer;
  studentTotpBase32: string;
  student2Email: string;
  student2Password: string;
  student2TotpSecret: Buffer;
  student2TotpBase32: string;
  uniId: string;
  orgId: string;
  postId: string;
  socEventId: string;
  uniEventId: string;
  socEventRawSecret: Buffer;
  webhookId: string;
  webhookPlainSecret: string;
  signingKey: ReturnType<typeof generateSigningKey>;
  cvCode: string;
  recordCode: string;
  invoiceId: string;
  storageObjects: { bucket: string; path: string; ownerId: string; mime: string; data: Uint8Array }[];
}

async function createAndSeedSourceDb(): Promise<{ sql: postgres.Sql; fixture: SeedFixture; cleanup: () => Promise<void> }> {
  const admin = postgres(`${SUPA_BASE_URL}/postgres`, { max: 2, onnotice: () => {} });
  // Terminate any stale connections to SCRATCH_DB and recreate cleanly, then clone schema+seed via pg_dump 17
  await admin`select pg_terminate_backend(pid) from pg_stat_activity where datname = ${SCRATCH_DB} and usename = current_user and pid <> pg_backend_pid()`.catch(() => {});
  await admin.unsafe(`drop database if exists ${SCRATCH_DB}`);
  await admin.unsafe(`create database ${SCRATCH_DB}`);
  await admin.end();

  const preSql = postgres(`${SUPA_BASE_URL}/${SCRATCH_DB}`, { max: 2, onnotice: () => {} });
  await preSql.unsafe(`
    create schema if not exists extensions;
    create extension if not exists pgcrypto with schema extensions;
    create extension if not exists pg_trgm with schema extensions;
    create extension if not exists unaccent with schema extensions;
    create extension if not exists btree_gin with schema extensions;
    create extension if not exists "uuid-ossp" with schema extensions;
    create extension if not exists pg_jsonschema with schema extensions;
    create extension if not exists pgmq;
  `);
  const docForQueues = loadTableMap();
  for (const q of docForQueues.queue_map) {
    await preSql`select pgmq.create(${q.queue})`;
  }
  await preSql.end();

  const supaContainer = docker("ps", "--filter", "ancestor=public.ecr.aws/supabase/postgres:17.12.0.000", "--format", "{{.Names}}").split("\n")[0]?.trim();
  if (!supaContainer) throw new Error("Local Supabase Postgres container not found");
  execFileSync(
    "docker",
    [
      "exec",
      supaContainer,
      "sh",
      "-c",
      `pg_dump -U postgres -d postgres --schema=public --schema=private --schema=auth --schema=storage --schema=extensions --schema=pgmq -Fc | pg_restore -U postgres -d ${SCRATCH_DB} --no-owner --no-privileges || true`,
    ],
    { stdio: "pipe" },
  );

  const sql = postgres(`${SUPA_BASE_URL}/${SCRATCH_DB}`, { max: 4, onnotice: () => {} });
  const [clonedRow] = await sql<{ n: string }[]>`
    select count(*)::bigint as n from information_schema.tables where table_schema in ('public', 'private') and table_type = 'BASE TABLE'`;
  if (Number(clonedRow?.n ?? 0) < 250) throw new Error(`Expected >=250 cloned Supabase tables in ${SCRATCH_DB}, got ${clonedRow?.n}`);
  const studentId = "10000000-0000-4000-8000-000000000001";
  const recruiterId = "10000000-0000-4000-8000-000000000002";
  const staffId = "10000000-0000-4000-8000-000000000003";
  const student2Id = "10000000-0000-4000-8000-000000000004";
  const student3Id = "10000000-0000-4000-8000-000000000005";
  const studentEmail = "rehearsal.student@nust.edu.pk";
  const studentPassword = "CutoverRehearsal#2026!";
  const studentTotpSecret = randomBytes(20);
  const studentTotpBase32 = base32Encode(studentTotpSecret);
  const student2Email = "rehearsal.student2@nust.edu.pk";
  const student2Password = "CutoverRehearsal2#2026!";
  const student2TotpSecret = randomBytes(20);
  const student2TotpBase32 = base32Encode(student2TotpSecret);
  const signingKey = generateSigningKey(new Date("2026-11-15T00:00:00Z"));

  // Pick two real seeded HEC universities
  const unis = await sql<{ id: string }[]>`select id::text from public.universities order by (slug like '%nust%') desc, id limit 2`;
  const uniId = unis[0]!.id;
  const uni2Id = unis[1]?.id ?? uniId;
  await sql`update public.universities set live_at = now(), billing_ntn = 'NTN-998877', billing_address = 'Sector H-12, Islamabad' where id = ${uniId}`;
  if (uni2Id !== uniId) {
    await sql`update public.universities set live_at = now(), billing_ntn = 'NTN-776655', billing_address = 'University Road, Lahore' where id = ${uni2Id}`;
  }

  // Insert 5 auth.users with real pgcrypto bcrypt $2a$10$ hashes
  const studentHash = (await sql<{ hash: string }[]>`select extensions.crypt(${studentPassword}, extensions.gen_salt('bf', 10)) as hash`)[0]!.hash;
  const recruiterHash = (await sql<{ hash: string }[]>`select extensions.crypt('Recruiter#2026!', extensions.gen_salt('bf', 10)) as hash`)[0]!.hash;
  const staffHash = (await sql<{ hash: string }[]>`select extensions.crypt('Staff#2026!', extensions.gen_salt('bf', 10)) as hash`)[0]!.hash;
  const student2Hash = (await sql<{ hash: string }[]>`select extensions.crypt(${student2Password}, extensions.gen_salt('bf', 10)) as hash`)[0]!.hash;
  const student3Hash = (await sql<{ hash: string }[]>`select extensions.crypt('Student3#2026!', extensions.gen_salt('bf', 10)) as hash`)[0]!.hash;

  await sql.begin(async (tx) => {
    await tx.unsafe(`set local session_replication_role = 'replica'`);
    await tx`
      insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, created_at, updated_at)
      values
        (${studentId}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', ${studentEmail}, ${studentHash}, now(), now(), now()),
        (${recruiterId}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'recruiter@acme.pk', ${recruiterHash}, now(), now(), now()),
        (${staffId}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'staff@skilient.com', ${staffHash}, now(), now(), now()),
        (${student2Id}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', ${student2Email}, ${student2Hash}, now(), now(), now()),
        (${student3Id}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rehearsal.student3@nust.edu.pk', ${student3Hash}, now(), now(), now())
      on conflict (id) do nothing`;
  });

  await sql`
    insert into auth.mfa_factors (id, user_id, factor_type, status, secret, created_at, updated_at)
    values
      ('20000000-0000-4000-8000-000000000001', ${studentId}, 'totp', 'verified', ${studentTotpBase32}, now(), now()),
      ('20000000-0000-4000-8000-000000000003', ${student2Id}, 'totp', 'verified', ${student2TotpBase32}, now(), now())
    on conflict (id) do nothing`;

  await sql`
    insert into auth.identities (id, provider_id, user_id, identity_data, provider, created_at, updated_at)
    values
      ('20000000-0000-4000-8000-000000000002', 'google-sub-rehearsal-1', ${studentId}, '{"sub":"google-sub-rehearsal-1"}'::jsonb, 'google', now(), now()),
      ('20000000-0000-4000-8000-000000000004', 'google-sub-rehearsal-2', ${student2Id}, '{"sub":"google-sub-rehearsal-2"}'::jsonb, 'google', now(), now())
    on conflict do nothing`;

  // Ensure profiles & onboarding_state exist and are complete (with nullable columns populated!)
  await sql`
    insert into public.profiles (user_id, username, full_name, role, university_id, department, graduation_year, onboarding_complete, visibility, status, availability, city, remote_ok, bio)
    values
      (${studentId}, 'rehearsal_student', 'Ayesha Khan', 'student', ${uniId}, 'Computer Science', 2027, true, 'global', 'active', array['internship'], 'Islamabad', true, 'Rehearsal student 1 bio'),
      (${recruiterId}, 'rehearsal_recruiter', 'Bilal Ahmed', 'recruiter', null, null, null, true, 'global', 'active', '{}', 'Lahore', false, 'Rehearsal recruiter bio'),
      (${staffId}, 'rehearsal_staff', 'Ops Reviewer', 'student', ${uniId}, 'Software Engineering', 2026, true, 'global', 'active', '{}', 'Islamabad', false, 'Rehearsal staff bio'),
      (${student2Id}, 'rehearsal_student2', 'Zainab Tariq', 'student', ${uniId}, 'Electrical Engineering', 2027, true, 'global', 'active', array['full_time'], 'Rawalpindi', true, 'Rehearsal student 2 bio'),
      (${student3Id}, 'rehearsal_student3', 'Hamza Raza', 'student', ${uni2Id}, 'Data Science', 2028, true, 'global', 'active', array['internship'], 'Lahore', true, 'Rehearsal student 3 bio')
    on conflict (user_id) do update set
      username = excluded.username, full_name = excluded.full_name, role = excluded.role,
      university_id = excluded.university_id, department = excluded.department,
      graduation_year = excluded.graduation_year, onboarding_complete = true,
      availability = excluded.availability, city = excluded.city, remote_ok = excluded.remote_ok,
      bio = excluded.bio`;

  await sql`
    insert into public.onboarding_state (user_id, role, step, completed_at)
    values (${studentId}, 'student', 5, now()), (${recruiterId}, 'recruiter', 5, now()), (${staffId}, 'student', 5, now()), (${student2Id}, 'student', 5, now()), (${student3Id}, 'student', 5, now())
    on conflict (user_id) do update set step = 5, completed_at = now()`;

  await sql`
    insert into public.staff_roles (user_id, role, granted_by)
    values (${staffId}, 'super_admin', ${staffId}), (${student2Id}, 'moderator', ${staffId})
    on conflict do nothing`;

  // Content: 2 posts + nested comment reply
  const postId = "30000000-0000-4000-8000-000000000001";
  const post2Id = "30000000-0000-4000-8000-000000000002";
  const c1Id = "30000000-0000-4000-8000-000000000011";
  const c2Id = "30000000-0000-4000-8000-000000000012";
  await sql`
    insert into public.posts (id, author_id, type, body, audience, university_id)
    values
      (${postId}, ${studentId}, 'general', 'Cutover rehearsal post body 1', 'global', ${uniId}),
      (${post2Id}, ${student2Id}, 'general', 'Cutover rehearsal post body 2', 'global', ${uniId})`;
  await sql`
    insert into public.post_comments (id, post_id, parent_id, author_id, body)
    values (${c1Id}, ${postId}, null, ${studentId}, 'Parent comment'),
           (${c2Id}, ${postId}, ${c1Id}, ${staffId}, 'Reply comment')`;

  // Messaging: 2 DM threads + reply messages
  const threadId = "31000000-0000-4000-8000-000000000001";
  const thread2Id = "31000000-0000-4000-8000-000000000002";
  const m1Id = "31000000-0000-4000-8000-000000000011";
  const m2Id = "31000000-0000-4000-8000-000000000012";
  await sql`
    insert into public.chat_threads (id, type, dm_key)
    values (${threadId}, 'dm', ${`${studentId}:${staffId}`}),
           (${thread2Id}, 'dm', ${`${studentId}:${student2Id}`})`;
  await sql`
    insert into public.chat_thread_members (thread_id, user_id)
    values (${threadId}, ${studentId}), (${threadId}, ${staffId}), (${thread2Id}, ${studentId}), (${thread2Id}, ${student2Id})`;
  await sql`
    insert into public.chat_messages (id, thread_id, sender_id, body, reply_to_id)
    values (${m1Id}, ${threadId}, ${studentId}, 'Hello from rehearsal', null),
           (${m2Id}, ${threadId}, ${staffId}, 'Reply from rehearsal', ${m1Id})`;

  // Work: 2 ventures + 2 applications + 2 messages (tests thread_id -> application_id rename!)
  const ventureId = "32000000-0000-4000-8000-000000000001";
  const venture2Id = "32000000-0000-4000-8000-000000000002";
  const appId = "32000000-0000-4000-8000-000000000010";
  const app2Id = "32000000-0000-4000-8000-000000000011";
  await sql`
    insert into public.ventures (id, type, owner_id, university_id, title, description, status, visibility)
    values
      (${ventureId}, 'project', ${studentId}, ${uniId}, 'Rehearsal Venture 1', 'Testing W14 cutover import end to end', 'in_progress', 'public'),
      (${venture2Id}, 'project', ${student2Id}, ${uniId}, 'Rehearsal Venture 2', 'Second venture for full-table coverage', 'in_progress', 'public')`;
  await sql`
    insert into public.venture_members (venture_id, user_id, team_role)
    values (${ventureId}, ${studentId}, 'lead'), (${venture2Id}, ${student2Id}, 'lead')
    on conflict do nothing`;
  await sql`
    insert into public.application_threads (id, venture_id, candidate_id, owner_id, status, message)
    values
      (${appId}, ${ventureId}, ${staffId}, ${studentId}, 'accepted', 'Would love to collaborate!'),
      (${app2Id}, ${venture2Id}, ${student3Id}, ${student2Id}, 'pending', 'Excited to help on venture 2!')`;
  await sql`
    insert into public.application_messages (id, thread_id, sender_id, body)
    overriding system value
    values
      (1001, ${appId}, ${staffId}, 'Application message rename test 1'),
      (1002, ${app2Id}, ${student3Id}, 'Application message rename test 2')`;

  // Community + Market split events & secrets (>= 2 society events AND >= 2 university events!)
  const socId = "33000000-0000-4000-8000-000000000001";
  const soc2Id = "33000000-0000-4000-8000-000000000002";
  const socEventId = "33000000-0000-4000-8000-000000000010";
  const socEvent2Id = "33000000-0000-4000-8000-000000000011";
  const uniEventId = "33000000-0000-4000-8000-000000000020";
  const uniEvent2Id = "33000000-0000-4000-8000-000000000021";
  const socEventRawSecret = randomBytes(32);
  const socEvent2RawSecret = randomBytes(32);
  const uniEventRawSecret = randomBytes(32);
  await sql`
    insert into public.societies (id, university_id, name, name_key, slug, category, about, status, created_by)
    values
      (${socId}, ${uniId}, 'Rehearsal CS Society', 'rehearsal cs society', 'rehearsal-cs-society', 'technology', 'Society 1 created for the W14 cutover rehearsal end-to-end test.', 'verified', ${studentId}),
      (${soc2Id}, ${uniId}, 'Rehearsal AI Club', 'rehearsal ai club', 'rehearsal-ai-club', 'technology', 'Society 2 created for the W14 cutover rehearsal end-to-end test.', 'verified', ${student2Id})`;
  await sql`
    insert into public.society_members (society_id, user_id, role)
    values (${socId}, ${studentId}, 'president'), (${soc2Id}, ${student2Id}, 'president')`;
  await sql`
    insert into public.events (id, university_id, society_id, created_by, type, scope, title, description, location, starts_at, ends_at, status)
    values
      (${socEventId}, ${uniId}, ${socId}, ${studentId}, 'workshop', 'university', 'Society Workshop 1', 'Society event 1 for split test', 'Main Auditorium', now() + interval '2 days', now() + interval '2 days 2 hours', 'published'),
      (${socEvent2Id}, ${uniId}, ${soc2Id}, ${student2Id}, 'workshop', 'university', 'Society Workshop 2', 'Society event 2 for split test', 'CS Lab 2', now() + interval '4 days', now() + interval '4 days 2 hours', 'published'),
      (${uniEventId}, ${uniId}, null, ${staffId}, 'talk', 'university', 'Uni Talk 1', 'University event 1 for split test', 'Seminar Hall A', now() + interval '3 days', now() + interval '3 days 1 hour', 'published'),
      (${uniEvent2Id}, ${uniId}, null, ${staffId}, 'talk', 'university', 'Uni Talk 2', 'University event 2 for split test', 'Seminar Hall B', now() + interval '5 days', now() + interval '5 days 1 hour', 'published')`;
  await sql`
    insert into private.event_secrets (event_id, secret)
    values (${socEventId}, ${socEventRawSecret}), (${socEvent2Id}, ${socEvent2RawSecret}), (${uniEventId}, ${uniEventRawSecret})`;

  // Credentials: retire any existing local key so we test importing BOTH retired + active signing keys (>= 2 keys)!
  await sql`update public.signing_keys set retired_at = now() where retired_at is null`;
  await sql`
    insert into public.signing_keys (key_id, public_key, created_at)
    values (${signingKey.keyId}, ${signingKey.publicKey}, now())`;
  const cvCode = newCode();
  const cvCode2 = newCode();
  const recordCode = newCode();
  const recordCode2 = newCode();
  const issuedAt = new Date("2026-11-20T12:00:00Z");
  const issuedAt2 = new Date("2026-11-21T12:00:00Z");
  const expiresAt = new Date("2027-11-20T12:00:00Z");
  const cvSnapshot1 = { full_name: "Ayesha Khan", university: "NUST", skills: [{ name: "TypeScript", level: 3 }] };
  const cvSnapshot2 = { full_name: "Ayesha Khan", university: "NUST", skills: [{ name: "TypeScript", level: 4 }] };
  const cvSig1 = sign(cvEnvelopeOf({ code: cvCode, key_id: signingKey.keyId, issued_at: issuedAt, expires_at: expiresAt, snapshot: cvSnapshot1 }), signingKey.privateKey);
  const cvSig2 = sign(cvEnvelopeOf({ code: cvCode2, key_id: signingKey.keyId, issued_at: issuedAt2, expires_at: expiresAt, snapshot: cvSnapshot2 }), signingKey.privateKey);
  const cv1Id = "34000000-0000-4000-8000-000000000001";
  const cv2Id = "34000000-0000-4000-8000-000000000003";
  await sql`
    insert into public.cv_records (id, user_id, version, code, key_id, snapshot, content_hash, snapshot_hash, signature, source, issued_at, expires_at, superseded_by)
    values
      (${cv2Id}, ${studentId}, 2, ${cvCode2}, ${signingKey.keyId}, ${sql.json(cvSnapshot2)}, ${cvSig2.hash}, ${cvSig2.hash}, ${cvSig2.signature}, 'on_demand', ${issuedAt2.toISOString()}, ${expiresAt.toISOString()}, null),
      (${cv1Id}, ${studentId}, 1, ${cvCode}, ${signingKey.keyId}, ${sql.json(cvSnapshot1)}, ${cvSig1.hash}, ${cvSig1.hash}, ${cvSig1.signature}, 'first', ${issuedAt.toISOString()}, ${expiresAt.toISOString()}, ${cv2Id})`;

  const rec1Id = "34000000-0000-4000-8000-000000000002";
  const rec2Id = "34000000-0000-4000-8000-000000000004";
  const recPayload1 = { title: "Rehearsal Venture Completion", role: "Lead" };
  const recPayload2 = { title: "Rehearsal Venture Completion (Corrected)", role: "Lead" };
  const recSig1 = sign(recordEnvelopeOf({ code: recordCode, key_id: signingKey.keyId, signed_at: issuedAt, payload: recPayload1 }), signingKey.privateKey);
  const recSig2 = sign(recordEnvelopeOf({ code: recordCode2, key_id: signingKey.keyId, signed_at: issuedAt2, payload: recPayload2 }), signingKey.privateKey);
  await sql.begin(async (tx) => {
    await tx.unsafe(`set local session_replication_role = 'replica'`);
    await tx`
      insert into public.record_entries (id, user_id, kind, title, issuer_type, issuer_id, issuer_name, source, source_id, occurred_on, payload, code, key_id, envelope_hash, signature, signed_at, status, supersedes, superseded_by)
      values
        (${rec1Id}, ${studentId}, 'venture_completed', 'Rehearsal Venture Completion', 'skilient', null, 'Skilient', 'venture', ${ventureId}, '2026-11-19', ${sql.json(recPayload1)}, ${recordCode}, ${signingKey.keyId}, ${recSig1.hash}, ${recSig1.signature}, ${issuedAt.toISOString()}, 'superseded', null, ${rec2Id}),
        (${rec2Id}, ${studentId}, 'venture_completed', 'Rehearsal Venture Completion (Corrected)', 'skilient', null, 'Skilient', 'venture', ${ventureId}, '2026-11-19', ${sql.json(recPayload2)}, ${recordCode2}, ${signingKey.keyId}, ${recSig2.hash}, ${recSig2.signature}, ${issuedAt2.toISOString()}, 'sealed', ${rec1Id}, null)`;
  });

  // Trust: earlier config version (v1 + v2)
  await sql`
    insert into public.platform_config (key, version, value, reason, staff_id, effective_at, created_at)
    values ('portals.enabled', 2, '{"recruiter": true, "university": true}'::jsonb, 'W14 rehearsal config v2', ${staffId}, now(), now())
    on conflict (key, version) do update set value = excluded.value`;

  // Market: 2 orgs + 2 webhooks with plaintext secrets (must be sealed under market-webhook-key!)
  const orgId = "35000000-0000-4000-8000-000000000001";
  const org2Id = "35000000-0000-4000-8000-000000000002";
  const webhookId = "35000000-0000-4000-8000-000000000010";
  const webhook2Id = "35000000-0000-4000-8000-000000000011";
  const webhookPlainSecret = "whsec_rehearsal_plaintext_secret_32bytes_ok";
  await sql`
    insert into public.organizations (id, name, slug, domain, website, industry, size, city, signer_role, status, province, billing_ntn, billing_address, created_by)
    values
      (${orgId}, 'Acme Rehearsal Labs', 'acme-rehearsal', 'acme.pk', 'https://acme.pk', 'software', '11-50', 'Lahore', 'Engineering Lead', 'verified', 'Punjab', 'NTN-445566', 'Gulberg III, Lahore', ${recruiterId}),
      (${org2Id}, 'Indus Systems Studio', 'indus-rehearsal', 'indus.pk', 'https://indus.pk', 'software', '11-50', 'Karachi', 'Hiring Manager', 'verified', 'Sindh', 'NTN-667788', 'Clifton, Karachi', ${recruiterId})`;
  await sql`
    insert into public.org_members (org_id, user_id, role)
    values (${orgId}, ${recruiterId}, 'admin'), (${org2Id}, ${student3Id}, 'admin')`;
  await sql`
    insert into public.api_webhooks (id, org_id, url, secret, events, created_by)
    values
      (${webhookId}, ${orgId}, 'https://hooks.acme.pk/skilient', ${webhookPlainSecret}, array['application.created'], ${recruiterId}),
      (${webhook2Id}, ${org2Id}, 'https://hooks.indus.pk/skilient', 'whsec_rehearsal_plaintext_secret_2_32bytes', array['contact.accepted'], ${recruiterId})`;

  // Billing: gapless invoice_counters + invoice + entitlement grant
  const invoiceId = "36000000-0000-4000-8000-000000000001";
  await sql`
    insert into public.invoice_counters (series, year, last)
    values ('SKL', 2026, 42)
    on conflict (series, year) do update set last = 42`;
  await sql`
    insert into public.invoices (id, number, kind, series, subject_type, subject_id, purpose, lines, subtotal, tax_total, total, currency, status, bill_to, seller, live, content_hash, issued_at)
    values (${invoiceId}, 'SKL-2026-000042', 'invoice', 'SKL', 'org', ${orgId}, 'subscription', '[{"description":"Starter","amount":15000}]'::jsonb, 15000, 2400, 17400, 'PKR', 'paid', '{"name":"Acme Rehearsal Labs"}'::jsonb, '{"name":"Skilient"}'::jsonb, true, repeat('a', 64), now())`;
  await sql`
    insert into public.entitlement_grants (id, subject_type, subject_id, key, value, source, reason, starts_at)
    values
      ('36000000-0000-4000-8000-000000000002', 'user', ${studentId}, 'cv.pdf_export', 'true'::jsonb, 'admin', 'W14 cutover test grant 1', now() - interval '1 hour'),
      ('36000000-0000-4000-8000-000000000003', 'user', ${student2Id}, 'cv.pdf_export', 'true'::jsonb, 'admin', 'W14 cutover test grant 2', now() - interval '1 hour')`;

  // Ranking + Notify
  await sql`
    insert into public.ranking_scores (user_id, formula_version, components, proof, momentum, adjustments, total, ranked, tier, computed_at, published_at)
    values
      (${studentId}, 1, '{"work":150,"skills":120}'::jsonb, 380, 40.5, 0, 420.5, true, 'flare', now(), now()),
      (${student2Id}, 1, '{"work":110,"skills":90}'::jsonb, 260, 25.0, 0, 285.0, true, 'spark', now(), now())`;
  await sql`
    insert into public.notifications (id, user_id, actor_id, type, entity_type, entity_id, data)
    values
      ('37000000-0000-4000-8000-000000000001', ${studentId}, ${staffId}, 'friend_request', 'profile', ${staffId}, '{}'::jsonb),
      ('37000000-0000-4000-8000-000000000002', ${student2Id}, ${studentId}, 'friend_request', 'profile', ${studentId}, '{}'::jsonb)`;

  // Seed >= 2 valid rows in EVERY remaining mapped/split public & private table (Review Item 3a)!
  const seedSummary = await seedAllMappedTables(sql, {
    userIds: [studentId, recruiterId, staffId, student2Id, student3Id],
    uniIds: [uniId, uni2Id],
    orgIds: [orgId, org2Id],
    socIds: [socId, soc2Id],
    ventureIds: [ventureId, venture2Id],
    postIds: [postId, post2Id],
    socEventIds: [socEventId, socEvent2Id],
    uniEventIds: [uniEventId, uniEvent2Id],
    signingKeyId: signingKey.keyId,
  });
  if (seedSummary.errors.length > 0) {
    throw new Error(`seedAllMappedTables had ${seedSummary.errors.length} error(s):\n${seedSummary.errors.join("\n")}`);
  }
  console.log(JSON.stringify({ seedAllMappedTables: seedSummary }));

  // Enqueue 1 pgmq leftover message (tests pgmq -> platform.jobs carry-over!)
  await sql`select pgmq.send('link_previews', '{"post_id":"30000000-0000-4000-8000-000000000001","url":"https://skilient.com"}'::jsonb)`;

  // 26 storage objects (2 in every one of the 13 buckets!)
  const storageObjects = ALL_BUCKETS.flatMap((bucket, idx) =>
    [0, 1].map((copy) => {
      const ext = bucket === "cv-exports" ? "pdf" : "webp";
      const owner = copy === 0 ? studentId : student2Id;
      const sub =
        bucket === "event-receipts"
          ? `${copy === 0 ? socEventId : socEvent2Id}/${owner}/${owner}.${ext}`
          : `${owner}/10000000-0000-4000-8000-000000000${copy + 1}${String(idx).padStart(2, "0")}.${ext}`;
      return {
        bucket,
        path: sub,
        ownerId: owner,
        mime: ext === "pdf" ? "application/pdf" : "image/webp",
        data: new Uint8Array(Buffer.from(`rehearsal-file-${idx}-${copy}-${bucket}`)),
      };
    }),
  );

  return {
    sql,
    fixture: {
      studentId, student2Id, recruiterId, staffId,
      studentEmail, studentPassword, studentTotpSecret, studentTotpBase32,
      student2Email, student2Password, student2TotpSecret, student2TotpBase32,
      uniId, orgId, postId, socEventId, uniEventId, socEventRawSecret, webhookId, webhookPlainSecret,
      signingKey, cvCode, recordCode, invoiceId, storageObjects,
    },
    cleanup: async () => {
      await sql.end({ timeout: 2 }).catch(() => {});
      const dropAdmin = postgres(`${SUPA_BASE_URL}/postgres`, { max: 1, onnotice: () => {} });
      await dropAdmin`select pg_terminate_backend(pid) from pg_stat_activity where datname = ${SCRATCH_DB} and usename = current_user and pid <> pg_backend_pid()`.catch(() => {});
      await dropAdmin.unsafe(`drop database if exists ${SCRATCH_DB}`).catch(() => {});
      await dropAdmin.end().catch(() => {});
    },
  };
}

async function runSingleRehearsal(label: string, sourceSql: postgres.Sql, fixture: SeedFixture, pgPort: number, coreAPort: number, coreBPort: number) {
  const containerName = `skl-w14-reh-${randomBytes(3).toString("hex")}`;
  const pgPassword = randomBytes(16).toString("base64url");
  docker("run", "-d", "--rm", "--name", containerName, "-p", `127.0.0.1:${pgPort}:5432`, "-e", `POSTGRES_PASSWORD=${pgPassword}`, "-e", "POSTGRES_DB=skilient",
    "postgres:17-alpine", "-c", "max_connections=200", "-c", "fsync=off", "-c", "synchronous_commit=off");

  const admin = postgres(`postgres://postgres:${pgPassword}@127.0.0.1:${pgPort}/skilient`, { max: 4, onnotice: () => {} });
  const targetSqls: Record<string, postgres.Sql> = {};
  const hosts: Host[] = [];

  try {
    await waitFor(`${label} target postgres`, async () => (await admin`select 1 as ok`)[0]?.ok === 1);
    await admin`revoke all on schema public from public`;
    await migrate(admin, "platform", readMigrations(PLATFORM_MIGRATIONS));

    const env = process.env;
    for (const svc of SERVICES) {
      const role = `svc_${svc}`;
      const pwd = randomBytes(16).toString("base64url");
      await admin.unsafe(`create role ${role} login password '${pwd}' noinherit`);
      await admin.unsafe(`create schema ${svc}`);
      await admin.unsafe(`grant usage on schema ${svc} to ${role}`);
      await admin.unsafe(`grant svc to ${role} with inherit true`);
      await migrate(admin, svc, readMigrations(join(ROOT, "services", svc, "migrations")));
      const url = `postgres://${role}:${pwd}@127.0.0.1:${pgPort}/skilient`;
      env[`DB_URL_${svc.toUpperCase()}`] = url;
      targetSqls[svc] = postgres(url, { max: 4, onnotice: () => {} });
    }

    const totpKey = randomBytes(32);
    const communityTicketKey = randomBytes(32);
    const marketWebhookKey = randomBytes(32);
    const serviceTokenKey = randomBytes(32).toString("base64url");
    const { privateKey } = generateKeyPairSync("ed25519");
    const idJwk = JSON.stringify({ ...privateKey.export({ format: "jwk" }), kid: "reh1", alg: "EdDSA", use: "sig" });

    Object.assign(env, {
      SKILIENT_ENV: "rehearsal",
      SECRET_SERVICE_TOKEN_KEY: serviceTokenKey,
      SECRET_LOG_HASH_KEY: randomBytes(16).toString("hex"),
      IDENTITY_SIGNING_KIDS: "reh1",
      SECRET_IDENTITY_SIGNING_KEY_REH1: idJwk,
      SECRET_IDENTITY_REFRESH_PEPPER: randomBytes(32).toString("base64url"),
      SECRET_IDENTITY_TOTP_KEY: totpKey.toString("base64url"),
      SECRET_CREDENTIALS_SIGNING_KEY: JSON.stringify({ key_id: fixture.signingKey.keyId, private_key: fixture.signingKey.privateKey }),
      SECRET_CREDENTIALS_EXPORT_SECRET: randomBytes(32).toString("base64url"),
      SECRET_COMMUNITY_TICKET_KEY: communityTicketKey.toString("base64url"),
      SECRET_WORK_GITHUB_TOKEN_KEY: randomBytes(32).toString("base64url"),
      SECRET_MARKET_WEBHOOK_KEY: marketWebhookKey.toString("base64url"),
      SECRET_BILLING_SIMULATED_SECRET: randomBytes(32).toString("base64url"),
      USER_TOKEN_JWKS_URL: `http://127.0.0.1:${coreAPort + 1}/.well-known/jwks.json`,
      CORE_A_URL: `http://127.0.0.1:${coreAPort}`,
      CORE_B_URL: `http://127.0.0.1:${coreBPort}`,
    });

    const blobStore = memoryStore();
    mediaTesting.store = blobStore;

    // ---- TIMED CUTOVER WINDOW: T+0 freeze -> load -> file sync -> verify ----
    const windowStart = Date.now();
    const freeze = await freezeSupabase(sourceSql);
    const load = await runCutoverLoad({
      sourceSql,
      targetSqls,
      secrets: { totpKey, communityTicketKey, marketWebhookKey },
    });
    const fileSync = await syncStorageFiles({
      source: memoryStorageSource(fixture.storageObjects),
      target: memoryBlobTarget(blobStore),
      mediaSql: targetSqls.media!,
    });

    // 1. Static verification BEFORE live workers start mutating tables (PRD §5 T+25: row counts, checksums, gate parity, files, Ed25519 signatures)
    const q = (s: string) => `"${s}"`;
    const [cfgVersions] = await targetSqls.trust!.unsafe<{ n: string }[]>(`select count(*)::bigint as n from ${q("trust")}.${q("config")} where key = 'portals.enabled'`);
    const [counter] = await targetSqls.billing!.unsafe<{ last: number }[]>(`select last from ${q("billing")}.${q("invoice_counters")} where series = 'SKL' and year = 2026`);
    const [pgmqJobs] = await targetSqls.content!.unsafe<{ n: string }[]>(`select count(*)::bigint as n from platform.jobs where owner = 'svc_content' and kind = 'link-preview'`);

    const staticVerify = await verifyCutover({
      sourceSql,
      targetSqls,
      files: { manifest: fileSync.manifest, target: memoryBlobTarget(blobStore) },
    });
    if (!staticVerify.ok) {
      throw new Error(`${label} FAILED static verification:\n${staticVerify.failures.join("\n")}`);
    }
    // Hard assertion (Review Item 3a): fail if ANY mapped/split table has 0 rows (or < MIN_ROWS_PER_TABLE) on either side!
    const underPopulated = staticVerify.tables.filter(
      (t) => t.sourceCount < MIN_ROWS_PER_TABLE || t.targetCount < MIN_ROWS_PER_TABLE,
    );
    if (underPopulated.length > 0) {
      throw new Error(
        `${label} FAILED non-empty table check (${underPopulated.length} table(s) below ${MIN_ROWS_PER_TABLE} rows):\n` +
          underPopulated.map((t) => `  ${t.source} -> ${t.target}: source=${t.sourceCount} target=${t.targetCount}`).join("\n"),
      );
    }
    if (Number(cfgVersions?.n ?? 0) < 2) throw new Error(`${label}: expected >=2 portals.enabled config versions, got ${cfgVersions?.n}`);
    if (counter?.last !== 42) throw new Error(`${label}: expected invoice_counters last=42, got ${counter?.last}`);
    if (Number(pgmqJobs?.n ?? 0) < 1) throw new Error(`${label}: expected pgmq leftover re-queued as platform.jobs`);

    // Negative full-column checksum check (Review Item 2c): mutate a non-key mapped column on target and prove verifyCutover catches it!
    const fullDoc = loadTableMap();
    const postsOnlyMap = {
      ...fullDoc,
      tables: fullDoc.tables.filter((t) => t.source === "public.posts"),
    };
    const [origPost] = await targetSqls.content!.unsafe<{ body: string }[]>(
      `select body from ${q("content")}.${q("posts")} where id = $1`,
      [fixture.postId],
    );
    await targetSqls.content!.unsafe(
      `update ${q("content")}.${q("posts")} set body = 'TAMPERED_NON_KEY_COLUMN' where id = $1`,
      [fixture.postId],
    );
    const tamperedVerify = await verifyCutover({
      sourceSql,
      targetSqls: { content: targetSqls.content! },
      tableMap: postsOnlyMap,
    });
    await targetSqls.content!.unsafe(
      `update ${q("content")}.${q("posts")} set body = $1 where id = $2`,
      [origPost!.body, fixture.postId],
    );
    if (tamperedVerify.ok || !tamperedVerify.failures.some((f) => f.includes("full-column checksum mismatch"))) {
      throw new Error(`${label}: verifyCutover FAILED to catch non-key column mutation on posts.body`);
    }

    // 2. Boot live HTTP/2 core-a & core-b hosts on the imported database for live RPC smoke + 2FA sign-in + CV/Record verification!
    const logger = createLogger({ level: "error", write: () => {} });
    const secrets = createSecrets({ env });
    const keys = serviceKeysFrom(serviceTokenKey);
    const users = createUserTokenVerifier(new URL(env["USER_TOKEN_JWKS_URL"]!));
    const database = (svc: string) => postgres(env[`DB_URL_${svc.toUpperCase()}`]!, { max: 4, onnotice: () => {} });
    const resolveUrl = (svc: string) => ((GROUPS["core-a"] as readonly string[]).includes(svc) ? env["CORE_A_URL"] : env["CORE_B_URL"]);

    for (const [group, port] of [["core-a", coreAPort], ["core-b", coreBPort]] as const) {
      const host = await createHost({
        services: GROUPS[group], instance: `reh-${group}`, keys, users,
        logHashKey: env["SECRET_LOG_HASH_KEY"]!, logger, secrets, resolveUrl, database,
      });
      await host.listen(port, { http1Port: port + 1, hostname: "127.0.0.1" });
      hosts.push(host);
    }
    await waitFor(`${label} jwks`, async () => (await fetch(env["USER_TOKEN_JWKS_URL"]!)).ok);

    // Live RPC clients for PRD §3 verification (2FA sign-in + CV/Record code verification)
    const factory = createClientFactory({
      caller: "web",
      keys,
      serviceName: (typeName) => typeName.split(".")[1]!.replace(/_/g, "-"),
      resolveUrl,
    });
    const idClient = factory.client(IdentityService);
    const credClient = factory.client(CredentialsService);

    const liveVerify = await verifyCutover({
      sourceSql,
      targetSqls: { credentials: targetSqls.credentials! },
      tableMap: { ...loadTableMap(), tables: [] },
      verifyCodes: async (codes) => {
        const errs: string[] = [];
        for (const c of codes) {
          if (c.kind === "cv") {
            const res = await credClient.verifyCv({ code: c.code }, startCall());
            if (!res.found) errs.push(`RPC verifyCv(${c.code}) returned found=false`);
          } else {
            const res = await credClient.verifyRecordEntry({ code: c.code }, startCall());
            if (!res.json) errs.push(`RPC verifyRecordEntry(${c.code}) returned empty json`);
          }
        }
        return errs;
      },
      signInCheck: {
        accounts: [
          { email: fixture.studentEmail, password: fixture.studentPassword, totpSecretBase32: fixture.studentTotpBase32 },
          { email: fixture.student2Email, password: fixture.student2Password, totpSecretBase32: fixture.student2TotpBase32 },
        ],
        runner: async (acc) => {
          try {
            const signIn = await idClient.signInPassword(
              { email: acc.email, password: acc.password, deviceHash: "a".repeat(64), ipHash: "1".repeat(64), userAgent: "W14-Rehearsal/1.0" },
              startCall(),
            );
            const at = signIn.session?.accessToken;
            if (!at) return { ok: false, error: "missing accessToken" };
            const isSecond = acc.email === fixture.student2Email;
            const code = totpNow(isSecond ? fixture.student2TotpSecret : fixture.studentTotpSecret);
            const factorId = isSecond ? "20000000-0000-4000-8000-000000000003" : "20000000-0000-4000-8000-000000000001";
            const verified = await idClient.verifyTotp(
              { factorId, code },
              startCall({ userToken: at }),
            );
            if (!verified.session?.accessToken) return { ok: false, error: "2FA step-up failed" };
            return { ok: true };
          } catch (err) {
            return { ok: false, error: err instanceof Error ? err.message : String(err) };
          }
        },
      },
    });
    const totalMs = Date.now() - windowStart;

    if (!liveVerify.ok) {
      throw new Error(`${label} FAILED live verification:\n${[...liveVerify.failures, ...liveVerify.codes.failures, ...liveVerify.signIns.failures].join("\n")}`);
    }

    const verify = {
      ...staticVerify,
      codes: liveVerify.codes,
      signIns: liveVerify.signIns,
    };

    const tablesWithRows = verify.tables.filter((t) => t.sourceCount > 0 && t.targetCount > 0).length;
    const emptyTables = verify.tables.filter((t) => t.sourceCount === 0 || t.targetCount === 0).length;
    const totalSourceRows = verify.tables.reduce((acc, t) => acc + t.sourceCount, 0);
    const totalTargetRows = verify.tables.reduce((acc, t) => acc + t.targetCount, 0);
    const totalColumnsChecked = verify.tables.reduce((acc, t) => acc + t.columnsChecked, 0);

    console.log(JSON.stringify({
      rehearsal: label,
      ok: true,
      totalWindowMs: totalMs,
      tablesVerified: verify.tables.length,
      tablesWithRows,
      emptyTables,
      totalSourceRows,
      totalTargetRows,
      totalColumnsChecked,
      nonKeyMutationDetected: true,
      gateParityOk: verify.gateParity.ok,
      filesVerified: verify.files.checked,
      codesVerified: { cv: verify.codes.cvChecked, record: verify.codes.recordChecked },
      signInsVerified: { total: verify.signIns.checked, withTwoFactor: verify.signIns.withTwoFactor },
      entitlementsBackfilled: load.entitlementsBackfill,
      pgmqRequeued: load.pgmq.requeued,
      freezeRolesRevoked: freeze.rolesRevoked,
    }));

    return {
      totalMs,
      verify,
      freeze,
      runRollbackCheck: async () => {
        // Write a post-cutover row on Azure target (new post + new application_message) and reverse-copy to Supabase!
        const postCutoverId = "40000000-0000-4000-8000-000000000099";
        const newAppMsgId = 1003;
        const appId = "32000000-0000-4000-8000-000000000010";
        const since = new Date(Date.now() - 1000);
        await targetSqls.content!.unsafe(
          `insert into ${q("content")}.${q("posts")} (id, author_id, type, body, audience, university_id, created_at)
           values ($1, $2, 'general', 'Post-cutover Azure write for rollback test', 'global', $3, now())`,
          [postCutoverId, fixture.studentId, fixture.uniId],
        );
        await targetSqls.work!.unsafe(
          `insert into ${q("work")}.${q("application_messages")} (id, application_id, sender_id, body, created_at)
           overriding system value
           values ($1, $2, $3, 'Post-cutover app message', now())`,
          [newAppMsgId, appId, fixture.staffId],
        );

        const rb = await runReverseCopy({ azureSqls: targetSqls, supabaseSql: sourceSql, since });
        const unfreeze = await unfreezeSupabase(sourceSql);
        const [backPost] = await sourceSql<{ body: string }[]>`select body from public.posts where id = ${postCutoverId}`;
        const [backMsg] = await sourceSql<{ thread_id: string; body: string }[]>`select thread_id::text, body from public.application_messages where id = ${newAppMsgId}`;
        if (backPost?.body !== "Post-cutover Azure write for rollback test") throw new Error("rollback failed: post missing in Supabase");
        if (backMsg?.thread_id !== appId) throw new Error("rollback failed: application_messages thread_id reverse rename failed");
        console.log(JSON.stringify({
          rehearsal: "rollback",
          ok: true,
          durationMs: rb.durationMs,
          tablesProcessed: rb.tablesProcessed,
          totalRowsCopied: rb.totalRowsCopied,
          rolesRestored: unfreeze.rolesRestored,
        }));
      },
      close: async () => {
        for (const h of hosts.reverse()) await Promise.race([h.close().catch(() => {}), sleep(3000)]);
        await Promise.all(Object.values(targetSqls).map((s) => s.end({ timeout: 2 }).catch(() => {})));
        await admin.end({ timeout: 2 }).catch(() => {});
        try { docker("rm", "-f", containerName); } catch { /* gone */ }
      },
    };
  } catch (err) {
    for (const h of hosts.reverse()) await Promise.race([h.close().catch(() => {}), sleep(3000)]);
    await Promise.all(Object.values(targetSqls).map((s) => s.end({ timeout: 2 }).catch(() => {})));
    await admin.end({ timeout: 2 }).catch(() => {});
    try { docker("rm", "-f", containerName); } catch { /* gone */ }
    throw err;
  }
}

async function main() {
  loadTableMap();
  const src = await createAndSeedSourceDb();
  try {
    // Rehearsal 1
    const r1 = await runSingleRehearsal("rehearsal-1", src.sql, src.fixture, 55442, 18280, 18290);
    await r1.close();
    await unfreezeSupabase(src.sql);

    // Rehearsal 2 + Rollback rehearsal
    const r2 = await runSingleRehearsal("rehearsal-2", src.sql, src.fixture, 55443, 18380, 18390);
    try {
      await r2.runRollbackCheck();
    } finally {
      await r2.close();
    }
  } finally {
    await src.cleanup();
  }
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
