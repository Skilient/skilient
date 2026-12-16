# Load test (W15 — Azure Container Apps)

PRD 10 "Load test before launch" and W15 performance verification: a k6 load suite replaying Skilient's busy-hour student mix over **ConnectRPC** and **native WebSocket realtime** inside Azure (`skilient-preview-rg`), plus an optional external browser Core Web Vitals pass through Cloudflare Access.

> **Never run load tests locally** (dev machines cannot represent UAE North Azure Container Apps + Postgres Flexible Server capacity, and high-VU k6 runs exhaust local RAM).
> **Never target production** (`skilient-rg`, `skilient.com`, `skilient` DB). All load infrastructure runs strictly inside `skilient-preview-rg` against the ephemeral `load` database using `skilient-preview-deployer` OIDC credentials.

| Piece | Where |
| --- | --- |
| Workflow (manual dispatch + guaranteed teardown) | `.github/workflows/load-test.yml` |
| Preview instance Bicep (scalable core/rt/web + `DB_POOL_MAX`) | `deploy/preview/instance.bicep` |
| In-VNet load-runner Container Apps job + `load-results` container | `deploy/preview/load-job.bicep` |
| Runner image, entrypoint, Managed Identity Blob uploader | `tools/load/Dockerfile`, `tools/load/entrypoint.sh`, `tools/load/upload-results.mjs` |
| Direct-Postgres multi-schema seeder + helpers + unit tests | `apps/web/scripts/load/seed.mjs`, `apps/web/scripts/load/lib.mjs`, `apps/web/tests/unit/load-test.test.ts` |
| k6 ConnectRPC + realtime journeys & thresholds | `apps/web/tests/load/journeys.js`, `apps/web/tests/load/lib/` |
| Postgres capacity report (`pg_stat_statements` + vCPU/online user) | `apps/web/scripts/load/db-report.sql` |

## Architecture

