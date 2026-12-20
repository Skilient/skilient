-- Fix B-tree index usage under RLS on platform.* tables (W15 300-VU load test finding).
-- `current_user` returns `name`, whereas `owner`/`producer` are `text`. Comparing `owner = current_user`
-- without `::text` resolves to `=(text, name)`, which is not in B-tree `text_ops` and forced full
-- sequential scans on `platform.idempotency` (PK `(owner, actor, method, key)`) and
-- `platform.rate_limit_events` (index `(owner, key, created_at)`). Casting `current_user::text`
-- uses `=(text, text)` so Postgres performs O(log N) index scans while preserving identical RLS isolation.

alter policy events_append on platform.events
  with check (producer = current_user::text);

alter policy cursors_own on platform.cursors
  using (owner = current_user::text)
  with check (owner = current_user::text);

alter policy applied_events_own on platform.applied_events
  using (owner = current_user::text)
  with check (owner = current_user::text);

alter policy jobs_own on platform.jobs
  using (owner = current_user::text)
  with check (owner = current_user::text);

alter policy schedules_own on platform.schedules
  using (owner = current_user::text)
  with check (owner = current_user::text);

alter policy idempotency_own on platform.idempotency
  using (owner = current_user::text)
  with check (owner = current_user::text);

alter policy rate_limit_events_own on platform.rate_limit_events
  using (owner = current_user::text)
  with check (owner = current_user::text);
