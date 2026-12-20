-- Key-leading indexes & aggressive autovacuum analyze for high-churn platform tables
-- (W15 300-VU load test finding).
-- Putting the high-cardinality `$1` `key` column first lets Postgres use O(log N) index scans
-- even under RLS (`owner = current_user::text`), and lowering `autovacuum_analyze_threshold`
-- to 50 rows ensures cached empty-table generic plans are invalidated immediately on growth.

create index if not exists idempotency_key_lookup_idx
  on platform.idempotency (key, actor, method, owner);

create index if not exists rate_limit_events_key_created_idx
  on platform.rate_limit_events (key, created_at desc, owner);

alter table platform.idempotency
  set (autovacuum_analyze_threshold = 50, autovacuum_analyze_scale_factor = 0.01);

alter table platform.rate_limit_events
  set (autovacuum_analyze_threshold = 50, autovacuum_analyze_scale_factor = 0.01);
