-- W15 Azure load-test database report (docs/azure/prd.md, docs/load-test.md).
-- Schema-agnostic pg_stat_statements report grouped by service role (svc_* via pg_roles),
-- flagging W15 query latency budgets, connection utilization vs max_connections, and
-- DB vCPU per online user (target <= 0.008 vCPU/user).
--
-- Reset stats before each run: SELECT pg_stat_statements_reset();
-- Run right after the load test:
--   psql "$DATABASE_URL" -v run_duration_ms=1800000 -v peak_vus=300 -f apps/web/scripts/load/db-report.sql
--
-- Expected psql variables (safe defaults applied automatically if omitted):
--   :run_duration_ms  -- steady + ramp duration of the load run in milliseconds (default: 1800000 = 30 min)
--   :peak_vus         -- peak concurrent virtual users during the run (default: 300)

\pset footer off
\pset null '(null)'

-- Resolve pg_stat_statements whether installed in `public` (Azure default) or `extensions`.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'extensions') THEN
    PERFORM set_config('search_path', current_setting('search_path') || ', extensions', false);
  END IF;
END $$;

\if :{?run_duration_ms}
\else
  \set run_duration_ms 1800000
\endif
\if :{?peak_vus}
\else
  \set peak_vus 300
\endif

\echo '========================================================================'
\echo '1. Per-service summary (pg_stat_statements grouped by service/identity role)'
\echo '========================================================================'
SELECT coalesce(r.rolname, 'unknown') AS service_role,
       count(*) AS distinct_statements,
       sum(s.calls) AS total_calls,
       round((sum(s.total_exec_time) / 1000.0)::numeric, 2) AS total_exec_s,
       round((sum(s.total_exec_time) / nullif(sum(s.calls), 0))::numeric, 2) AS weighted_mean_ms,
       round(max(s.mean_exec_time + 2 * s.stddev_exec_time)::numeric, 1) AS max_approx_p95_ms
  FROM pg_stat_statements s
  JOIN pg_roles r ON r.oid = s.userid
 WHERE s.dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
   AND (
     r.rolname LIKE 'svc\_%' ESCAPE '\'
     OR r.rolname LIKE '%-core-id'
     OR r.rolname LIKE '%-core-a-id'
     OR r.rolname LIKE '%-core-b-id'
     OR r.rolname LIKE '%-realtime-id'
   )
 GROUP BY r.rolname
 ORDER BY total_exec_s DESC;

\echo ''
\echo '========================================================================'
\echo '2. Top 25 statements by total execution time (current database)'
\echo '========================================================================'
SELECT r.rolname AS service_role,
       left(regexp_replace(s.query, '\s+', ' ', 'g'), 100) AS statement,
       s.calls,
       round(s.mean_exec_time::numeric, 1) AS mean_ms,
       round((s.mean_exec_time + 2 * s.stddev_exec_time)::numeric, 1) AS approx_p95_ms,
       round(s.max_exec_time::numeric, 1) AS max_ms,
       round((s.total_exec_time / 1000.0)::numeric, 2) AS total_s
  FROM pg_stat_statements s
  JOIN pg_roles r ON r.oid = s.userid
 WHERE s.dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
   AND s.calls >= 3
 ORDER BY s.total_exec_time DESC
 LIMIT 25;

\echo ''
\echo '========================================================================'
\echo '3. W15 Budget Violations (approx_p95_ms = mean + 2 * stddev)'
\echo '   - feed queries > 120 ms mean'
\echo '   - read queries > 50 ms mean'
\echo '   - any query > 100 ms approx p95'
\echo '========================================================================'
WITH classified AS (
  SELECT r.rolname AS service_role,
         left(regexp_replace(s.query, '\s+', ' ', 'g'), 100) AS statement,
         s.calls,
         s.mean_exec_time,
         s.mean_exec_time + 2 * s.stddev_exec_time AS approx_p95_ms,
         (s.query ILIKE '%content.posts%'
          OR s.query ILIKE '%content.feed_sessions%'
          OR s.query ILIKE '%content.post_survey_counts%') AS is_feed,
         (ltrim(s.query) ~* '^(select|with)\b'
          AND s.query !~* '\b(insert|update|delete)\b') AS is_read
    FROM pg_stat_statements s
    JOIN pg_roles r ON r.oid = s.userid
   WHERE s.dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
     AND (
       r.rolname LIKE 'svc\_%' ESCAPE '\'
       OR r.rolname LIKE '%-core-id'
       OR r.rolname LIKE '%-core-a-id'
       OR r.rolname LIKE '%-core-b-id'
       OR r.rolname LIKE '%-realtime-id'
     )
     AND s.calls >= 3
)
SELECT service_role,
       statement,
       calls,
       round(mean_exec_time::numeric, 1) AS mean_ms,
       round(approx_p95_ms::numeric, 1) AS approx_p95_ms,
       array_to_string(
         array_remove(ARRAY[
           CASE WHEN is_feed AND mean_exec_time > 120 THEN 'feed > 120ms mean' END,
           CASE WHEN is_read AND NOT is_feed AND mean_exec_time > 50 THEN 'read > 50ms mean' END,
           CASE WHEN approx_p95_ms > 100 THEN 'approx_p95 > 100ms (mean+2*stddev)' END
         ], NULL),
         '; '
       ) AS budget_flags
  FROM classified
 WHERE (is_feed AND mean_exec_time > 120)
    OR (is_read AND NOT is_feed AND mean_exec_time > 50)
    OR approx_p95_ms > 100
 ORDER BY approx_p95_ms DESC, mean_exec_time DESC;

