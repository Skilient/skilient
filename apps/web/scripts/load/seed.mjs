#!/usr/bin/env node
/**
 * W15 Azure load-test seeder (docs/load-test.md, docs/azure/prd.md).
 *
 * Ports the load seeder completely off Supabase onto direct Postgres (`postgres` client) against
 * the Azure multi-schema layout (`identity`, `people`, `content`, `messaging`, `work`, `community`,
 * `credentials`, `ranking`, `market`). Every schema write executes inside a transaction under
 * `SET LOCAL ROLE svc_<schema>` so default-deny forced RLS is honored on Azure Postgres Flexible
 * Server and zero cross-schema queries are ever issued.
 *
 * Safety guard: refuses everything unless `SKILIENT_ENV === "preview"` AND `DB_NAME === "load"`
 * (and `DATABASE_URL`, if set, targets `/load` on a non-production host).
 *
 * Env:
 *   Required:
 *     SKILIENT_ENV=preview
 *     DB_NAME=load (or PGDATABASE=load)
 *     LOAD_PASSWORD
 *     DATABASE_URL  OR  PGHOST/PGDATABASE/PGUSER/PGPASSWORD (or DB_HOST/DB_NAME/DB_ADMIN_USER/DB_ADMIN_PASSWORD)
 *   Optional:
 *     FIXTURES_PATH (/tmp/fixtures.json; falls back to LOAD_FIXTURES)
 *     IDENTITY_SIGNING_PRIVATE_KEY (or IDENTITY_SIGNING_KEY_JWK) + IDENTITY_SIGNING_KID  -> pre-mints 2h Ed25519 JWTs
 *     COMMUNITY_TICKET_KEY (32-byte base64url AES-256-GCM key matching Key Vault `community-ticket-key`)
 *     CREDENTIALS_SIGNING_KEY (JSON `{"key_id":"cv-...","private_key":"<pkcs8-b64>"}`)
 *     LOAD_USERS (5000), LOAD_DOMAIN (nutech.edu.pk), LOAD_SOCIETIES (10), LOAD_EVENTS (120),
 *     LOAD_POSTS (20000), LOAD_VENTURES (300), LOAD_IDEAS (120), LOAD_RECORD_FOCUS (1000),
 *     LOAD_TOKEN_TTL_SECONDS (7200), LOAD_FIXTURE_POSTS (500)
 */
import { createHash } from "node:crypto";
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";
import postgres from "postgres";
import {
  DEFAULT_ACCESS_TOKEN_TTL_SECONDS,
  DEFAULT_LOAD_DOMAIN,
  checkTarget,
  commentUuid,
  credentialsPublicKeyOf,
  departmentHash,
  deterministicCredentialsSigningKey,
  deterministicRecordCode,
  dmKey,
  dmMessageUuid,
  eventSessionUuid,
  eventTicketTypeUuid,
  eventUuid,
  hashLoadPassword,
  ideaCommentUuid,
  ideaUuid,
  loadUsername,
  mintLoadAccessToken,
  officerEmail,
  officerUsername,
  officerUuid,
  pairOf,
  pastEventUuid,
  pick,
  postUuid,
  recordEntryUuid,
  sealEventTicketSecret,
  seeded,
  signRecordEnvelope,
  societyUuid,
  studentEmail,
  studentUuid,
  threadUuid,
  universityUuid,
  ventureRoleUuid,
  ventureUuid,
} from "./lib.mjs";

const log = (step, fields = {}) => console.log(JSON.stringify({ job: "load.seed", step, ...fields }));

function requireEnv(name, fallback) {
  const v = process.env[name] ?? fallback;
  if (v === undefined || v === "") throw new Error(`${name} is required`);
  return v;
}

const DB_NAME = process.env.DB_NAME ?? process.env.PGDATABASE ?? "";
const DB_HOST = process.env.PGHOST ?? process.env.DB_HOST ?? "";
const DATABASE_URL = process.env.DATABASE_URL ?? "";

// 1. Strict safety guard BEFORE opening any DB connection.
const refusal = checkTarget({
  env: process.env.SKILIENT_ENV,
  dbName: DB_NAME,
  databaseUrl: DATABASE_URL || undefined,
  host: DB_HOST || undefined,
  resourceGroup: process.env.AZURE_RESOURCE_GROUP,
  allowLocalTest: process.env.LOAD_ALLOW_LOCAL_TEST === "1",
});
if (refusal) {
  console.error(`seed: refused: ${refusal}`);
  process.exit(2);
}

const PASSWORD = requireEnv("LOAD_PASSWORD");
const USERS = Number(requireEnv("LOAD_USERS", "5000"));
const DOMAIN = requireEnv("LOAD_DOMAIN", DEFAULT_LOAD_DOMAIN).toLowerCase();
const SOCIETIES = Number(requireEnv("LOAD_SOCIETIES", "10"));
const EVENTS = Number(requireEnv("LOAD_EVENTS", "120"));
const POSTS = Number(requireEnv("LOAD_POSTS", "20000"));
const VENTURES = Number(requireEnv("LOAD_VENTURES", "300"));
const IDEAS = Number(requireEnv("LOAD_IDEAS", "120"));
const RECORD_FOCUS = Math.min(USERS, Number(requireEnv("LOAD_RECORD_FOCUS", "1000")));
const FIXTURES_PATH = process.env.FIXTURES_PATH ?? process.env.LOAD_FIXTURES ?? "/tmp/fixtures.json";
// Default to 2h so 15-30m beta/launch/busy/stress-1k runs never expire preminted JWTs mid-test.
const TOKEN_TTL = Number(requireEnv("LOAD_TOKEN_TTL_SECONDS", "7200"));
const FIXTURE_POSTS = Math.min(POSTS, Number(requireEnv("LOAD_FIXTURE_POSTS", "500")));

function connectDb() {
  const opts = { max: 8, onnotice: () => undefined, prepare: false };
  if (DATABASE_URL) return postgres(DATABASE_URL, opts);

  const host = process.env.PGHOST ?? process.env.DB_HOST;
  const database = process.env.PGDATABASE ?? process.env.DB_NAME;
  const username = process.env.PGUSER ?? process.env.DB_ADMIN_USER;
  const password = process.env.PGPASSWORD ?? process.env.DB_ADMIN_PASSWORD;
  const port = Number(process.env.PGPORT ?? "5432");
  if (!host || !database || !username) {
    throw new Error("set DATABASE_URL or PGHOST/PGDATABASE/PGUSER/PGPASSWORD (or DB_HOST/DB_NAME/DB_ADMIN_USER/DB_ADMIN_PASSWORD)");
  }
  const isLocal = host === "127.0.0.1" || host === "localhost" || host === "::1";
  const sslMode = process.env.PGSSLMODE ?? (isLocal ? "disable" : "require");
  return postgres({
    ...opts,
    host,
    port,
    database,
    username,
    password,
    ssl: sslMode === "disable" ? false : "require",
  });
}

const sql = connectDb();

const SEED_SERVICES = [
  "identity",
  "people",
  "content",
  "messaging",
  "work",
  "community",
  "credentials",
  "ranking",
  "market",
];

/**
 * On Postgres 16/17 (including Azure Flexible Server), the password admin (`skilprevadmin`) holds
 * `ADMIN OPTION` on roles it created (`svc_*`) without `SET` membership by default. Grant `SET`
 * (with `INHERIT FALSE`, matching `packages/host/src/migrate-all.ts`) idempotently before any
 * `SET LOCAL ROLE svc_<service>` transaction.
 */
async function ensureServiceRoleGrants() {
  const granted = [];
  for (const service of SEED_SERVICES) {
    const role = `svc_${service}`;
    const [row] = await sql`select pg_has_role(current_user, ${role}, 'SET') as can_set`;
    if (row?.can_set) continue;
    try {
      await sql.unsafe(`grant "${role}" to current_user with inherit false, set true`);
      granted.push(role);
    } catch (err) {
      const [recheck] = await sql`select pg_has_role(current_user, ${role}, 'SET') as can_set`;
      if (!recheck?.can_set) throw err;
    }
  }
  if (granted.length > 0) {
    log("role_grants", { granted });
  }
}

