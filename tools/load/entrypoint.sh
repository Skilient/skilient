#!/usr/bin/env bash
# Entrypoint for the Azure Container Apps load-runner job (`skilprev-load-runner`).
# Runs strictly inside the preview environment (`SKILIENT_ENV=preview`, `DB_NAME=load` only):
#   1. Seed synthetic load fixtures -> /tmp/fixtures.json
#   2. Ensure & reset pg_stat_statements
#   3. Run k6 journeys (capturing exit code without skipping DB report or artifact upload)
#   4. Generate Postgres db-report.sql -> /tmp/db-report.txt
#   5. Upload k6-output.txt, k6-summary.json, db-report.txt to Azure Blob Storage via Managed Identity
#   6. Exit with k6's original exit code so CI reflects threshold pass/fail accurately.
set -euo pipefail

if [ "${SKILIENT_ENV:-}" != "preview" ]; then
  echo "load-runner: refused: SKILIENT_ENV must be 'preview' (got '${SKILIENT_ENV:-}')" >&2
  exit 2
fi

db_name="${DB_NAME:-${PGDATABASE:-}}"
if [ "$db_name" != "load" ]; then
  echo "load-runner: refused: DB_NAME must be strictly 'load' (got '${db_name}'; never main, pr_*, or production)" >&2
  exit 2
fi

export LOAD_MODE="${LOAD_MODE:-api}"
export LOAD_FIXTURES="${LOAD_FIXTURES:-/tmp/fixtures.json}"
export DB_NAME="$db_name"
export PGDATABASE="${PGDATABASE:-$db_name}"
export PGPORT="${PGPORT:-5432}"
export PGSSLMODE="${PGSSLMODE:-require}"
export RESULTS_CONTAINER="${RESULTS_CONTAINER:-load-results}"
export LOAD_RUN_ID="${LOAD_RUN_ID:-manual-$(date -u +%Y%m%dT%H%M%SZ)}"

# Populate DATABASE_URL from PG* vars if not explicitly provided, without echoing secrets.
if [ -z "${DATABASE_URL:-}" ] && [ -n "${PGHOST:-}" ] && [ -n "${PGUSER:-}" ] && [ -n "${PGPASSWORD:-}" ]; then
  DATABASE_URL="$(node -e '
    const u = encodeURIComponent(process.env.PGUSER);
    const p = encodeURIComponent(process.env.PGPASSWORD);
    const h = process.env.PGHOST;
    const port = process.env.PGPORT || "5432";
    const db = encodeURIComponent(process.env.PGDATABASE);
    const ssl = encodeURIComponent(process.env.PGSSLMODE || "require");
    process.stdout.write(`postgresql://${u}:${p}@${h}:${port}/${db}?sslmode=${ssl}`);
  ')"
  export DATABASE_URL
fi

echo "[load] run_id=${LOAD_RUN_ID} db=${PGDATABASE} mode=${LOAD_MODE} profile=${LOAD_PROFILE:-default} auth=${LOAD_AUTH_MODE:-default} thresholds=${LOAD_THRESHOLDS:-default}"

echo "[load] 1/5 seeding synthetic fixtures -> ${LOAD_FIXTURES}"
node /app/apps/web/scripts/load/seed.mjs