1. **In-VNet API + Realtime load (`LOAD_MODE=api`):**
   - Runs as an Azure Container Apps manual job (`skilprev-load-runner`) inside `skilprev-env`'s VNet (`uaenorth`), hitting `skilprev-load-core` and `skilprev-load-rt` directly over internal Container Apps ingress (`*.internal.<env-domain>`).
   - The runner image (`tools/load/Dockerfile`) bundles Node 22, `psql`, pinned `k6 v0.57.0` (verified by SHA-256), the seeder, and the k6 suite.
   - `tools/load/entrypoint.sh` refuses to start unless `SKILIENT_ENV=preview` and `DB_NAME=load` (never `main`, `pr_*`, or `skilient`).
   - Execution order inside `skilprev-load-runner`:
     1. Seed 5,000 synthetic students, 10 societies, 120 events, 20,000 posts, 300 ventures, 120 project ideas, DM pairs, and sealed Record entries directly into Postgres (`SET LOCAL ROLE svc_<schema>` per schema so default-deny forced RLS is respected) → `/tmp/fixtures.json`.
     2. Reset `pg_stat_statements`.
     3. Run `k6 run --summary-export=/tmp/k6-summary.json apps/web/tests/load/journeys.js` (capturing k6's exit code without skipping reporting or upload).
     4. Run `apps/web/scripts/load/db-report.sql` with exact `run_duration_ms` and observed `peak_vus` → `/tmp/db-report.txt`.
     5. Upload `k6-output.txt`, `k6-summary.json`, and `db-report.txt` to private Azure Blob container `load-results/<run-id>/` using `skilprev-jobs-id` Managed Identity (`allowSharedKeyAccess: false`).
     6. Exit with k6's exit code.
2. **Optional external browser Core Web Vitals (`LOAD_MODE=vitals`):**
   - Runs on GitHub Actions `ubuntu-latest` with pinned `k6 v0.57.0` + Chromium (`K6_BROWSER_ENABLED=true`) against `https://load.skilient.com` (proxied through Cloudflare with a Cloudflare Access Service Token via `CF-Access-Client-Id` / `CF-Access-Client-Secret`).
   - Only runs when `run_vitals=true` **and** both `CF_ACCESS_CLIENT_ID` and `CF_ACCESS_CLIENT_SECRET` secrets are configured. Otherwise the workflow skips building `web`, skips DNS creation, keeps `skilprev-load-rt` internal, logs the skip reason in the job summary, and succeeds cleanly.

## Profiles & temporary sizing matrix

`skilprev-pg` normally rests at `Standard_B1ms` (`Burstable`, `max_connections=100`). For larger profiles, `.github/workflows/load-test.yml` scales `skilprev-pg` up before deploying `skilprev-load-*`, and its **`if: always()` teardown job** scales it back down to `Standard_B1ms` and `max_connections=100` even if the run fails or is cancelled.

Each `core` replica hosts **13 services** (`packages/host/src/boot.ts`) plus 1 revocation listener (`<= 14 * dbPoolMax` connections worst case); each `rt` replica hosts `realtime` plus 1 revocation listener (`<= 2 * dbPoolMax`). Every profile keeps worst-case app connections safely below usable `max_connections` (reserving ~15 Azure superuser slots + 8 seeder connections):

| Profile | Peak VUs | `skilprev-pg` SKU (Tier) | `max_connections` | `core` replicas (CPU / Mem) | `rt` replicas (CPU / Mem) | `DB_POOL_MAX` | Worst-case conns | Runner CPU / Mem |
| --- | ---: | --- | ---: | --- | --- | ---: | ---: | --- |
| `smoke` | 10 | `Standard_B1ms` (Burstable) | 100 | 1–1 (`0.5` / `1Gi`) | 1–1 (`0.25` / `0.5Gi`) | 2 | 32 | `0.5` / `1Gi` |
| `beta` | 30 | `Standard_B1ms` (Burstable) | 100 | 1–2 (`0.5` / `1Gi`) | 1–1 (`0.25` / `0.5Gi`) | 2 | 60 | `1.0` / `2Gi` |
| `launch` | 100 | `Standard_B2ms` (Burstable) | 250 | 2–4 (`1.0` / `2Gi`) | 1–2 (`0.5` / `1Gi`) | 3 | 180 | `1.5` / `3Gi` |
| `busy` | 300 | `Standard_D2ds_v4` (GeneralPurpose) | 360 | 3–6 (`1.0` / `2Gi`) | 2–3 (`0.5` / `1Gi`) | 3 | 270 | `2.0` / `4Gi` |
| `stress-1k` | 1,000 | `Standard_D4ds_v4` (GeneralPurpose) | 600 | 6–10 (`1.0` / `2Gi`) | 3–4 (`0.5` / `1Gi`) | 3 | 444 | `4.0` / `8Gi` |

## Auth modes & thresholds

- **`auth_mode=preminted` (default):** `seed.mjs` pre-mints 2-hour Ed25519 user access tokens using the preview Key Vault's active `identity-signing-key-<kid>` so high-VU runs test application, realtime, and Postgres throughput without turning into an Argon2id login flood. A small (~2%) real `SignIn` slice still exercises live Argon2id password verification + token issuance.
- **`auth_mode=signin`:** Every VU performs a real `IdentityService/SignIn` with `LOAD_PASSWORD` (Argon2id) to stress authentication capacity directly.
- **`thresholds=prd` (default):** Enforces PRD 10 launch gates (error rate < 0.1%, checks > 99.9%, feed first page p75 < 1.5 s, feed next page p75 < 400 ms, survey saved p75 < 500 ms, chat delivered p95 < 1 s, search p95 < 300 ms, badge update p75 < 2 s, event register & check-in p75 < 500 ms, zero oversold events, zero double check-ins, plus mobile-throttled LCP/INP/CLS and transcript PDF p95 < 10 s when vitals run).
- **`thresholds=strict`:** Tighter internal latency targets for regression hunting and headroom verification.
- **Database capacity report (`db-report.sql`):** Groups `pg_stat_statements` by `svc_*` role, flags queries breaching budgets (feed > 120 ms mean, reads > 50 ms mean, any query > 100 ms approx p95), checks connection utilization (< 80% of `max_connections`), and computes **DB vCPU per online user** (`sum(total_exec_time_ms) / (run_duration_ms * peak_vus)`, target `<= 0.008`).

## Running a load test

Prerequisites are tracked in [`docs/azure/setup-checklist.md`](azure/setup-checklist.md) (Section 10, "Load testing (W15)").

1. Open GitHub → **Actions → Load test → Run workflow**.
2. Set **`confirm`** to exactly: `load the preview environment`
3. Choose:
   - **`profile`**: start with `smoke`, then progress through `beta` → `launch` → `busy` → `stress-1k`.
   - **`thresholds`**: `prd` (default) or `strict`.
   - **`auth_mode`**: `preminted` (default) or `signin`.
   - **`run_vitals`**: `true` (default; auto-skips cleanly if Cloudflare Access Service Token secrets are not set) or `false` for API-only runs.
   - **`keep_env`**: leave `false` (default) so teardown always runs. Only set `true` when actively debugging a failed run — and scale `skilprev-pg` back to `Standard_B1ms` (`max_connections=100`) immediately afterward!
4. Inspect the Markdown summary table on the workflow run page and download the `load-test-<profile>-<run_id>` artifact (`k6-output.txt`, `k6-summary.json`, `db-report.txt`, and `vitals-output.txt` / `vitals-summary.json` when vitals ran). A copy of the in-VNet artifacts is also retained in `skilprevst*` under `load-results/<run_id>/`.

## Guaranteed teardown & cost safety

The workflow uses concurrency group `load-test-preview` (`cancel-in-progress: false`) so two runs never fight over `skilprev-pg`. Unless `keep_env=true`, the `teardown` job runs with `if: always()` (even on failure or cancellation) and:

1. Runs `skilprev-load-dropdb` to drop the `load` database cleanly.
2. Deletes every `skilprev-load-*` Container App and Job.
3. Deletes temporary `load.skilient.com` / `load-rt.skilient.com` Cloudflare DNS records (if created for vitals).
4. Prunes temporary `load-<sha>` GHCR image tags (best-effort).
5. Resets `max_connections=100` first (so B1ms's RAM limit never rejects the downgrade), scales `skilprev-pg` back down to `Standard_B1ms` (`Burstable`), and fails loudly with a `COST ALERT` error if the final verification query does not confirm `Standard_B1ms / Burstable / 100`.

## Historical runs

| Date | Environment & Run | Outcome |
| --- | --- | --- |
| 2026-11-04 | Pre-Azure Supabase local smoke (7 VUs + 1 browser, 1 min) | Passed API & correctness checks (0% errors); INP missed due to single-host contention. |
| 2026-11-05 | Pre-Azure Supabase Nano scratch smoke (9 VUs) | Identified Nano OOM ceiling and feed-query optimizations before Azure migration. |
| W15 (Azure) | `smoke` → `beta` → `launch` → `busy` → `stress-1k` on `skilient-preview-rg` | Pending first CI execution after W15 branch merges / secrets are configured. |