/** Runs a transaction as `svc_<service>` so default-deny forced RLS allows writes to that schema only. */
async function inService(service, fn) {
  const role = `svc_${service}`;
  return sql.begin(async (tx) => {
    await tx.unsafe(`set local role ${role}`);
    return fn(tx);
  });
}

/** Yields slices of size `n` without allocating extra copies of the full array. */
function* chunks(items, n) {
  for (let i = 0; i < items.length; i += n) yield items.slice(i, i + n);
}

const DEPARTMENTS = [
  "Computer Science",
  "Software Engineering",
  "Electrical Engineering",
  "Data Science",
  "Business",
];

const POST_BODIES = [
  "Shipped the timetable planner's export today. Feedback welcome.",
  "Looking for a designer for our FYP. Figma and some React would be ideal.",
  "Notes from the data structures workshop are up on the venture page.",
  "Anyone else preparing for the ICPC regional? Practice set on Saturday.",
  "First pull request merged into an open-source project. Small, but it counts.",
  "Our society's induction round opens next week. Five roles this term.",
];

const COMMENT_BODIES = [
  "Nice work, sharing this with my lab group.",
  "Which stack did you use for the backend?",
  "Count me in for Saturday practice!",
  "Super clean write-up, thanks for posting.",
];

const VENTURE_TITLES = [
  "Timetable planner",
  "Campus marketplace",
  "Lab inventory",
  "Bus tracker",
  "Library seat finder",
  "Study group matcher",
  "Hostel mess menu",
  "Exam countdown",
];

const IDEA_TITLES = [
  "Campus shuttle live tracker",
  "Peer past-paper archive",
  "Open-source attendance helper",
  "FYP advisor matching board",
  "Lab equipment booking calendar",
  "Hostel laundry queue notifier",
  "Society budget transparency ledger",
  "Cross-campus hackathon team finder",
];

const SOCIETY_CATEGORIES = ["technology", "business", "debating", "arts", "sports", "community"];
const EVENT_TYPES = ["talk", "workshop", "hackathon", "competition"];

const SEARCH_TERMS = [
  "load_000",
  "Timetable",
  "Campus",
  "Computer Science",
  "Software Engineering",
  "Lab inventory",
  "Study group",
  "Load Society",
  "shuttle",
  "React",
];

function resolveTicketKey() {
  const raw = process.env.COMMUNITY_TICKET_KEY;
  if (raw) {
    const buf = Buffer.from(raw.trim(), "base64url");
    if (buf.length !== 32) throw new Error("COMMUNITY_TICKET_KEY must decode to 32 bytes (base64url)");
    return { key: buf, configured: true };
  }
  log("warn", { message: "COMMUNITY_TICKET_KEY unset; using deterministic fallback key for community.event_secrets" });
  return {
    key: createHash("sha256").update("skilient-load:fallback-community-ticket-key", "utf8").digest(),
    configured: false,
  };
}

function resolveCredentialsSigningKey() {
  const raw = process.env.CREDENTIALS_SIGNING_KEY;
  if (raw) {
    const parsed = JSON.parse(raw);
    if (!parsed?.key_id || !parsed?.private_key) {
      throw new Error("CREDENTIALS_SIGNING_KEY must be JSON { key_id, private_key }");
    }
    return {
      keyId: parsed.key_id,
      privateKey: parsed.private_key,
      publicKey: credentialsPublicKeyOf(parsed.private_key),
      configured: true,
    };
  }
  const fallback = deterministicCredentialsSigningKey();
  log("warn", {
    message: "CREDENTIALS_SIGNING_KEY unset; using deterministic load signing key for sealed Record entries",
    key_id: fallback.keyId,
  });
  return { ...fallback, configured: false };
}