echo "[load] 1.5/5 warming up core/realtime pools & Postgres caches"
node -e '
  const fs = require("node:fs");
  const crypto = require("node:crypto");
  const coreUrl = (process.env.CORE_URL || "").replace(/\/$/, "");
  const rtUrl = (process.env.REALTIME_URL || "").replace(/\/$/, "");
  const keyRaw = (process.env.SERVICE_TOKEN_KEY || "").trim();
  if (!coreUrl || !keyRaw) process.exit(0);
  const fixtures = JSON.parse(fs.readFileSync(process.env.LOAD_FIXTURES || "/tmp/fixtures.json", "utf8"));
  const student = fixtures.students && fixtures.students[0];
  const token = student && student.accessToken;
  if (!token) process.exit(0);

  const keyBytes = Buffer.from(keyRaw.replace(/=+$/, ""), "base64url");
  const hdr = Buffer.from(JSON.stringify({ alg: "HS256" })).toString("base64url");
  const mint = (aud) => {
    const iat = Math.floor(Date.now() / 1000);
    const pay = Buffer.from(JSON.stringify({ iss: "skilient-service:web", aud, iat, exp: iat + 60 })).toString("base64url");
    const sig = crypto.createHmac("sha256", keyBytes).update(`${hdr}.${pay}`).digest("base64url");
    return `${hdr}.${pay}.${sig}`;
  };

  const calls = [
    ["people", "skilient.people.v1.PeopleService", "GetShell", {}],
    ["content", "skilient.content.v1.ContentService", "FeedPage", { limit: 20 }],
    ["messaging", "skilient.messaging.v1.MessagingService", "MyThreads", { limit: 20 }],
    ["people", "skilient.people.v1.PeopleService", "SearchPeople", { query: "Ali", limit: 10 }],
    ["work", "skilient.work.v1.WorkService", "ListVentures", { query: "app", limit: 10 }],
    ["work", "skilient.work.v1.WorkService", "ListIdeas", { query: "app", limit: 10 }],
    ["community", "skilient.community.v1.CommunityService", "ListSocieties", { query: "society", limit: 10 }],
  ];

  (async () => {
    if (rtUrl) {
      await fetch(`${rtUrl}/readyz`).catch(() => {});
    }
    for (const [svc, typeName, method, body] of calls) {
      try {
        const res = await fetch(`${coreUrl}/${typeName}/${method}`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "Connect-Protocol-Version": "1",
            "x-skilient-service": mint(svc),
            "x-skilient-depth": "1",
            "x-request-id": `warmup_${svc}_${method}`,
            "idempotency-key": `warmup_${svc}_${method}_${Date.now()}`,
            Authorization: `Bearer ${token}`,
          },
          body: JSON.stringify(body),
        });
        console.log(`[warmup] ${svc}.${method} -> ${res.status}`);
      } catch (err) {
        console.warn(`[warmup] ${svc}.${method} failed: ${err.message}`);
      }
    }
  })();
'

echo "[load] 2/5 resetting pg_stat_statements"
psql -v ON_ERROR_STOP=1 <<'SQL'
CREATE SCHEMA IF NOT EXISTS extensions;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE p.proname = 'pg_stat_statements_reset'
       AND n.nspname = 'extensions'
  ) THEN
    PERFORM extensions.pg_stat_statements_reset();
  ELSE
    PERFORM pg_stat_statements_reset();
  END IF;
END $$;
SQL

echo "[load] 3/5 running k6 journeys"
start_ms="$(date +%s%3N)"
set +e
k6 run --summary-export=/tmp/k6-summary.json /app/apps/web/tests/load/journeys.js 2>&1 | tee /tmp/k6-output.txt
k6_exit="${PIPESTATUS[0]}"
set -e
end_ms="$(date +%s%3N)"
run_duration_ms=$(( end_ms - start_ms ))
if [ "$run_duration_ms" -lt 0 ]; then
  run_duration_ms=0
fi

peak_vus="$(node -e '
  const fs = require("node:fs");
  let v = Number(process.env.LOAD_PEAK_VUS || 0);
  try {
    const s = JSON.parse(fs.readFileSync("/tmp/k6-summary.json", "utf8"));
    const m = s?.metrics?.vus_max;
    const observed = m?.max ?? m?.value ?? m?.values?.max ?? m?.values?.value;
    if (Number.isFinite(Number(observed)) && Number(observed) > 0) v = Number(observed);
  } catch {}
  process.stdout.write(String(Number.isFinite(v) && v >= 0 ? Math.round(v) : 0));
')"

echo "[load] k6 finished (exit=${k6_exit}, duration_ms=${run_duration_ms}, peak_vus=${peak_vus})"

echo "[load] 4/5 generating Postgres report -> /tmp/db-report.txt"
set +e
psql -v run_duration_ms="${run_duration_ms}" -v peak_vus="${peak_vus}" \
  -f /app/apps/web/scripts/load/db-report.sql > /tmp/db-report.txt 2>&1
db_report_exit="$?"
set -e
if [ "$db_report_exit" -ne 0 ]; then
  echo "[load] warning: db-report.sql exited ${db_report_exit} (continuing to upload artifacts)" >&2
fi

upload_exit=0
if [ -n "${STORAGE_ACCOUNT_NAME:-}" ]; then
  echo "[load] 5/5 uploading artifacts -> https://${STORAGE_ACCOUNT_NAME}.blob.core.windows.net/${RESULTS_CONTAINER}/${LOAD_RUN_ID}/"
  set +e
  node /app/tools/load/upload-results.mjs /tmp/k6-output.txt /tmp/k6-summary.json /tmp/db-report.txt
  upload_exit="$?"
  set -e
  if [ "$upload_exit" -ne 0 ]; then
    echo "[load] error: artifact upload failed (exit=${upload_exit})" >&2
  fi
else
  echo "[load] 5/5 skipping artifact upload (STORAGE_ACCOUNT_NAME not set)"
fi

if [ "$k6_exit" -ne 0 ]; then
  exit "$k6_exit"
fi
exit "$upload_exit"