\echo ''
\echo '========================================================================'
\echo '4. Connection usage vs max_connections (PRD 10 alert: > 80%)'
\echo '========================================================================'
WITH limits AS (
  SELECT setting::int AS max_connections
    FROM pg_settings
   WHERE name = 'max_connections'
),
activity AS (
  SELECT count(*) AS total_connections,
         count(*) FILTER (WHERE state = 'active') AS active,
         count(*) FILTER (WHERE state = 'idle') AS idle,
         count(*) FILTER (WHERE state = 'idle in transaction') AS idle_in_tx
    FROM pg_stat_activity
   WHERE datname = current_database()
)
SELECT a.total_connections,
       a.active,
       a.idle,
       a.idle_in_tx,
       l.max_connections,
       round((100.0 * a.total_connections / nullif(l.max_connections, 0))::numeric, 1) AS pct_of_max,
       CASE
         WHEN a.total_connections::numeric / nullif(l.max_connections, 0) > 0.80 THEN 'WARN (>80%)'
         ELSE 'OK'
       END AS status
  FROM activity a
  CROSS JOIN limits l;

\echo ''
\echo 'Connections by service role (current database):'
SELECT coalesce(usename, 'backend') AS role_name,
       count(*) AS connections,
       count(*) FILTER (WHERE state = 'active') AS active,
       count(*) FILTER (WHERE state = 'idle') AS idle,
       count(*) FILTER (WHERE state = 'idle in transaction') AS idle_in_tx
  FROM pg_stat_activity
 WHERE datname = current_database()
 GROUP BY usename
 ORDER BY connections DESC;

\echo ''
\echo '========================================================================'
\echo '5. DB vCPU per online user (W15 target: <= 0.008)'
\echo '   Formula: sum(total_exec_time_ms) / (run_duration_ms * peak_vus)'
\echo '========================================================================'
WITH params AS (
  SELECT (:run_duration_ms)::numeric AS run_duration_ms,
         (:peak_vus)::numeric AS peak_vus
),
totals AS (
  SELECT coalesce(sum(s.total_exec_time), 0)::numeric AS total_exec_ms
    FROM pg_stat_statements s
    JOIN pg_roles r ON r.oid = s.userid
   WHERE s.dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
     AND (
       r.rolname LIKE 'svc\_%' ESCAPE '\'
       OR r.rolname LIKE '%-core-id'
       OR r.rolname LIKE '%-core-a-id'
       OR r.rolname LIKE '%-core-b-id'
       OR r.rolname LIKE '%-realtime-id'
     )
)
SELECT round(t.total_exec_ms, 1) AS svc_total_exec_ms,
       p.run_duration_ms,
       p.peak_vus,
       round(t.total_exec_ms / nullif(p.run_duration_ms * p.peak_vus, 0), 6) AS db_vcpu_per_online_user,
       0.008::numeric AS target_max,
       CASE
         WHEN p.run_duration_ms <= 0 OR p.peak_vus <= 0 THEN 'INVALID_PARAMS'
         WHEN t.total_exec_ms / (p.run_duration_ms * p.peak_vus) <= 0.008 THEN 'PASS'
         ELSE 'FAIL'
       END AS verdict
  FROM totals t
  CROSS JOIN params p;

\echo ''
\echo 'DB vCPU per online user breakdown by service role:'
WITH params AS (
  SELECT (:run_duration_ms)::numeric AS run_duration_ms,
         (:peak_vus)::numeric AS peak_vus
)
SELECT r.rolname AS service_role,
       round(sum(s.total_exec_time)::numeric, 1) AS total_exec_ms,
       round((sum(s.total_exec_time)::numeric / nullif(p.run_duration_ms * p.peak_vus, 0)), 6) AS vcpu_per_online_user
  FROM pg_stat_statements s
  JOIN pg_roles r ON r.oid = s.userid
  CROSS JOIN params p
 WHERE s.dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
   AND (
     r.rolname LIKE 'svc\_%' ESCAPE '\'
     OR r.rolname LIKE '%-core-id'
     OR r.rolname LIKE '%-core-a-id'
     OR r.rolname LIKE '%-core-b-id'
     OR r.rolname LIKE '%-realtime-id'
   )
 GROUP BY r.rolname, p.run_duration_ms, p.peak_vus
 ORDER BY vcpu_per_online_user DESC;