async function main() {
  const started = Date.now();
  const rand = seeded(13);

  await ensureServiceRoleGrants();

  // -------------------------------------------------------------------------
  // 0. Reference data: university + domain + agreement version
  // -------------------------------------------------------------------------
  const { universityId, universityName, liveAt } = await inService("people", async (tx) => {
    const [existing] = await tx`
      select u.id::text as id, u.name, u.live_at
        from people.university_domains d
        join people.universities u on u.id = d.university_id
       where d.domain = ${DOMAIN}
       limit 1`;
    if (existing) {
      const [updated] = await tx`
        update people.universities
           set live_at = coalesce(live_at, now() - interval '30 days')
         where id = ${existing.id}::uuid
        returning live_at`;
      return { universityId: existing.id, universityName: existing.name, liveAt: updated.live_at };
    }
    const id = universityUuid(DOMAIN);
    const name = DOMAIN === "nutech.edu.pk" ? "National University of Technology (NUTECH)" : `Load University (${DOMAIN})`;
    const slug = DOMAIN.split(".")[0].replace(/[^a-z0-9]+/g, "-") || "load-uni";
    const [uni] = await tx`
      insert into people.universities (id, name, slug, city, province, live_at)
      values (${id}::uuid, ${name}, ${slug}, 'Islamabad', 'ICT', now() - interval '30 days')
      on conflict (slug) do update set live_at = coalesce(people.universities.live_at, now() - interval '30 days')
      returning id::text as id, name, live_at`;
    await tx`
      insert into people.university_domains (university_id, domain, kind, source)
      values (${uni.id}::uuid, ${DOMAIN}, 'both', 'hec_seed')
      on conflict (university_id, domain) do nothing`;
    return { universityId: uni.id, universityName: uni.name, liveAt: uni.live_at };
  });

  const agreementVersion = await inService("identity", async (tx) => {
    await tx`
      insert into identity.allowed_domains (domain, university_id, kind, university_live_at)
      values (${DOMAIN}, ${universityId}::uuid, 'both', ${liveAt})
      on conflict (domain, university_id) do update
        set kind = 'both', university_live_at = excluded.university_live_at, updated_at = now()`;
    const [ver] = await tx`
      select version from identity.agreement_versions where published_at is not null order by version desc limit 1`;
    if (ver) return ver.version;
    await tx`
      insert into identity.agreement_versions (version, title, summary_md, body_md, published_at)
      values (1, 'Skilient Community Agreement', 'Load-test community agreement.', 'Synthetic agreement for load testing.', now() - interval '30 days')
      on conflict (version) do update set published_at = coalesce(identity.agreement_versions.published_at, now() - interval '30 days')`;
    return 1;
  });
  log("reference", { domain: DOMAIN, universityId, agreementVersion });

  // -------------------------------------------------------------------------
  // 1. Deterministic account catalog + single Argon2id password hash
  // -------------------------------------------------------------------------
  const existingUsers = await inService("identity", (tx) =>
    tx`select id::text as id, email from identity.users where email like 'load-%'`,
  );
  const existingByEmail = new Map(existingUsers.map((r) => [r.email, r.id]));

  const students = [];
  for (let i = 1; i <= USERS; i++) {
    const email = studentEmail(i, DOMAIN);
    const username = loadUsername(i);
    const department = pick(DEPARTMENTS, i - 1);
    students.push({
      index: i,
      userId: existingByEmail.get(email) ?? studentUuid(i),
      email,
      username,
      handle: username,
      fullName: `Load Student ${i}`,
      department,
      departmentHash: departmentHash(department),
      graduationYear: 2026 + ((i - 1) % 4),
      campus: "Main Campus",
      isOfficer: false,
    });
  }

  const officers = [];
  for (let s = 1; s <= SOCIETIES * 2; s++) {
    const email = officerEmail(s, DOMAIN);
    const username = officerUsername(s);
    const department = pick(DEPARTMENTS, s - 1);
    const societyIndex = Math.floor((s - 1) / 2);
    officers.push({
      index: s,
      userId: existingByEmail.get(email) ?? officerUuid(s),
      email,
      username,
      handle: username,
      fullName: `Load Officer ${s}`,
      department,
      departmentHash: departmentHash(department),
      graduationYear: 2026 + ((s - 1) % 4),
      campus: "Main Campus",
      societyIndex,
      societyId: societyUuid(societyIndex + 1),
      societySlug: `load-society-${societyIndex + 1}`,
      role: s % 2 === 1 ? "president" : "officer",
      isOfficer: true,
    });
  }

  const everyone = [...students, ...officers];
  const passwordHash = await hashLoadPassword(PASSWORD);
  const accountCreatedAt = new Date(Date.now() - 30 * 86_400_000);

  // Seed identity.* (batched 500 rows/tx)
  for (const batch of chunks(everyone, 500)) {
    await inService("identity", async (tx) => {
      const userRows = batch.map((u) => ({
        id: u.userId,
        email: u.email,
        email_confirmed_at: accountCreatedAt,
        role: "student",
        token_version: 0,
        created_at: accountCreatedAt,
      }));
      await tx`
        insert into identity.users ${tx(userRows, "id", "email", "email_confirmed_at", "role", "token_version", "created_at")}
        on conflict (id) do update
          set email_confirmed_at = coalesce(identity.users.email_confirmed_at, excluded.email_confirmed_at),
              updated_at = now()`;

      const credRows = batch.map((u) => ({
        user_id: u.userId,
        hash: passwordHash,
        algorithm: "argon2id",
        imported: false,
      }));
      await tx`
        insert into identity.password_credentials ${tx(credRows, "user_id", "hash", "algorithm", "imported")}
        on conflict (user_id) do update
          set hash = excluded.hash, algorithm = 'argon2id', updated_at = now()`;

      const factRows = batch.map((u) => ({
        user_id: u.userId,
        has_profile: true,
        role: "student",
        university_id: universityId,
        onboarding_complete: true,
        onboarding_step: 6,
        status: "active",
      }));
      await tx`
        insert into identity.profile_facts ${tx(factRows, "user_id", "has_profile", "role", "university_id", "onboarding_complete", "onboarding_step", "status")}
        on conflict (user_id) do update
          set has_profile = true,
              university_id = excluded.university_id,
              onboarding_complete = true,
              onboarding_step = 6,
              status = 'active',
              updated_at = now()`;

      const acceptRows = batch.map((u) => ({ user_id: u.userId, version: agreementVersion }));
      await tx`
        insert into identity.agreement_acceptances ${tx(acceptRows, "user_id", "version")}
        on conflict do nothing`;
    });
  }
  log("identity", { students: students.length, officers: officers.length });

  // -------------------------------------------------------------------------
  // 2. Skills catalog + profiles & cross-service member copies
  // -------------------------------------------------------------------------
  const availableSkills = await inService("work", (tx) =>
    tx`select id, name, category from work.skills where retired_at is null order by id limit 12`,
  );

  for (const batch of chunks(everyone, 500)) {
    await inService("people", async (tx) => {
      const profileRows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        university_id: universityId,
        email_domain: DOMAIN,
        full_name: u.fullName,
        username: u.username,
        department: u.department,
        campus: u.campus,
        graduation_year: u.graduationYear,
        bio: `${u.department} student at ${universityName}.`,
        visibility: "university",
        onboarding_complete: true,
        status: "active",
      }));
      await tx`
        insert into people.profiles ${tx(
          profileRows,
          "user_id",
          "role",
          "university_id",
          "email_domain",
          "full_name",
          "username",
          "department",
          "campus",
          "graduation_year",
          "bio",
          "visibility",
          "onboarding_complete",
          "status",
        )}
        on conflict (user_id) do update
          set full_name = excluded.full_name,
              username = excluded.username,
              department = excluded.department,
              campus = excluded.campus,
              graduation_year = excluded.graduation_year,
              onboarding_complete = true,
              status = 'active'`;

      const onboardRows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        step: 6,
        completed_at: accountCreatedAt,
      }));
      await tx`
        insert into people.onboarding_state ${tx(onboardRows, "user_id", "role", "step", "completed_at")}
        on conflict (user_id) do update
          set step = 6, completed_at = coalesce(people.onboarding_state.completed_at, excluded.completed_at)`;

      const tourRows = batch.map((u) => ({
        user_id: u.userId,
        tour_id: "student",
        step: 0,
        skipped_at: accountCreatedAt,
      }));
      await tx`
        insert into people.tour_progress ${tx(tourRows, "user_id", "tour_id", "step", "skipped_at")}
        on conflict do nothing`;

      if (availableSkills.length >= 2) {
        const skillRows = [];
        for (const u of batch) {
          const s1 = pick(availableSkills, u.index);
          const s2 = pick(availableSkills, u.index + 3);
          skillRows.push({ user_id: u.userId, skill_id: s1.id, skill_label: s1.name, level: 2 + (u.index % 2) });
          if (s2.id !== s1.id) {
            skillRows.push({ user_id: u.userId, skill_id: s2.id, skill_label: s2.name, level: 2 });
          }
        }
        await tx`
          insert into people.skill_levels ${tx(skillRows, "user_id", "skill_id", "skill_label", "level")}
          on conflict (user_id, skill_id) do nothing`;
      }
    });

    await inService("work", async (tx) => {
      const memberRows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        university_id: universityId,
        department_hash: u.departmentHash,
        graduation_year: u.graduationYear,
        visibility: "university",
        status: "active",
        onboarding_complete: true,
      }));
      await tx`
        insert into work.members ${tx(
          memberRows,
          "user_id",
          "role",
          "university_id",
          "department_hash",
          "graduation_year",
          "visibility",
          "status",
          "onboarding_complete",
        )}
        on conflict (user_id) do update
          set university_id = excluded.university_id,
              department_hash = excluded.department_hash,
              graduation_year = excluded.graduation_year,
              onboarding_complete = true,
              status = 'active',
              updated_at = now()`;

      if (availableSkills.length >= 2) {
        const skillRows = [];
        for (const u of batch) {
          const s1 = pick(availableSkills, u.index);
          const s2 = pick(availableSkills, u.index + 3);
          skillRows.push({
            user_id: u.userId,
            skill_id: s1.id,
            level: 2 + (u.index % 2),
            active_days: 10 + (u.index % 20),
            lines: 200 + (u.index % 400),
            hits: 5,
            repos: 2,
            last_used_at: accountCreatedAt,
            l2_at: accountCreatedAt,
          });
          if (s2.id !== s1.id) {
            skillRows.push({
              user_id: u.userId,
              skill_id: s2.id,
              level: 2,
              active_days: 7,
              lines: 150,
              hits: 4,
              repos: 1,
              last_used_at: accountCreatedAt,
              l2_at: accountCreatedAt,
            });
          }
        }
        await tx`
          insert into work.user_skills ${tx(
            skillRows,
            "user_id",
            "skill_id",
            "level",
            "active_days",
            "lines",
            "hits",
            "repos",
            "last_used_at",
            "l2_at",
          )}
          on conflict (user_id, skill_id) do nothing`;
      }
    });

    await inService("content", async (tx) => {
      const memberRows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        university_id: universityId,
        department_hash: u.departmentHash,
        graduation_year: u.graduationYear,
        visibility: "university",
        status: "active",
        onboarding_complete: true,
        account_created_at: accountCreatedAt,
      }));
      await tx`
        insert into content.members ${tx(
          memberRows,
          "user_id",
          "role",
          "university_id",
          "department_hash",
          "graduation_year",
          "visibility",
          "status",
          "onboarding_complete",
          "account_created_at",
        )}
        on conflict (user_id) do update
          set university_id = excluded.university_id,
              department_hash = excluded.department_hash,
              graduation_year = excluded.graduation_year,
              onboarding_complete = true,
              status = 'active',
              updated_at = now()`;

      if (availableSkills.length >= 2) {
        const skillRows = [];
        for (const u of batch) {
          const s1 = pick(availableSkills, u.index);
          const s2 = pick(availableSkills, u.index + 3);
          skillRows.push({ user_id: u.userId, skill_id: s1.id, level: 2 + (u.index % 2) });
          if (s2.id !== s1.id) skillRows.push({ user_id: u.userId, skill_id: s2.id, level: 2 });
        }
        await tx`
          insert into content.user_skills ${tx(skillRows, "user_id", "skill_id", "level")}
          on conflict (user_id, skill_id) do nothing`;
      }
    });

    await inService("messaging", async (tx) => {
      const rows = batch.map((u) => ({
        user_id: u.userId,
        university_id: universityId,
        visibility: "university",
        read_receipts: true,
        status: "active",
        dm_policy: "university",
        show_active: true,
      }));
      await tx`
        insert into messaging.profiles ${tx(rows, "user_id", "university_id", "visibility", "read_receipts", "status", "dm_policy", "show_active")}
        on conflict (user_id) do update
          set university_id = excluded.university_id,
              status = 'active',
              updated_at = now()`;
    });

    await inService("community", async (tx) => {
      const rows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        university_id: universityId,
        department_hash: u.departmentHash,
        graduation_year: u.graduationYear,
        status: "active",
        onboarding_complete: true,
        joined_at: accountCreatedAt,
      }));
      await tx`
        insert into community.members ${tx(
          rows,
          "user_id",
          "role",
          "university_id",
          "department_hash",
          "graduation_year",
          "status",
          "onboarding_complete",
          "joined_at",
        )}
        on conflict (user_id) do update
          set university_id = excluded.university_id,
              department_hash = excluded.department_hash,
              graduation_year = excluded.graduation_year,
              onboarding_complete = true,
              status = 'active',
              updated_at = now()`;
    });

    await inService("ranking", async (tx) => {
      const memberRows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        university_id: universityId,
        department_hash: u.departmentHash,
        graduation_year: u.graduationYear,
        status: "active",
        onboarding_complete: true,
        leaderboard_opt_out: false,
      }));
      await tx`
        insert into ranking.members ${tx(
          memberRows,
          "user_id",
          "role",
          "university_id",
          "department_hash",
          "graduation_year",
          "status",
          "onboarding_complete",
          "leaderboard_opt_out",
        )}
        on conflict (user_id) do update
          set university_id = excluded.university_id,
              onboarding_complete = true,
              status = 'active',
              updated_at = now()`;

      if (availableSkills.length >= 2) {
        const skillRows = [];
        for (const u of batch) {
          const s1 = pick(availableSkills, u.index);
          const s2 = pick(availableSkills, u.index + 3);
          skillRows.push({ user_id: u.userId, skill_id: s1.id, level: 2 + (u.index % 2), category: s1.category, label: s1.name });
          if (s2.id !== s1.id) {
            skillRows.push({ user_id: u.userId, skill_id: s2.id, level: 2, category: s2.category, label: s2.name });
          }
        }
        await tx`
          insert into ranking.user_skills ${tx(skillRows, "user_id", "skill_id", "level", "category", "label")}
          on conflict (user_id, skill_id) do nothing`;
      }

      const nowTs = new Date();
      const scoreRows = batch.map((u) => {
        const proof = 50 + (u.index % 350);
        const momentum = 20 + (u.index % 100);
        const total = proof + momentum;
        const tier = total >= 350 ? "flare" : total >= 150 ? "spark" : "raw";
        const percentile = Number(((u.index % 100) / 100).toFixed(4));
        return {
          user_id: u.userId,
          formula_version: 2,
          components: tx.json({ work: proof, momentum, skills: 40 }),
          proof,
          momentum,
          adjustments: 0,
          total,
          ranked: true,
          tier,
          tier_met: tier,
          percentile,
          momentum_peak: momentum,
          held: false,
          held_total: null,
          computed_at: nowTs,
          published_at: nowTs,
        };
      });
      await tx`
        insert into ranking.ranking_scores ${tx(
          scoreRows,
          "user_id",
          "formula_version",
          "components",
          "proof",
          "momentum",
          "adjustments",
          "total",
          "ranked",
          "tier",
          "tier_met",
          "percentile",
          "momentum_peak",
          "held",
          "held_total",
          "computed_at",
          "published_at",
        )}
        on conflict (user_id) do nothing`;
    });

    await inService("market", async (tx) => {
      const memberRows = batch.map((u) => ({
        user_id: u.userId,
        role: "student",
        university_id: universityId,
        department_hash: u.departmentHash,
        graduation_year: u.graduationYear,
        visibility: "university",
        status: "active",
        onboarding_complete: true,
        recruiter_visible: false,
      }));
      await tx`
        insert into market.members ${tx(
          memberRows,
          "user_id",
          "role",
          "university_id",
          "department_hash",
          "graduation_year",
          "visibility",
          "status",
          "onboarding_complete",
          "recruiter_visible",
        )}
        on conflict (user_id) do update
          set university_id = excluded.university_id,
              department_hash = excluded.department_hash,
              graduation_year = excluded.graduation_year,
              onboarding_complete = true,
              status = 'active',
              updated_at = now()`;
    });
  }
  log("profiles_and_copies", { accounts: everyone.length, skillsCatalog: availableSkills.length });

  // -------------------------------------------------------------------------
  // 3. Friendships (~14 per student: chat partner + 7 random edges each)
  // -------------------------------------------------------------------------
  const pairSet = new Set();
  const addFriendship = (a, b) => {
    if (a === b) return;
    pairSet.add(a < b ? `${a}|${b}` : `${b}|${a}`);
  };
  for (let n = 1; n <= USERS; n++) {
    const me = students[n - 1].userId;
    const partner = students[pairOf(n, USERS) - 1].userId;
    addFriendship(me, partner);
    for (let k = 0; k < 7; k++) {
      addFriendship(me, students[Math.floor(rand() * USERS)].userId);
    }
  }
  const friendRows = [...pairSet].map((p) => {
    const [user_id_a, user_id_b] = p.split("|");
    return { user_id_a, user_id_b };
  });

  const insertFriendships = {
    people: (tx, batch) => tx`insert into people.friendships ${tx(batch, "user_id_a", "user_id_b")} on conflict do nothing`,
    content: (tx, batch) => tx`insert into content.friendships ${tx(batch, "user_id_a", "user_id_b")} on conflict do nothing`,
    messaging: (tx, batch) => tx`insert into messaging.friendships ${tx(batch, "user_id_a", "user_id_b")} on conflict do nothing`,
    community: (tx, batch) => tx`insert into community.friendships ${tx(batch, "user_id_a", "user_id_b")} on conflict do nothing`,
    ranking: (tx, batch) => tx`insert into ranking.friendships ${tx(batch, "user_id_a", "user_id_b")} on conflict do nothing`,
  };
  for (const [svc, insertBatch] of Object.entries(insertFriendships)) {
    for (const batch of chunks(friendRows, 2000)) {
      await inService(svc, (tx) => insertBatch(tx, batch));
    }
  }
  log("friendships", { pairs: friendRows.length });

  // -------------------------------------------------------------------------
  // 4. Deterministic DM threads & initial messages for k6 chat pairs
  // -------------------------------------------------------------------------
  const chatPairs = [];
  for (let n = 1; n <= USERS; n++) {
    const p = pairOf(n, USERS);
    if (n < p) {
      const a = students[n - 1];
      const b = students[p - 1];
      const key = dmKey(a.userId, b.userId);
      const id = threadUuid(a.userId, b.userId);
      chatPairs.push({ indexA: n, indexB: p, userA: a.userId, userB: b.userId, dmKey: key, threadId: id });
    }
  }

  const dmInitTime = new Date(Date.now() - 3_600_000);
  const actualThreadByKey = new Map();
  for (const batch of chunks(chatPairs, 500)) {
    await inService("messaging", async (tx) => {
      const threadRows = batch.map((c) => ({
        id: c.threadId,
        type: "dm",
        dm_key: c.dmKey,
        last_message_at: dmInitTime,
      }));
      const inserted = await tx`
        insert into messaging.threads ${tx(threadRows, "id", "type", "dm_key", "last_message_at")}
        on conflict (dm_key) do update
          set last_message_at = coalesce(messaging.threads.last_message_at, excluded.last_message_at)
        returning id::text as id, dm_key`;
      for (const row of inserted) actualThreadByKey.set(row.dm_key, row.id);

      const memberRows = [];
      const msgRows = [];
      for (const c of batch) {
        const tid = actualThreadByKey.get(c.dmKey) ?? c.threadId;
        c.threadId = tid;
        memberRows.push(
          { thread_id: tid, user_id: c.userA, request_state: "accepted" },
          { thread_id: tid, user_id: c.userB, request_state: "accepted" },
        );
        msgRows.push({
          id: dmMessageUuid(tid, 1),
          thread_id: tid,
          sender_id: c.userA,
          body: "Hey! Ready for the semester project sprint?",
          created_at: dmInitTime,
        });
      }
      await tx`
        insert into messaging.members ${tx(memberRows, "thread_id", "user_id", "request_state")}
        on conflict (thread_id, user_id) do nothing`;
      await tx`
        insert into messaging.messages ${tx(msgRows, "id", "thread_id", "sender_id", "body", "created_at")}
        on conflict (id) do nothing`;
    });
  }
  log("dm_threads", { threads: chatPairs.length });

  // -------------------------------------------------------------------------
  // 5. Verified societies & 20 officers
  // -------------------------------------------------------------------------
  const verifiedAt = new Date(Date.now() - 60 * 86_400_000);
  const societies = [];
  for (let s = 1; s <= SOCIETIES; s++) {
    const pres = officers[(s - 1) * 2];
    const off = officers[(s - 1) * 2 + 1];
    societies.push({
      index: s,
      id: societyUuid(s),
      slug: `load-society-${s}`,
      name: `Load Society ${s}`,
      nameKey: `load society ${s}`,
      category: pick(SOCIETY_CATEGORIES, s - 1),
      presidentId: pres.userId,
      presidentEmail: pres.email,
      officerId: off.userId,
      officerEmail: off.email,
    });
  }

  await inService("community", async (tx) => {
    for (const s of societies) {
      const [row] = await tx`
        insert into community.societies (id, university_id, slug, name, name_key, category, about, status, created_by, verified_at)
        values (
          ${s.id}::uuid,
          ${universityId}::uuid,
          ${s.slug},
          ${s.name},
          ${s.nameKey},
          ${s.category},
          'A verified student society seeded for load testing and event-day registration benchmarks.',
          'verified',
          ${s.presidentId}::uuid,
          ${verifiedAt}
        )
        on conflict (slug) do update set status = 'verified', verified_at = coalesce(community.societies.verified_at, excluded.verified_at)
        returning id::text as id`;
      s.id = row.id;
      await tx`
        insert into community.society_members (society_id, user_id, role, title)
        values
          (${s.id}::uuid, ${s.presidentId}::uuid, 'president', 'President'),
          (${s.id}::uuid, ${s.officerId}::uuid, 'officer', 'General Secretary')
        on conflict (society_id, user_id) do nothing`;
    }
  });
  // Update officer societyId in case an existing society slug already had another UUID.
  for (const off of officers) {
    off.societyId = societies[off.societyIndex].id;
  }

  await inService("content", async (tx) => {
    const socRows = societies.map((s) => ({ society_id: s.id, university_id: universityId, status: "verified" }));
    await tx`
      insert into content.societies ${tx(socRows, "society_id", "university_id", "status")}
      on conflict (society_id) do update set status = 'verified', updated_at = now()`;
    const gmRows = officers.map((o) => ({ kind: "society", group_id: o.societyId, user_id: o.userId, role: o.role }));
    await tx`
      insert into content.group_members ${tx(gmRows, "kind", "group_id", "user_id", "role")}
      on conflict (kind, group_id, user_id) do update set role = excluded.role`;
  });

  await inService("people", async (tx) => {
    const gmRows = officers.map((o) => ({ kind: "society", group_id: o.societyId, user_id: o.userId }));
    await tx`
      insert into people.group_members ${tx(gmRows, "kind", "group_id", "user_id")}
      on conflict do nothing`;
  });

  await inService("credentials", async (tx) => {
    const offRows = officers.map((o) => ({ society_id: o.societyId, user_id: o.userId, role: o.role }));
    await tx`
      insert into credentials.society_officers ${tx(offRows, "society_id", "user_id", "role")}
      on conflict (society_id, user_id) do update set role = excluded.role`;
  });

  await inService("ranking", async (tx) => {
    const socRows = societies.map((s) => ({ society_id: s.id, status: "verified", verified_at: verifiedAt }));
    await tx`
      insert into ranking.societies ${tx(socRows, "society_id", "status", "verified_at")}
      on conflict (society_id) do update set status = 'verified', verified_at = excluded.verified_at`;
  });
  log("societies", { societies: societies.length, officers: officers.length });

  // -------------------------------------------------------------------------
  // 6. 20,000 Posts + Comments (every student gets guaranteed own posts first)
  // -------------------------------------------------------------------------
  const nowMs = Date.now();
  const postRecords = [];
  const samplePostByStudent = new Map();

  // First ensure every student has at least 1-2 posts (up to POSTS total) so partner-comment journeys always find one.
  const guaranteedPerStudent = POSTS >= USERS * 2 ? 2 : 1;
  let postSeq = 0;
  for (let k = 0; k < guaranteedPerStudent && postSeq < POSTS; k++) {
    for (let n = 1; n <= USERS && postSeq < POSTS; n++) {
      postSeq++;
      const id = postUuid(postSeq);
      const authorId = students[n - 1].userId;
      const audience = postSeq % 7 === 0 ? "global" : "university";
      const createdAt = new Date(nowMs - Math.floor(rand() * 7 * 86_400_000));
      if (!samplePostByStudent.has(n)) samplePostByStudent.set(n, id);
      postRecords.push({
        index: postSeq,
        id,
        author_id: authorId,
        university_id: universityId,
        audience,
        type: "general",
        body: `${pick(POST_BODIES, n + k)} (own ${n}.${k})`,
        stage: "full",
        created_at: createdAt,
      });
    }
  }
  while (postSeq < POSTS) {
    postSeq++;
    const id = postUuid(postSeq);
    const author = students[Math.floor(rand() * USERS)];
    const audience = postSeq % 7 === 0 ? "global" : "university";
    const createdAt = new Date(nowMs - Math.floor(rand() * 14 * 86_400_000));
    postRecords.push({
      index: postSeq,
      id,
      author_id: author.userId,
      university_id: universityId,
      audience,
      type: "general",
      body: `${pick(POST_BODIES, postSeq)} (#${postSeq})`,
      stage: "full",
      created_at: createdAt,
    });
  }

  for (const batch of chunks(postRecords, 1000)) {
    await inService("content", async (tx) => {
      await tx`
        insert into content.posts ${tx(batch, "id", "author_id", "university_id", "audience", "type", "body", "stage", "created_at")}
        on conflict (id) do nothing`;
      const statRows = batch.map((p) => ({
        post_id: p.id,
        views: 10 + (p.index % 90),
        commenters: p.index <= 5000 ? 3 : 0,
      }));
      await tx`
        insert into content.post_stats ${tx(statRows, "post_id", "views", "commenters")}
        on conflict (post_id) do nothing`;
    });
    await inService("ranking", async (tx) => {
      const rankRows = batch.map((p) => ({ id: p.id, author_id: p.author_id, created_at: p.created_at, removed: false }));
      await tx`
        insert into ranking.posts ${tx(rankRows, "id", "author_id", "created_at", "removed")}
        on conflict (id) do nothing`;
    });
  }

  // Comments: 3 comments on up to 5,000 posts (15,000 comments total)
  const commentTargetCount = Math.min(5000, postRecords.length);
  const commentRows = [];
  let commentSeq = 0;
  for (let i = 0; i < commentTargetCount; i++) {
    const post = postRecords[i];
    for (let c = 0; c < 3; c++) {
      commentSeq++;
      const commenter = students[Math.floor(rand() * USERS)];
      commentRows.push({
        id: commentUuid(commentSeq),
        post_id: post.id,
        author_id: commenter.userId,
        body: pick(COMMENT_BODIES, commentSeq),
        created_at: new Date(Math.min(nowMs, post.created_at.getTime() + (c + 1) * 600_000)),
      });
    }
  }
  for (const batch of chunks(commentRows, 2000)) {
    await inService("content", async (tx) => {
      await tx`
        insert into content.post_comments ${tx(batch, "id", "post_id", "author_id", "body", "created_at")}
        on conflict (id) do nothing`;
    });
  }
  log("posts", { posts: postRecords.length, comments: commentRows.length });

  // -------------------------------------------------------------------------
  // 7. 300 Ventures + Sample Ideas (for search & work.ListIdeas)
  // -------------------------------------------------------------------------
  const skillIdsPool = availableSkills.length ? availableSkills.map((s) => s.id) : [];
  const ventures = [];
  for (let i = 0; i < VENTURES; i++) {
    const owner = students[(i * 17) % USERS];
    const type = i % 5 === 0 ? "startup" : "project";
    const sIds = skillIdsPool.length >= 2 ? [pick(skillIdsPool, i), pick(skillIdsPool, i + 2)].filter((v, idx, arr) => arr.indexOf(v) === idx) : [];
    ventures.push({
      index: i + 1,
      id: ventureUuid(i + 1),
      type,
      stage: type === "startup" ? "prototype" : null,
      owner_id: owner.userId,
      university_id: universityId,
      title: `${pick(VENTURE_TITLES, i)} ${i + 1}`,
      description: "A student-built load-test venture recruiting collaborators across campus.",
      status: "recruiting",
      visibility: i % 2 === 0 ? "public" : "university",
      skill_ids: sIds,
      team_size: 4,
    });
  }

  for (const batch of chunks(ventures, 300)) {
    await inService("work", async (tx) => {
      await tx`
        insert into work.ventures ${tx(
          batch,
          "id",
          "type",
          "stage",
          "owner_id",
          "university_id",
          "title",
          "description",
          "status",
          "visibility",
          "skill_ids",
          "team_size",
        )}
        on conflict (id) do nothing`;

      const memberRows = batch.map((v) => ({ venture_id: v.id, user_id: v.owner_id, team_role: "lead" }));
      await tx`
        insert into work.venture_members ${tx(memberRows, "venture_id", "user_id", "team_role")}
        on conflict do nothing`;

      const roleRows = batch.map((v) => ({
        id: ventureRoleUuid(v.id, 1),
        venture_id: v.id,
        title: "Full-stack Developer",
        skill_ids: v.skill_ids,
        slots: 2,
        filled: 0,
      }));
      await tx`
        insert into work.venture_roles ${tx(roleRows, "id", "venture_id", "title", "skill_ids", "slots", "filled")}
        on conflict (id) do nothing`;
    });

    await inService("content", async (tx) => {
      const cvRows = batch.map((v) => ({
        venture_id: v.id,
        owner_id: v.owner_id,
        university_id: v.university_id,
        status: v.status,
        visibility: v.visibility,
      }));
      await tx`
        insert into content.ventures ${tx(cvRows, "venture_id", "owner_id", "university_id", "status", "visibility")}
        on conflict (venture_id) do nothing`;
      const gmRows = batch.map((v) => ({ kind: "venture", group_id: v.id, user_id: v.owner_id, role: "member" }));
      await tx`
        insert into content.group_members ${tx(gmRows, "kind", "group_id", "user_id", "role")}
        on conflict do nothing`;
    });

    await inService("people", async (tx) => {
      const gmRows = batch.map((v) => ({ kind: "venture", group_id: v.id, user_id: v.owner_id }));
      await tx`
        insert into people.group_members ${tx(gmRows, "kind", "group_id", "user_id")}
        on conflict do nothing`;
    });

    await inService("messaging", async (tx) => {
      const mvRows = batch.map((v) => ({ venture_id: v.id, owner_id: v.owner_id }));
      await tx`
        insert into messaging.ventures ${tx(mvRows, "venture_id", "owner_id")}
        on conflict (venture_id) do nothing`;
    });

    await inService("ranking", async (tx) => {
      const rvRows = batch.map((v) => ({ venture_id: v.id, owner_id: v.owner_id, status: v.status }));
      await tx`
        insert into ranking.ventures ${tx(rvRows, "venture_id", "owner_id", "status")}
        on conflict (venture_id) do nothing`;
    });
  }

  // Project ideas (work.ideas + votes + comments so work.ListIdeas returns rich data)
  const ideas = [];
  for (let i = 0; i < IDEAS; i++) {
    const author = students[(i * 13) % USERS];
    const sIds = skillIdsPool.length >= 2 ? [pick(skillIdsPool, i + 1), pick(skillIdsPool, i + 4)].filter((v, idx, arr) => arr.indexOf(v) === idx) : [];
    ideas.push({
      index: i + 1,
      id: ideaUuid(i + 1),
      author_id: author.userId,
      university_id: universityId,
      title: `${pick(IDEA_TITLES, i)} #${i + 1}`,
      problem: "Students spend too much time coordinating manually; an open-source campus tool built by a small student team can solve this cleanly.",
      skill_ids: sIds,
      team_size: 4,
      status: "open",
      created_at: new Date(nowMs - i * 3_600_000),
    });
  }

  await inService("work", async (tx) => {
    for (const batch of chunks(ideas, 200)) {
      await tx`
        insert into work.ideas ${tx(batch, "id", "author_id", "university_id", "title", "problem", "skill_ids", "team_size", "status", "created_at")}
        on conflict (id) do nothing`;

      const voteRows = [];
      const ideaCommentRows = [];
      for (const idea of batch) {
        const voterCount = 2 + (idea.index % 4);
        for (let v = 0; v < voterCount; v++) {
          const voter = students[(idea.index * 7 + v * 11) % USERS];
          voteRows.push({ idea_id: idea.id, user_id: voter.userId, value: 1 });
        }
        const commenter = students[(idea.index * 19 + 3) % USERS];
        ideaCommentRows.push({
          id: ideaCommentUuid(idea.index),
          idea_id: idea.id,
          author_id: commenter.userId,
          body: "Would love to help prototype this over the weekend!",
          created_at: new Date(Math.min(nowMs, idea.created_at.getTime() + 1_800_000)),
        });
      }
      await tx`
        insert into work.idea_votes ${tx(voteRows, "idea_id", "user_id", "value")}
        on conflict (idea_id, user_id) do nothing`;
      await tx`
        insert into work.idea_comments ${tx(ideaCommentRows, "id", "idea_id", "author_id", "body", "created_at")}
        on conflict (id) do nothing`;
    }
  });
  log("ventures_and_ideas", { ventures: ventures.length, ideas: ideas.length });

  // -------------------------------------------------------------------------
  // 8. 120 Event-Day Events (12 with 25-seat capacity for race testing; start now + 90m)
  // -------------------------------------------------------------------------
  const { key: ticketKey, configured: ticketKeyConfigured } = resolveTicketKey();
  const eventStartsAt = new Date(Date.now() + 90 * 60_000);
  const eventEndsAt = new Date(eventStartsAt.getTime() + 180 * 60_000);
  const publishedAt = new Date(Date.now() - 86_400_000);

  const events = [];
  for (let i = 0; i < EVENTS; i++) {
    const societyIndex = i % societies.length;
    const society = societies[societyIndex];
    const id = eventUuid(i + 1);
    const isRace = i % 10 === 0;
    const capacity = isRace ? 25 : 5000;
    events.push({
      index: i + 1,
      id,
      title: `Load event ${i + 1}`,
      societyId: society.id,
      societyIndex,
      createdBy: society.officerId,
      type: pick(EVENT_TYPES, i),
      sessionId: eventSessionUuid(id, 1),
      ticketTypeId: eventTicketTypeUuid(id, 1),
      ticket: eventTicketTypeUuid(id, 1),
      capacity,
      isRace,
    });
  }

  await inService("community", async (tx) => {
    const evRows = events.map((e) => ({
      id: e.id,
      university_id: universityId,
      society_id: e.societyId,
      created_by: e.createdBy,
      type: e.type,
      scope: "university",
      title: e.title,
      description: "An event-day load-test session with check-in open.",
      starts_at: eventStartsAt,
      ends_at: eventEndsAt,
      location: "Main Auditorium",
      status: "published",
      record_kinds: ["attended"],
      approval_mode: "automatic",
      eligibility: tx.json({ scope: "university" }),
      published_at: publishedAt,
    }));
    await tx`
      insert into community.events ${tx(
        evRows,
        "id",
        "university_id",
        "society_id",
        "created_by",
        "type",
        "scope",
        "title",
        "description",
        "starts_at",
        "ends_at",
        "location",
        "status",
        "record_kinds",
        "approval_mode",
        "eligibility",
        "published_at",
      )}
      on conflict (id) do update
        set starts_at = excluded.starts_at,
            ends_at = excluded.ends_at,
            status = 'published',
            updated_at = now()`;

    const sessionRows = events.map((e) => ({
      id: e.sessionId,
      event_id: e.id,
      position: 1,
      title: "Main Session",
      starts_at: eventStartsAt,
      ends_at: eventEndsAt,
    }));
    await tx`
      insert into community.event_sessions ${tx(sessionRows, "id", "event_id", "position", "title", "starts_at", "ends_at")}
      on conflict (event_id, position) do update
        set starts_at = excluded.starts_at,
            ends_at = excluded.ends_at`;

    const ticketRows = events.map((e) => ({
      id: e.ticketTypeId,
      event_id: e.id,
      position: 1,
      name: "Participant",
      capacity: e.capacity,
    }));
    await tx`
      insert into community.event_ticket_types ${tx(ticketRows, "id", "event_id", "position", "name", "capacity")}
      on conflict (event_id, position) do update
        set capacity = excluded.capacity`;

    const secretRows = events.map((e) => ({
      event_id: e.id,
      sealed: sealEventTicketSecret(ticketKey, e.id),
    }));
    if (ticketKeyConfigured) {
      await tx`
        insert into community.event_secrets ${tx(secretRows, "event_id", "sealed")}
        on conflict (event_id) do update set sealed = excluded.sealed`;
    } else {
      await tx`
        insert into community.event_secrets ${tx(secretRows, "event_id", "sealed")}
        on conflict (event_id) do nothing`;
    }

    // Re-runs reset registrations/checkins for load events and keep starts_at at now + 90m.
    const loadEventIds = events.map((e) => e.id);
    await tx`delete from community.event_checkins where event_id = any(${loadEventIds}::uuid[])`;
    await tx`delete from community.event_registrations where event_id = any(${loadEventIds}::uuid[])`;
    await tx`
      update community.event_sessions
         set starts_at = now() + interval '90 minutes', ends_at = now() + interval '270 minutes'
       where event_id = any(${loadEventIds}::uuid[])`;
    await tx`
      update community.events
         set starts_at = now() + interval '90 minutes', ends_at = now() + interval '270 minutes', status = 'published'
       where id = any(${loadEventIds}::uuid[])`;
  });
  const raceEvents = events.filter((e) => e.isRace);
  log("events", { events: events.length, raceEvents: raceEvents.length });

  // Mirror seeded upcoming events + weekly digest into `market` so `OpeningsOverview`,
  // `Openings(events)`, and `OpeningsThisWeek` exercise non-empty queries + cross-service reads.
  await inService("market", async (tx) => {
    const openingRows = events.map((e) => ({
      kind: "event",
      id: e.id,
      society_id: e.societyId,
      university_id: universityId,
      status: "published",
      starts_at: eventStartsAt,
      deadline: null,
      paid: false,
      published_at: publishedAt,
    }));
    await tx`
      insert into market.community_openings ${tx(
        openingRows,
        "kind",
        "id",
        "society_id",
        "university_id",
        "status",
        "starts_at",
        "deadline",
        "paid",
        "published_at",
      )}
      on conflict (kind, id) do update
        set society_id = excluded.society_id,
            university_id = excluded.university_id,
            status = 'published',
            starts_at = excluded.starts_at,
            published_at = excluded.published_at,
            updated_at = now()`;

    const loadEventIds = events.map((e) => e.id);
    await tx`
      update market.community_openings
         set starts_at = now() + interval '90 minutes', status = 'published', updated_at = now()
       where kind = 'event' and id = any(${loadEventIds}::uuid[])`;

    const weeklyEventIds = events.slice(0, 10).map((e) => e.id);
    const weeklyVentureIds = ventures.slice(0, 10).map((v) => v.id);
    await tx`
      insert into market.openings_weekly (university_id, week_start, built_at, posts, events, inductions, ventures)
      values (
        ${universityId}::uuid,
        current_date,
        now(),
        '[]'::jsonb,
        ${weeklyEventIds}::uuid[],
        '{}'::uuid[],
        ${weeklyVentureIds}::uuid[]
      )
      on conflict (university_id) do update
        set week_start = excluded.week_start,
            built_at = excluded.built_at,
            events = excluded.events,
            ventures = excluded.ventures`;
  });
  log("market_openings", {
    communityOpenings: events.length,
    weeklyEvents: Math.min(10, events.length),
    weeklyVentures: Math.min(10, ventures.length),
  });

  // -------------------------------------------------------------------------
  // 9. Sealed Record entries for at least the first RECORD_FOCUS (1,000) students
  // -------------------------------------------------------------------------
  const credKey = resolveCredentialsSigningKey();
  const pastEvents = [];
  for (let s = 0; s < societies.length; s++) {
    for (let k = 0; k < 2; k++) {
      const id = pastEventUuid(s + 1, k + 1);
      const daysAgo = 7 + s * 2 + k;
      const startsAt = new Date(Date.now() - daysAgo * 86_400_000);
      const endsAt = new Date(startsAt.getTime() + 2 * 3_600_000);
      const occurredOn = startsAt.toISOString().slice(0, 10);
      pastEvents.push({
        id,
        society: societies[s],
        title: `Load past workshop ${s + 1}.${k + 1}`,
        startsAt,
        endsAt,
        occurredOn,
      });
    }
  }

  await inService("community", async (tx) => {
    const pastRows = pastEvents.map((pe) => ({
      id: pe.id,
      university_id: universityId,
      society_id: pe.society.id,
      created_by: pe.society.officerId,
      type: "workshop",
      scope: "university",
      title: pe.title,
      description: "Past workshop attended by load-test students.",
      starts_at: pe.startsAt,
      ends_at: pe.endsAt,
      location: "Lab 3",
      status: "ended",
      record_kinds: ["attended"],
      approval_mode: "automatic",
      eligibility: tx.json({ scope: "university" }),
      published_at: new Date(pe.startsAt.getTime() - 86_400_000),
    }));
    await tx`
      insert into community.events ${tx(
        pastRows,
        "id",
        "university_id",
        "society_id",
        "created_by",
        "type",
        "scope",
        "title",
        "description",
        "starts_at",
        "ends_at",
        "location",
        "status",
        "record_kinds",
        "approval_mode",
        "eligibility",
        "published_at",
      )}
      on conflict (id) do nothing`;
  });

  // Ensure the signing key's public half is registered in credentials.signing_keys.
  await inService("credentials", async (tx) => {
    const [existingKey] = await tx`select key_id from credentials.signing_keys where key_id = ${credKey.keyId}`;
    if (!existingKey) {
      const [activeKey] = await tx`select key_id from credentials.signing_keys where retired_at is null`;
      if (credKey.configured) {
        if (activeKey) await tx`update credentials.signing_keys set retired_at = now() where retired_at is null`;
        await tx`
          insert into credentials.signing_keys (key_id, public_key)
          values (${credKey.keyId}, ${credKey.publicKey})`;
      } else {
        // If the service already installed an active key, insert our load key as retired so we respect
        // signing_keys_one_active_idx while keeping every seeded Record entry cryptographically verifiable.
        const retiredAt = activeKey ? new Date() : null;
        await tx`
          insert into credentials.signing_keys (key_id, public_key, active_from, retired_at)
          values (${credKey.keyId}, ${credKey.publicKey}, coalesce(${retiredAt}, now()), ${retiredAt})`;
      }
    }
  });

  // Truncate signed_at to whole seconds (required by credentials.record_entries CHECK constraint).
  const signedAtIso = new Date(Math.floor(Date.now() / 1000) * 1000).toISOString().replace(/\.\d{3}Z$/, "Z");
  const signedAtDate = new Date(signedAtIso);
  const recordRows = [];
  const codeRows = [];
  const rankingRecordRows = [];

  for (let i = 0; i < RECORD_FOCUS; i++) {
    const student = students[i];
    // Two distinct past events per student in the focus set.
    const pe1 = pastEvents[i % pastEvents.length];
    const pe2 = pastEvents[(i + 7) % pastEvents.length];
    for (const pe of pe1.id === pe2.id ? [pe1] : [pe1, pe2]) {
      const entryId = recordEntryUuid(student.userId, pe.id, "attended");
      const code = deterministicRecordCode(`${student.userId}:${pe.id}`);
      const evidence = { line: "Checked in 14:00" };
      const payload = {
        schema: "skilient.record/1",
        id: entryId,
        kind: "attended",
        title: pe.title,
        issuer: { type: "society", name: pe.society.name },
        holder: { name: student.fullName, university: universityName },
        date: pe.occurredOn,
        evidence,
        supersedes: null,
      };
      const envelope = {
        v: 1,
        type: "record_entry",
        code,
        key_id: credKey.keyId,
        issued_at: signedAtIso,
        entry: payload,
      };
      const signed = signRecordEnvelope(envelope, credKey.privateKey);
      codeRows.push({ code, kind: "record" });
      recordRows.push({
        id: entryId,
        user_id: student.userId,
        kind: "attended",
        issuer_type: "society",
        issuer_id: pe.society.id,
        issuer_name: pe.society.name,
        source: "event",
        source_id: pe.id,
        title: pe.title,
        evidence,
        occurred_on: pe.occurredOn,
        issued_by: pe.society.presidentId,
        status: "sealed",
        code,
        key_id: credKey.keyId,
        payload,
        envelope_hash: signed.hash,
        signature: signed.signature,
        signed_at: signedAtDate,
      });
      rankingRecordRows.push({
        id: entryId,
        user_id: student.userId,
        kind: "attended",
        issuer_type: "society",
        issuer_id: pe.society.id,
        occurred_on: pe.occurredOn,
        signed_at: signedAtDate,
        status: "sealed",
        evidence,
      });
    }
  }

  for (const batch of chunks(codeRows, 1000)) {
    await inService("credentials", async (tx) => {
      await tx`
        insert into credentials.codes ${tx(batch, "code", "kind")}
        on conflict (code) do nothing`;
    });
  }
  for (const batch of chunks(recordRows, 400)) {
    await inService("credentials", async (tx) => {
      const prepared = batch.map((r) => ({ ...r, evidence: tx.json(r.evidence), payload: tx.json(r.payload) }));
      await tx`
        insert into credentials.record_entries ${tx(
          prepared,
          "id",
          "user_id",
          "kind",
          "issuer_type",
          "issuer_id",
          "issuer_name",
          "source",
          "source_id",
          "title",
          "evidence",
          "occurred_on",
          "issued_by",
          "status",
          "code",
          "key_id",
          "payload",
          "envelope_hash",
          "signature",
          "signed_at",
        )}
        on conflict do nothing`;
    });
  }
  for (const batch of chunks(rankingRecordRows, 500)) {
    await inService("ranking", async (tx) => {
      const prepared = batch.map((r) => ({ ...r, evidence: tx.json(r.evidence) }));
      await tx`
        insert into ranking.record_entries ${tx(
          prepared,
          "id",
          "user_id",
          "kind",
          "issuer_type",
          "issuer_id",
          "occurred_on",
          "signed_at",
          "status",
          "evidence",
        )}
        on conflict (id) do nothing`;
    });
  }
  log("record", { focusStudents: RECORD_FOCUS, sealedEntries: recordRows.length });

  // -------------------------------------------------------------------------
  // 10. VACUUM ANALYZE + fixtures.json (with optional pre-minted Ed25519 tokens)
  // -------------------------------------------------------------------------
  try {
    await sql.unsafe("VACUUM ANALYZE;");
    log("vacuum_analyze", { outcome: "ok" });
  } catch (err) {
    log("vacuum_analyze", { outcome: "fallback_analyze", reason: String(err?.message ?? err).slice(0, 120) });
    await sql.unsafe("ANALYZE;");
  }

  const signingPrivateKey = process.env.IDENTITY_SIGNING_PRIVATE_KEY ?? process.env.IDENTITY_SIGNING_KEY_JWK ?? "";
  const signingKid = process.env.IDENTITY_SIGNING_KID ?? "";
  const canPremint = Boolean(signingPrivateKey && signingKid);

  const fixtureStudents = students.map((s) => ({
    index: s.index,
    userId: s.userId,
    email: s.email,
    username: s.username,
    handle: s.handle,
    samplePostId: samplePostByStudent.get(s.index) ?? null,
    ...(canPremint
      ? {
          accessToken: mintLoadAccessToken({
            userId: s.userId,
            email: s.email,
            kid: signingKid,
            privateKeyPemOrB64: signingPrivateKey,
            ttlSeconds: TOKEN_TTL,
            universityId,
            agreementVersion,
          }),
        }
      : {}),
  }));

  const fixtureOfficers = officers.map((o) => ({
    index: o.index,
    userId: o.userId,
    email: o.email,
    username: o.username,
    handle: o.handle,
    societyId: o.societyId,
    societySlug: o.societySlug,
    role: o.role,
    ...(canPremint
      ? {
          accessToken: mintLoadAccessToken({
            userId: o.userId,
            email: o.email,
            kid: signingKid,
            privateKeyPemOrB64: signingPrivateKey,
            ttlSeconds: TOKEN_TTL,
            universityId,
            agreementVersion,
          }),
        }
      : {}),
  }));

  const fixtures = {
    domain: DOMAIN,
    universityId,
    universityName,
    users: USERS,
    generatedAt: new Date().toISOString(),
    authMode: canPremint ? "preminted" : "signin",
    students: fixtureStudents,
    societies: societies.map((s) => ({
      index: s.index,
      id: s.id,
      slug: s.slug,
      name: s.name,
      presidentId: s.presidentId,
      presidentEmail: s.presidentEmail,
      officerId: s.officerId,
      officerEmail: s.officerEmail,
    })),
    officers: fixtureOfficers,
    chatPairs,
    threads: chatPairs.map((c) => ({
      id: c.threadId,
      dmKey: c.dmKey,
      userA: c.userA,
      userB: c.userB,
    })),
    raceEvents: raceEvents.map((e) => ({
      index: e.index,
      id: e.id,
      title: e.title,
      societyId: e.societyId,
      societyIndex: e.societyIndex,
      sessionId: e.sessionId,
      ticketTypeId: e.ticketTypeId,
      ticket: e.ticket,
      capacity: e.capacity,
    })),
    events: events.map((e) => ({
      index: e.index,
      id: e.id,
      title: e.title,
      societyId: e.societyId,
      societyIndex: e.societyIndex,
      sessionId: e.sessionId,
      ticketTypeId: e.ticketTypeId,
      ticket: e.ticket,
      capacity: e.capacity,
      isRace: e.isRace,
    })),
    ventures: ventures.map((v) => ({
      index: v.index,
      id: v.id,
      title: v.title,
      ownerId: v.owner_id,
      type: v.type,
    })),
    ideas: ideas.map((idea) => ({
      index: idea.index,
      id: idea.id,
      title: idea.title,
      authorId: idea.author_id,
    })),
    posts: postRecords.slice(0, FIXTURE_POSTS).map((p) => ({
      index: p.index,
      id: p.id,
      authorId: p.author_id,
      audience: p.audience,
    })),
    searchTerms: SEARCH_TERMS,
  };

  mkdirSync(dirname(FIXTURES_PATH), { recursive: true });
  writeFileSync(FIXTURES_PATH, JSON.stringify(fixtures, null, 2));
  log("done", {
    seconds: Math.round((Date.now() - started) / 1000),
    fixtures: FIXTURES_PATH,
    authMode: fixtures.authMode,
  });
}

main()
  .catch((e) => {
    console.error(
      JSON.stringify({
        job: "load.seed",
        outcome: "error",
        error: String(e?.message ?? e),
        code: e?.code,
        detail: e?.detail,
        where: e?.where,
      }),
    );
    process.exitCode = 1;
  })
  .finally(() => sql.end({ timeout: 5 }));
