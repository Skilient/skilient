-- trust: report cases, reports and copied chat context, sanctions, appeals, the staff audit log (trust's own rows
-- and a copy of every service's audit.recorded), feedback, platform config with a JSON schema per key, view-as
-- sessions, service signals, web vitals, alert state, metrics, and the analytics outbox (ported from
-- 20260929070000_reports.sql, 20261010000000_student_portal.sql (feedback), 20261026000000_ops_shell.sql,
-- 20261027000000_sanctions_appeals.sql, 20261028000000_users_view_as.sql, 20261029000000_config_metrics.sql,
-- 20261104000000_analytics.sql, 20261105000000_alerts.sql and later migrations that add a target, key or call;
-- docs/azure/trust-function-bins.md). Forward-only. Every table: row-level security enabled and forced, one policy
-- for the owning role (docs/azure/prd.md, "Layout"). No foreign keys to other services' data: ids are plain uuids.

-- ---------------------------------------------------------------------------------------------------------------
-- Reports and cases
-- ---------------------------------------------------------------------------------------------------------------
create table trust.report_cases (
  id uuid primary key,
  target_type text not null check (target_type in ('post', 'comment', 'message', 'profile', 'venture', 'society', 'event', 'event_registration', 'record_entry', 'swap')),
  target_id uuid not null,
  owner_id uuid,
  -- What was reported, as its owner showed it when the case was opened (names included, as the stack stored them).
  snapshot jsonb not null default '{}' check (jsonb_typeof(snapshot) = 'object'),
  reports integer not null default 0 check (reports >= 0),
  soft_signal boolean not null default false,
  status text not null default 'open' check (status in ('open', 'dismissed', 'removed', 'warned')),
  opened_at timestamptz not null default now(),
  last_reported_at timestamptz not null default now(),
  claimed_by uuid,
  claimed_at timestamptz,
  resolved_by uuid,
  resolved_at timestamptz,
  resolution_reason text,
  unique (target_type, target_id)
);
create index report_cases_status_idx on trust.report_cases (status, opened_at);
create index report_cases_owner_idx on trust.report_cases (owner_id);

create table trust.reports (
  id uuid primary key,
  case_id uuid not null references trust.report_cases (id) on delete cascade,
  reporter_id uuid not null,
  target_type text not null,
  target_id uuid not null,
  reason text not null check (reason in ('spam', 'harassment', 'inappropriate', 'misinformation', 'impersonation', 'other')),
  detail text check (char_length(detail) <= 500),
  created_at timestamptz not null default now(),
  unique (reporter_id, target_type, target_id)
);
create index reports_case_idx on trust.reports (case_id);

-- The reported message and up to 10 earlier ones, copied when the report is made (never shown outside /ops).
create table trust.report_messages (
  report_id uuid not null references trust.reports (id) on delete cascade,
  message_id uuid not null,
  sender_id uuid,
  body text not null default '',
  had_image boolean not null default false,
  sent_at timestamptz not null,
  is_reported boolean not null default false,
  primary key (report_id, message_id)
);

-- ---------------------------------------------------------------------------------------------------------------
-- Sanctions and appeals
-- ---------------------------------------------------------------------------------------------------------------
create table trust.sanctions (
  id uuid primary key,
  user_id uuid,
  org_id uuid,
  kind text not null check (kind in ('warn', 'suspend', 'ban', 'throttle')),
  until timestamptz,
  per_day integer check (per_day between 1 and 1000),
  reason text not null check (char_length(reason) between 3 and 500),
  staff_id uuid,
  case_id uuid references trust.report_cases (id) on delete set null,
  created_at timestamptz not null default now(),
  lifted_at timestamptz,
  lifted_by uuid,
  lift_reason text,
  check ((user_id is null) <> (org_id is null)),
  check (kind <> 'throttle' or (org_id is not null and per_day is not null))
);
create index sanctions_user_idx on trust.sanctions (user_id, created_at desc);
create index sanctions_org_idx on trust.sanctions (org_id, created_at desc);
create index sanctions_case_idx on trust.sanctions (case_id);

create table trust.appeals (
  id uuid primary key,
  decision_type text not null check (decision_type in ('sanction', 'report_case', 'cv_revocation', 'credential', 'code_check', 'record_revocation')),
  decision_id uuid not null,
  appellant_id uuid not null,
  org_id uuid,
  body text not null check (char_length(body) between 10 and 2000),
  original_staff_id uuid,
  decider_role text not null check (decider_role in ('moderator', 'trust_reviewer', 'accounts', 'super_admin')),
  summary jsonb not null default '{}',
  filed_by uuid,
  status text not null default 'pending' check (status in ('pending', 'upheld', 'overturned')),
  claimed_by uuid,
  claimed_at timestamptz,
  decided_by uuid,
  decided_at timestamptz,
  decision_reason text,
  outcome jsonb not null default '{}',
  created_at timestamptz not null default now(),
  unique (decision_type, decision_id),
  -- appeals_guard: never decided or claimed by the original decider.
  check (decided_by is distinct from original_staff_id or decided_by is null),
  check (claimed_by is distinct from original_staff_id or claimed_by is null)
);
create index appeals_status_idx on trust.appeals (status, created_at);
create index appeals_appellant_idx on trust.appeals (appellant_id);

-- ---------------------------------------------------------------------------------------------------------------
-- The audit log: trust's own staff writes (with before and after) and a copy of every service's audit.recorded
-- (ids only; the full row stays with its service). Append-only: trust may insert and read, never change.
-- ---------------------------------------------------------------------------------------------------------------
create table trust.audit_log (
  id uuid primary key,
  service text not null default 'trust' check (service ~ '^[a-z][a-z0-9-]{1,30}$'),
  staff_id uuid,
  action text not null check (action ~ '^[a-z][a-z0-9_.]{0,99}$'),
  target_type text not null,
  target_id text not null,
  reason text,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now()
);
create index audit_log_created_idx on trust.audit_log (created_at desc, id);
create index audit_log_staff_idx on trust.audit_log (staff_id, created_at desc);
create index audit_log_target_idx on trust.audit_log (target_type, target_id, created_at desc);
create index audit_log_action_idx on trust.audit_log (action, created_at desc);

-- ---------------------------------------------------------------------------------------------------------------
-- Feedback
-- ---------------------------------------------------------------------------------------------------------------
create table trust.feedback (
  id uuid primary key,
  user_id uuid not null,
  type text not null check (type in ('bug', 'idea', 'confusing', 'praise')),
  body text not null check (char_length(body) between 3 and 2000),
  screenshot_path text unique,
  page text,
  device text,
  app_version text,
  status text not null default 'received' check (status in ('received', 'reviewing', 'planned', 'shipped', 'wont_do')),
  staff_reply text check (char_length(staff_reply) <= 2000),
  replied_at timestamptz,
  claimed_by uuid,
  claimed_at timestamptz,
  created_at timestamptz not null default now()
);
create index feedback_user_idx on trust.feedback (user_id, created_at desc);
create index feedback_status_idx on trust.feedback (status, created_at);

-- ---------------------------------------------------------------------------------------------------------------
-- Platform config: one row per key with its JSON schema (Zod in the service), and every saved version.
-- ---------------------------------------------------------------------------------------------------------------
create table trust.config_keys (
  key text primary key check (key ~ '^[a-z][a-z0-9_.]{1,80}$'),
  area text not null check (area ~ '^[a-z_]{2,30}$'),
  description text not null check (char_length(description) between 3 and 300),
  applies text not null check (applies in ('now', 'next_nightly')),
  schema jsonb not null check (jsonb_typeof(schema) = 'object'),
  updated_at timestamptz not null default now()
);

create table trust.config (
  key text not null references trust.config_keys (key),
  version integer not null check (version >= 1),
  value jsonb not null,
  reason text not null check (char_length(btrim(reason)) between 3 and 500),
  staff_id uuid,
  effective_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  primary key (key, version)
);

-- ---------------------------------------------------------------------------------------------------------------
-- View-as sessions: one hour, the pages opened recorded.
-- ---------------------------------------------------------------------------------------------------------------
create table trust.view_sessions (
  id uuid primary key,
  staff_id uuid not null,
  user_id uuid not null,
  reason text not null check (char_length(reason) between 3 and 500),
  started_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '1 hour',
  pages text[] not null default '{}'
);
create index view_sessions_staff_idx on trust.view_sessions (staff_id, user_id, started_at desc);
create index view_sessions_user_idx on trust.view_sessions (user_id);

-- ---------------------------------------------------------------------------------------------------------------
-- Monitoring: service signals, web vitals, email delivery receipts, alert state (purged by purge-monitoring).
-- ---------------------------------------------------------------------------------------------------------------
create table trust.service_signals (
  id bigint generated always as identity primary key,
  kind text not null check (kind ~ '^[a-z][a-z0-9_]{1,40}$'),
  value numeric not null default 1,
  created_at timestamptz not null default now()
);
create index service_signals_kind_idx on trust.service_signals (kind, created_at);

create table trust.web_vitals (
  id bigint generated always as identity primary key,
  route text not null check (route ~ '^/[A-Za-z0-9/:_.-]{0,120}$'),
  metric text not null check (metric in ('LCP', 'INP', 'CLS')),
  value numeric not null check (value >= 0 and value < 600000),
  created_at timestamptz not null default now()
);
create index web_vitals_metric_idx on trust.web_vitals (metric, created_at);

create table trust.email_receipts (
  event_key text primary key check (event_key ~ '^[0-9a-f]{64}$'),
  created_at timestamptz not null default now()
);

create table trust.alert_state (
  key text primary key check (char_length(key) between 3 and 200),
  title text not null,
  detail text not null,
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  last_sent_at timestamptz,
  resolved_at timestamptz
);

-- ---------------------------------------------------------------------------------------------------------------
-- Ops metrics, kept from events (signups, posts, messages, ranking runs) and an hourly backlog snapshot.
-- ---------------------------------------------------------------------------------------------------------------
create table trust.metric_counts (
  day date not null,
  metric text not null check (metric ~ '^[a-z_]{2,40}$'),
  label text not null default '',
  value integer not null default 0,
  primary key (metric, day, label)
);

create table trust.metric_snapshots (
  taken_at timestamptz not null,
  metric text not null check (metric ~ '^[a-z_]{2,40}$'),
  label text not null,
  value numeric not null,
  primary key (metric, taken_at, label)
);

-- ---------------------------------------------------------------------------------------------------------------
-- Analytics: the outbox to PostHog EU (ids, enums, numbers and booleans only) and once-only markers.
-- ---------------------------------------------------------------------------------------------------------------
create table trust.analytics_outbox (
  id bigint generated always as identity primary key,
  -- capture | delete_person
  kind text not null check (kind in ('capture', 'delete_person')),
  message jsonb not null check (jsonb_typeof(message) = 'object'),
  tries integer not null default 0,
  visible_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);
create index analytics_outbox_visible_idx on trust.analytics_outbox (visible_at, id);

create table trust.analytics_once (
  user_id uuid not null,
  name text not null check (char_length(name) between 1 and 80),
  created_at timestamptz not null default now(),
  primary key (user_id, name)
);

-- ---------------------------------------------------------------------------------------------------------------
-- Row-level security and grants: one policy for svc_trust per table; a grant for every statement trust makes.
-- ---------------------------------------------------------------------------------------------------------------
alter table trust.report_cases enable row level security;
alter table trust.report_cases force row level security;
create policy report_cases_owner on trust.report_cases for all to svc_trust using (true) with check (true);
grant select, insert, update, delete on trust.report_cases to svc_trust;

alter table trust.reports enable row level security;
alter table trust.reports force row level security;
create policy reports_owner on trust.reports for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.reports to svc_trust;

alter table trust.report_messages enable row level security;
alter table trust.report_messages force row level security;
create policy report_messages_owner on trust.report_messages for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.report_messages to svc_trust;

alter table trust.sanctions enable row level security;
alter table trust.sanctions force row level security;
create policy sanctions_owner on trust.sanctions for all to svc_trust using (true) with check (true);
-- sanctions_role_limits: a sanction is never edited, only lifted (or its user or case cleared on deletion).
grant select, insert, delete on trust.sanctions to svc_trust;
grant update (lifted_at, lifted_by, lift_reason, user_id, case_id) on trust.sanctions to svc_trust;

alter table trust.appeals enable row level security;
alter table trust.appeals force row level security;
create policy appeals_owner on trust.appeals for all to svc_trust using (true) with check (true);
-- appeals_guard: the decision and the text never change.
grant select, insert, delete on trust.appeals to svc_trust;
grant update (status, claimed_by, claimed_at, decided_by, decided_at, decision_reason, outcome) on trust.appeals to svc_trust;

alter table trust.audit_log enable row level security;
alter table trust.audit_log force row level security;
create policy audit_log_owner on trust.audit_log for all to svc_trust using (true) with check (true);
grant select, insert on trust.audit_log to svc_trust;

alter table trust.feedback enable row level security;
alter table trust.feedback force row level security;
create policy feedback_owner on trust.feedback for all to svc_trust using (true) with check (true);
grant select, insert, update, delete on trust.feedback to svc_trust;

alter table trust.config_keys enable row level security;
alter table trust.config_keys force row level security;
create policy config_keys_owner on trust.config_keys for all to svc_trust using (true) with check (true);
grant select on trust.config_keys to svc_trust;

alter table trust.config enable row level security;
alter table trust.config force row level security;
create policy config_owner on trust.config for all to svc_trust using (true) with check (true);
-- Append-only (config_append_only): a version is never changed.
grant select, insert on trust.config to svc_trust;

alter table trust.view_sessions enable row level security;
alter table trust.view_sessions force row level security;
create policy view_sessions_owner on trust.view_sessions for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.view_sessions to svc_trust;
grant update (pages) on trust.view_sessions to svc_trust;

alter table trust.service_signals enable row level security;
alter table trust.service_signals force row level security;
create policy service_signals_owner on trust.service_signals for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.service_signals to svc_trust;

alter table trust.web_vitals enable row level security;
alter table trust.web_vitals force row level security;
create policy web_vitals_owner on trust.web_vitals for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.web_vitals to svc_trust;

alter table trust.email_receipts enable row level security;
alter table trust.email_receipts force row level security;
create policy email_receipts_owner on trust.email_receipts for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.email_receipts to svc_trust;

alter table trust.alert_state enable row level security;
alter table trust.alert_state force row level security;
create policy alert_state_owner on trust.alert_state for all to svc_trust using (true) with check (true);
grant select, insert, update, delete on trust.alert_state to svc_trust;

alter table trust.metric_counts enable row level security;
alter table trust.metric_counts force row level security;
create policy metric_counts_owner on trust.metric_counts for all to svc_trust using (true) with check (true);
grant select, insert, update, delete on trust.metric_counts to svc_trust;

alter table trust.metric_snapshots enable row level security;
alter table trust.metric_snapshots force row level security;
create policy metric_snapshots_owner on trust.metric_snapshots for all to svc_trust using (true) with check (true);
grant select, insert, update, delete on trust.metric_snapshots to svc_trust;

alter table trust.analytics_outbox enable row level security;
alter table trust.analytics_outbox force row level security;
create policy analytics_outbox_owner on trust.analytics_outbox for all to svc_trust using (true) with check (true);
grant select, insert, update, delete on trust.analytics_outbox to svc_trust;

alter table trust.analytics_once enable row level security;
alter table trust.analytics_once force row level security;
create policy analytics_once_owner on trust.analytics_once for all to svc_trust using (true) with check (true);
grant select, insert, delete on trust.analytics_once to svc_trust;

-- ---------------------------------------------------------------------------------------------------------------
-- The 47 config keys and their schemas, and each key's value as the stack holds it today, at its current version (the
-- cutover imports the history over these; W14).
-- ---------------------------------------------------------------------------------------------------------------
insert into trust.config_keys (key, area, description, applies, schema) values
  ('alerts.limits', 'alerts', 'Alert thresholds and the cooldown between repeat emails while a problem lasts.', 'now', '{"type": "object", "required": ["cooldown_hours", "queue_stuck_minutes", "job_slow_minutes", "connections_ratio", "storage_ratio", "database_bytes", "bounce_rate", "bounce_min_sample", "github_headroom", "lcp_ms", "inp_ms", "vitals_min_sample", "vitals_daily_cap"], "properties": {"inp_ms": {"type": "integer", "minimum": 10}, "lcp_ms": {"type": "integer", "minimum": 100}, "bounce_rate": {"type": "number", "maximum": 1, "exclusiveMinimum": 0}, "storage_ratio": {"type": "number", "maximum": 1, "exclusiveMinimum": 0}, "cooldown_hours": {"type": "number", "maximum": 168, "minimum": 1}, "database_bytes": {"type": "integer", "minimum": 1}, "github_headroom": {"type": "number", "maximum": 1, "exclusiveMinimum": 0}, "job_slow_minutes": {"type": "integer", "maximum": 1440, "minimum": 5}, "vitals_daily_cap": {"type": "integer", "minimum": 100}, "bounce_min_sample": {"type": "integer", "minimum": 1}, "connections_ratio": {"type": "number", "maximum": 1, "exclusiveMinimum": 0}, "vitals_min_sample": {"type": "integer", "minimum": 1}, "queue_stuck_minutes": {"type": "integer", "maximum": 1440, "minimum": 5}}, "additionalProperties": false}'::jsonb),
  ('alerts.recipients', 'alerts', 'Email addresses that receive operational alerts (job failures, payments, quotas, performance).', 'now', '{"type": "array", "items": {"type": "string", "format": "email", "maxLength": 254}, "maxItems": 5, "uniqueItems": true}'::jsonb),
  ('analytics.muted_events', 'analytics', 'Server-side analytics events the worker drops instead of sending to PostHog (to stay inside the free event quota).', 'now', '{"type": "array", "items": {"type": "string", "pattern": "^[a-z][a-z0-9_]{2,40}$"}, "maxItems": 50, "uniqueItems": true}'::jsonb),
  ('billing.add_ons', 'billing', 'Add-on prices and sizes (sponsored posts, contact credits).', 'now', '{"type": "object", "required": ["sponsored_post", "contact_credits"], "properties": {"sponsored_post": {"type": "object", "required": ["pkr", "usd", "days"], "properties": {"pkr": {"type": "number", "minimum": 0}, "usd": {"type": "number", "minimum": 0}, "days": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "contact_credits": {"type": "object", "required": ["max", "min", "pkr", "usd", "days"], "properties": {"max": {"type": "number", "minimum": 0}, "min": {"type": "number", "minimum": 0}, "pkr": {"type": "number", "minimum": 0}, "usd": {"type": "number", "minimum": 0}, "days": {"type": "number", "minimum": 0}}, "additionalProperties": false}}, "additionalProperties": false}'::jsonb),
  ('billing.company', 'billing', 'Company details printed on invoices.', 'now', '{"type": "object", "required": ["ntn", "bank", "strn", "email", "phone", "address", "legal_name", "trading_name"], "properties": {"ntn": {"type": "string", "maxLength": 500}, "bank": {"type": "object", "required": ["iban", "swift", "branch", "bank_name", "account_title"], "properties": {"iban": {"type": "string", "maxLength": 500}, "swift": {"type": "string", "maxLength": 500}, "branch": {"type": "string", "maxLength": 500}, "bank_name": {"type": "string", "maxLength": 500}, "account_title": {"type": "string", "maxLength": 500}}, "additionalProperties": false}, "strn": {"type": "string", "maxLength": 500}, "email": {"type": "string", "maxLength": 500}, "phone": {"type": "string", "maxLength": 500}, "address": {"type": "string", "maxLength": 500}, "legal_name": {"type": "string", "maxLength": 500}, "trading_name": {"type": "string", "maxLength": 500}}, "additionalProperties": false}'::jsonb),
  ('billing.hire_fees', 'billing', 'Hiring fees in PKR by kind of hire.', 'now', '{"type": "object", "required": ["intern", "full_time"], "properties": {"intern": {"type": "number", "minimum": 0}, "full_time": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('billing.lifecycle', 'billing', 'Trials, retries, grace and reminders for subscriptions.', 'now', '{"type": "object", "required": ["grace_days", "retry_days", "trial_days", "reminder_days", "checkout_minutes", "hire_fee_due_days", "licence_grace_days", "licence_terms_days", "migrated_grant_days", "offer_follow_up_days", "hire_fee_dispute_days", "sponsorship_notice_days"], "properties": {"grace_days": {"type": "number", "minimum": 0}, "retry_days": {"type": "array", "items": {"type": "number", "minimum": 0}, "maxItems": 500}, "trial_days": {"type": "number", "minimum": 0}, "reminder_days": {"type": "array", "items": {"type": "number", "minimum": 0}, "maxItems": 500}, "checkout_minutes": {"type": "number", "minimum": 0}, "hire_fee_due_days": {"type": "number", "minimum": 0}, "licence_grace_days": {"type": "number", "minimum": 0}, "licence_terms_days": {"type": "number", "minimum": 0}, "migrated_grant_days": {"type": "number", "minimum": 0}, "offer_follow_up_days": {"type": "number", "minimum": 0}, "hire_fee_dispute_days": {"type": "number", "minimum": 0}, "sponsorship_notice_days": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('billing.live_mode', 'billing', 'Whether payments are live (false while on the simulated gateway).', 'now', '{"type": "boolean"}'::jsonb),
  ('billing.simulated_testers', 'billing', 'User ids allowed to pay with the simulated gateway in production.', 'now', '{"type": "array"}'::jsonb),
  ('code_check.limits', 'code_check', 'Code-check timings, sizes and the pass mark.', 'now', '{"type": "object", "required": ["minutes", "due_hours", "max_lines", "min_lines", "answer_max", "pass_parts", "ready_days", "retry_days", "grace_seconds"], "properties": {"minutes": {"type": "number", "minimum": 0}, "due_hours": {"type": "number", "minimum": 0}, "max_lines": {"type": "number", "minimum": 0}, "min_lines": {"type": "number", "minimum": 0}, "answer_max": {"type": "number", "minimum": 0}, "pass_parts": {"type": "number", "minimum": 0}, "ready_days": {"type": "number", "minimum": 0}, "retry_days": {"type": "number", "minimum": 0}, "grace_seconds": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('credentials.limits', 'credentials', 'Credential upload limits.', 'now', '{"type": "object", "required": ["max_active", "max_pending", "max_pdf_bytes", "rejected_file_days"], "properties": {"max_active": {"type": "number", "minimum": 0}, "max_pending": {"type": "number", "minimum": 0}, "max_pdf_bytes": {"type": "number", "minimum": 0}, "rejected_file_days": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('endorsements.limits', 'endorsements', 'Endorsement limits (PRD 5.16).', 'now', '{"type": "object", "required": ["per_month", "peer_verified_min", "per_teammate_per_venture"], "properties": {"per_month": {"type": "number", "minimum": 0}, "peer_verified_min": {"type": "number", "minimum": 0}, "per_teammate_per_venture": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('entitlements.test_grants', 'entitlements', 'Test entitlements (setup checklist).', 'now', '{"type": "object"}'::jsonb),
  ('events.ticket_limits', 'events', 'Society event limits: ticket prices, holds, ticket types, sessions, questions, close-out, feedback, receipt retention, disputes and refunds.', 'now', '{"type": "object", "required": ["min_pkr", "max_pkr", "hold_hours", "max_ticket_types", "max_sessions", "max_questions", "closeout_hours", "feedback_days", "receipt_delete_days", "dispute_hours", "refund_flag_days", "feedback_min_group"], "properties": {"max_pkr": {"type": "integer", "maximum": 1000000, "minimum": 1}, "min_pkr": {"type": "integer", "maximum": 100000, "minimum": 1}, "hold_hours": {"type": "integer", "maximum": 168, "minimum": 1}, "max_sessions": {"type": "integer", "maximum": 20, "minimum": 1}, "dispute_hours": {"type": "integer", "maximum": 720, "minimum": 1}, "feedback_days": {"type": "integer", "maximum": 60, "minimum": 1}, "max_questions": {"type": "integer", "maximum": 8, "minimum": 0}, "closeout_hours": {"type": "integer", "maximum": 720, "minimum": 1}, "max_ticket_types": {"type": "integer", "maximum": 5, "minimum": 1}, "refund_flag_days": {"type": "integer", "maximum": 90, "minimum": 1}, "feedback_min_group": {"type": "integer", "maximum": 50, "minimum": 1}, "receipt_delete_days": {"type": "integer", "maximum": 365, "minimum": 7}}, "additionalProperties": false}'::jsonb),
  ('feed.diversity', 'feed', 'Diversity rules for a feed page.', 'now', '{"type": "object", "required": ["seen", "page_size", "same_author_page"], "properties": {"seen": {"type": "number", "minimum": 0}, "page_size": {"type": "number", "minimum": 0}, "same_author_page": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('feed.placement', 'feed', 'Boosts and demotions in feed placement.', 'now', '{"type": "object", "required": ["demoted", "global_boost", "shipped_boost", "shipped_boost_hours", "limited_outside_seed"], "properties": {"demoted": {"type": "number", "minimum": 0}, "global_boost": {"type": "number", "minimum": 0}, "shipped_boost": {"type": "number", "minimum": 0}, "shipped_boost_hours": {"type": "number", "minimum": 0}, "limited_outside_seed": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('feed.relevance', 'feed', 'Relevance multipliers (friends, batch, skills).', 'now', '{"type": "object", "required": ["cap", "friend", "same_batch", "skills_max", "skills_step", "same_program", "follows_venture"], "properties": {"cap": {"type": "number", "minimum": 0}, "friend": {"type": "number", "minimum": 0}, "same_batch": {"type": "number", "minimum": 0}, "skills_max": {"type": "number", "minimum": 0}, "skills_step": {"type": "number", "minimum": 0}, "same_program": {"type": "number", "minimum": 0}, "follows_venture": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('feed.score', 'feed', 'Feed scoring constants (PRD 5.10).', 'now', '{"type": "object", "required": ["base", "bayes_k", "gravity", "conversation", "platform_mean", "friend_commenter", "min_comment_chars", "credible_penalty_max", "credible_penalty_factor"], "properties": {"base": {"type": "number", "minimum": 0}, "bayes_k": {"type": "number", "minimum": 0}, "gravity": {"type": "number", "minimum": 0}, "conversation": {"type": "number", "minimum": 0}, "platform_mean": {"type": "number", "minimum": 0}, "friend_commenter": {"type": "number", "minimum": 0}, "min_comment_chars": {"type": "number", "minimum": 0}, "credible_penalty_max": {"type": "number", "minimum": 0}, "credible_penalty_factor": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('feed.stages', 'feed', 'When a post moves between feed stages, and how many reports hold it.', 'now', '{"type": "object", "required": ["seed_hours", "seed_views", "full_answers", "held_reports", "boost_answers", "full_positive", "boost_positive", "demote_answers", "full_commenters", "boost_commenters", "demote_hide_rate", "demote_min_views", "boost_universities", "demote_credible_negative"], "properties": {"seed_hours": {"type": "number", "minimum": 0}, "seed_views": {"type": "number", "minimum": 0}, "full_answers": {"type": "number", "minimum": 0}, "held_reports": {"type": "number", "minimum": 0}, "boost_answers": {"type": "number", "minimum": 0}, "full_positive": {"type": "number", "minimum": 0}, "boost_positive": {"type": "number", "minimum": 0}, "demote_answers": {"type": "number", "minimum": 0}, "full_commenters": {"type": "number", "minimum": 0}, "boost_commenters": {"type": "number", "minimum": 0}, "demote_hide_rate": {"type": "number", "minimum": 0}, "demote_min_views": {"type": "number", "minimum": 0}, "boost_universities": {"type": "number", "minimum": 0}, "demote_credible_negative": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('feed.window', 'feed', 'How far back and how many candidates the feed considers.', 'now', '{"type": "object", "required": ["candidates", "max_age_days", "session_minutes", "shipped_age_days", "exploration_every", "exploration_max_hours", "score_pool"], "properties": {"candidates": {"type": "number", "minimum": 0}, "score_pool": {"type": "integer", "minimum": 1}, "max_age_days": {"type": "number", "minimum": 0}, "session_minutes": {"type": "number", "minimum": 0}, "shipped_age_days": {"type": "number", "minimum": 0}, "exploration_every": {"type": "number", "minimum": 0}, "exploration_max_hours": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('github.ai_agents', 'github', 'AI coding agents whose commits count as AI-assisted work when they arrive in a pull request the student opened and merged. "match": a git author email or GitHub login.', 'now', '{"type": "array", "items": {"type": "object", "required": ["match", "name"], "properties": {"name": {"type": "string", "maxLength": 60, "minLength": 1}, "match": {"type": "string", "maxLength": 200, "minLength": 3}}, "additionalProperties": false}}'::jsonb),
  ('graduates.rule', 'graduates', 'The day students graduate each year.', 'now', '{"type": "object", "required": ["day", "month"], "properties": {"day": {"type": "number", "minimum": 0}, "month": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('marketing.live_at_min', 'marketing', 'Verified students a live university needs before "Live at" lists it.', 'now', '{"type": "integer", "minimum": 1}'::jsonb),
  ('marketing.stats_min', 'marketing', 'The smallest landing-page total that is shown (verified students, ventures, shipped ventures).', 'now', '{"type": "integer", "minimum": 1}'::jsonb),
  ('openings.limits', 'openings', 'Openings: items per category page, and how many informative posts This week lists (and the fewest "informative" answers a post needs).', 'now', '{"type": "object", "required": ["page", "this_week_posts", "this_week_min_informative"], "properties": {"page": {"type": "integer", "maximum": 100, "minimum": 10}, "this_week_posts": {"type": "integer", "maximum": 20, "minimum": 1}, "this_week_min_informative": {"type": "integer", "maximum": 50, "minimum": 1}}, "additionalProperties": false}'::jsonb),
  ('org.trial_limits', 'org', 'Organisation trial limits (test use).', 'now', '{"type": "object"}'::jsonb),
  ('paths.seed', 'paths', 'Paths: the roles, their skills in starter order, and when data takes over (seniors, share of the role, tier). Applied by the weekly paths-weekly run.', 'now', '{"type": "object", "required": ["min_seniors", "min_share", "min_tier", "max_follows", "roles"], "properties": {"roles": {"type": "array", "items": {"type": "object", "required": ["role", "name", "pictogram", "skills"], "properties": {"name": {"type": "string", "maxLength": 40, "minLength": 2}, "role": {"type": "string", "pattern": "^[a-z][a-z0-9-]{1,30}$"}, "skills": {"type": "array", "items": {"type": "string", "pattern": "^[a-z0-9][a-z0-9-]{0,39}$"}, "maxItems": 20, "minItems": 3, "uniqueItems": true}, "pictogram": {"enum": ["browser", "database", "device-mobile", "chart-line", "brain", "cloud", "pen-nib", "compass"]}}, "additionalProperties": false}, "maxItems": 16, "minItems": 1}, "min_tier": {"enum": ["spark", "flare", "shine", "radiant", "luminary"]}, "min_share": {"type": "number", "maximum": 1, "minimum": 0.3}, "max_follows": {"type": "integer", "maximum": 4, "minimum": 1}, "min_seniors": {"type": "integer", "maximum": 1000, "minimum": 10}}, "additionalProperties": false}'::jsonb),
  ('portals.enabled', 'portals', 'Which portals are open. While one is off its routes answer 404, its signup is refused and student pages hide its parts.', 'now', '{"type": "object", "required": ["recruiter", "university", "faculty"], "properties": {"faculty": {"type": "boolean"}, "recruiter": {"type": "boolean"}, "university": {"type": "boolean"}}, "additionalProperties": false}'::jsonb),
  ('ranking.formula', 'ranking', 'Ranking weights, caps and decay. The nightly run reads it when it starts; its version is the formula version.', 'next_nightly', '{"type": "object", "required": ["caps", "work", "decay", "rings", "tiers", "skills", "momentum", "penalties", "batch_size", "complexity", "rapid_gain", "credentials", "endorsements", "record"], "properties": {"caps": {"type": "object", "required": ["work", "skills", "momentum", "credentials", "endorsements", "record"], "properties": {"work": {"type": "number", "minimum": 0}, "record": {"type": "number", "minimum": 0}, "skills": {"type": "number", "minimum": 0}, "momentum": {"type": "number", "minimum": 0}, "credentials": {"type": "number", "minimum": 0}, "endorsements": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "work": {"type": "object", "required": ["member", "pr_cap", "creator", "pr_points", "venture_points", "unconfirmed_entry"], "properties": {"member": {"type": "number", "minimum": 0}, "pr_cap": {"type": "number", "minimum": 0}, "creator": {"type": "number", "minimum": 0}, "pr_points": {"type": "number", "minimum": 0}, "venture_points": {"type": "number", "minimum": 0}, "unconfirmed_entry": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "decay": {"type": "object", "required": ["floor", "weekly", "grace_days"], "properties": {"floor": {"type": "number", "minimum": 0}, "weekly": {"type": "number", "minimum": 0}, "grace_days": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "rings": {"type": "object", "required": ["window_days"], "properties": {"window_days": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "tiers": {"type": "object", "required": ["flare", "shine", "spark", "radiant", "luminary", "drop_days", "radiant_top", "shine_level", "luminary_top", "flare_ventures", "shine_completed", "flare_endorsements"], "properties": {"flare": {"type": "number", "minimum": 0}, "shine": {"type": "number", "minimum": 0}, "spark": {"type": "number", "minimum": 0}, "radiant": {"type": "number", "minimum": 0}, "luminary": {"type": "number", "minimum": 0}, "drop_days": {"type": "number", "minimum": 0}, "radiant_top": {"type": "number", "minimum": 0}, "shine_level": {"type": "number", "minimum": 0}, "luminary_top": {"type": "number", "minimum": 0}, "flare_ventures": {"type": "number", "minimum": 0}, "shine_completed": {"type": "number", "minimum": 0}, "flare_endorsements": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "record": {"type": "object", "required": ["president", "officer", "places", "finalist", "min_entrants", "volunteer_hour", "volunteer_year_cap", "society_cap", "hold_days"], "properties": {"places": {"type": "object", "additionalProperties": {"type": "number", "minimum": 0}}, "officer": {"type": "number", "minimum": 0}, "finalist": {"type": "number", "minimum": 0}, "hold_days": {"type": "integer", "minimum": 0}, "president": {"type": "number", "minimum": 0}, "society_cap": {"type": "number", "minimum": 0}, "min_entrants": {"type": "integer", "minimum": 1}, "volunteer_hour": {"type": "number", "minimum": 0}, "volunteer_year_cap": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "skills": {"type": "object", "required": ["span_bonus", "level_points", "span_categories"], "properties": {"span_bonus": {"type": "number", "minimum": 0}, "level_points": {"type": "object", "required": ["2", "3", "4"], "properties": {"2": {"type": "number", "minimum": 0}, "3": {"type": "number", "minimum": 0}, "4": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "span_categories": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "momentum": {"type": "object", "required": ["weeks", "join_cap", "join_hours", "confirm_cap", "content_cap", "join_points", "min_answers", "week_points", "confirm_points", "citizenship_cap", "consistency_cap", "min_non_friends"], "properties": {"weeks": {"type": "number", "minimum": 0}, "join_cap": {"type": "number", "minimum": 0}, "join_hours": {"type": "number", "minimum": 0}, "confirm_cap": {"type": "number", "minimum": 0}, "content_cap": {"type": "number", "minimum": 0}, "join_points": {"type": "number", "minimum": 0}, "min_answers": {"type": "number", "minimum": 0}, "week_points": {"type": "number", "minimum": 0}, "confirm_points": {"type": "number", "minimum": 0}, "citizenship_cap": {"type": "number", "minimum": 0}, "consistency_cap": {"type": "number", "minimum": 0}, "min_non_friends": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "penalties": {"type": "object", "required": ["low", "high", "medium", "months"], "properties": {"low": {"type": "number", "minimum": 0}, "high": {"type": "number", "minimum": 0}, "medium": {"type": "number", "minimum": 0}, "months": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "batch_size": {"type": "number", "minimum": 0}, "complexity": {"type": "object", "required": ["base", "span", "max_tags", "min_team", "min_weeks", "team_range", "weeks_range", "max_extra_deliverables"], "properties": {"base": {"type": "number", "minimum": 0}, "span": {"type": "number", "minimum": 0}, "max_tags": {"type": "number", "minimum": 0}, "min_team": {"type": "number", "minimum": 0}, "min_weeks": {"type": "number", "minimum": 0}, "team_range": {"type": "number", "minimum": 0}, "weeks_range": {"type": "number", "minimum": 0}, "max_extra_deliverables": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "rapid_gain": {"type": "object", "required": ["points", "completions", "completion_days"], "properties": {"points": {"type": "number", "minimum": 0}, "completions": {"type": "number", "minimum": 0}, "completion_days": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "credentials": {"type": "object", "required": ["points", "recognised"], "properties": {"points": {"type": "number", "minimum": 0}, "recognised": {"type": "number", "minimum": 0}}, "additionalProperties": false}, "endorsements": {"type": "object", "required": ["mutual", "points", "tier_weights"], "properties": {"mutual": {"type": "number", "minimum": 0}, "points": {"type": "number", "minimum": 0}, "tier_weights": {"type": "object", "required": ["raw", "none", "flare", "shine", "spark", "radiant", "luminary"], "properties": {"raw": {"type": "number", "minimum": 0}, "none": {"type": "number", "minimum": 0}, "flare": {"type": "number", "minimum": 0}, "shine": {"type": "number", "minimum": 0}, "spark": {"type": "number", "minimum": 0}, "radiant": {"type": "number", "minimum": 0}, "luminary": {"type": "number", "minimum": 0}}, "additionalProperties": false}}, "additionalProperties": false}}, "additionalProperties": false}'::jsonb),
  ('record.limits', 'record', 'The Record: how long held entries wait for a claim, pins, share links, CV entries and the signing batch.', 'now', '{"type": "object", "required": ["claim_days", "pins", "share_links", "cv_entries", "batch"], "properties": {"pins": {"type": "integer", "maximum": 6, "minimum": 0}, "batch": {"type": "integer", "maximum": 500, "minimum": 1}, "claim_days": {"type": "integer", "maximum": 365, "minimum": 7}, "cv_entries": {"type": "integer", "maximum": 20, "minimum": 0}, "share_links": {"type": "integer", "maximum": 50, "minimum": 1}}, "additionalProperties": false}'::jsonb),
  ('recruit.limits', 'recruit', 'Recruiter contact and invite limits.', 'now', '{"type": "object", "required": ["invite_days", "max_message", "min_message", "daily_contacts", "spam_decline_rate", "spam_min_requests", "contact_expiry_days", "decline_cooloff_days"], "properties": {"invite_days": {"type": "number", "minimum": 0}, "max_message": {"type": "number", "minimum": 0}, "min_message": {"type": "number", "minimum": 0}, "daily_contacts": {"type": "number", "minimum": 0}, "spam_decline_rate": {"type": "number", "minimum": 0}, "spam_min_requests": {"type": "number", "minimum": 0}, "contact_expiry_days": {"type": "number", "minimum": 0}, "decline_cooloff_days": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('societies.limits', 'societies', 'Limits on societies: officers, induction questions and round length, when undecided applications are declined, and the review promise.', 'now', '{"type": "object", "required": ["max_officers", "induction_questions", "induction_max_days", "undecided_decline_days", "review_days"], "properties": {"review_days": {"type": "integer", "maximum": 14, "minimum": 1}, "max_officers": {"type": "integer", "maximum": 50, "minimum": 1}, "induction_max_days": {"type": "integer", "maximum": 90, "minimum": 1}, "induction_questions": {"type": "integer", "maximum": 10, "minimum": 0}, "undecided_decline_days": {"type": "integer", "maximum": 60, "minimum": 1}}, "additionalProperties": false}'::jsonb),
  ('storage.quota_bytes', 'storage', 'Storage quota shown to staff (Free plan: 1 GB).', 'now', '{"type": "number", "minimum": 0}'::jsonb),
  ('survey.appropriate_flag_min', 'survey', 'Platform setting survey.appropriate_flag_min.', 'now', '{"type": "number", "minimum": 0}'::jsonb),
  ('survey.change_minutes', 'survey', 'Platform setting survey.change_minutes.', 'now', '{"type": "number", "minimum": 0}'::jsonb),
  ('survey.min_latency_ms', 'survey', 'Platform setting survey.min_latency_ms.', 'now', '{"type": "number", "minimum": 0}'::jsonb),
  ('survey.public_min', 'survey', 'Platform setting survey.public_min.', 'now', '{"type": "number", "minimum": 0}'::jsonb),
  ('survey.shares', 'survey', 'Platform setting survey.shares.', 'now', '{"type": "object", "required": ["rest", "informative", "interesting"], "properties": {"rest": {"type": "number", "minimum": 0}, "informative": {"type": "number", "minimum": 0}, "interesting": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('survey.weights', 'survey', 'Platform setting survey.weights.', 'now', '{"type": "object", "required": ["new_account", "straight_liner", "new_account_days", "friend_or_teammate", "straight_liner_min"], "properties": {"new_account": {"type": "number", "minimum": 0}, "straight_liner": {"type": "number", "minimum": 0}, "new_account_days": {"type": "number", "minimum": 0}, "friend_or_teammate": {"type": "number", "minimum": 0}, "straight_liner_min": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('swaps.limits', 'paths', 'Skill swap: request expiry, inactivity close, confirmed minutes per pair a week, open requests, upcoming sessions, and the anti-gaming thresholds.', 'now', '{"type": "object", "required": ["request_days", "inactive_days", "pair_week_minutes", "open_requests", "upcoming_sessions", "rapid_confirms", "rapid_hours", "ring_days"], "properties": {"ring_days": {"type": "integer", "maximum": 180, "minimum": 1}, "rapid_hours": {"type": "integer", "maximum": 168, "minimum": 1}, "request_days": {"type": "integer", "maximum": 30, "minimum": 1}, "inactive_days": {"type": "integer", "maximum": 180, "minimum": 7}, "open_requests": {"type": "integer", "maximum": 20, "minimum": 1}, "rapid_confirms": {"type": "integer", "maximum": 20, "minimum": 2}, "pair_week_minutes": {"type": "integer", "maximum": 2400, "minimum": 60}, "upcoming_sessions": {"type": "integer", "maximum": 10, "minimum": 1}}, "additionalProperties": false}'::jsonb),
  ('tasks.limits', 'paths', 'Proof tasks: active tasks per student, peers per offer, reviews a week per peer, days before 3 more peers, minutes GitHub gets first.', 'now', '{"type": "object", "required": ["active", "peers", "reviews_week", "reoffer_days", "github_wait_minutes"], "properties": {"peers": {"type": "integer", "maximum": 10, "minimum": 1}, "active": {"type": "integer", "maximum": 10, "minimum": 1}, "reoffer_days": {"type": "integer", "maximum": 30, "minimum": 1}, "reviews_week": {"type": "integer", "maximum": 20, "minimum": 1}, "github_wait_minutes": {"type": "integer", "maximum": 1440, "minimum": 5}}, "additionalProperties": false}'::jsonb),
  ('teacher.limits', 'teacher', 'Teacher review, idea and supervision limits.', 'now', '{"type": "object", "required": ["review_days", "ideas_per_day", "supervisions_max", "concentration_min", "concentration_days", "endorsement_weight", "review_remind_days", "concentration_share", "grading_cap_default", "grading_teacher_hours", "endorsements_per_month", "per_teammate_per_venture", "open_review_requests_per_venture"], "properties": {"review_days": {"type": "number", "minimum": 0}, "ideas_per_day": {"type": "number", "minimum": 0}, "supervisions_max": {"type": "number", "minimum": 0}, "concentration_min": {"type": "number", "minimum": 0}, "concentration_days": {"type": "number", "minimum": 0}, "endorsement_weight": {"type": "number", "minimum": 0}, "review_remind_days": {"type": "array", "items": {"type": "number", "minimum": 0}, "maxItems": 500}, "concentration_share": {"type": "number", "minimum": 0}, "grading_cap_default": {"type": "number", "minimum": 0}, "grading_teacher_hours": {"type": "number", "minimum": 0}, "endorsements_per_month": {"type": "number", "minimum": 0}, "per_teammate_per_venture": {"type": "number", "minimum": 0}, "open_review_requests_per_venture": {"type": "number", "minimum": 0}}, "additionalProperties": false}'::jsonb),
  ('uni.test_plans', 'uni', 'University test plans (test use).', 'now', '{"type": "object"}'::jsonb)
;

insert into trust.config (key, version, value, reason)
select v.key, v.version, v.value, v.reason
  from (values
  ('alerts.limits', 1, '{"inp_ms": 200, "lcp_ms": 2500, "bounce_rate": 0.05, "storage_ratio": 0.8, "cooldown_hours": 6, "database_bytes": 524288000, "github_headroom": 0.2, "job_slow_minutes": 10, "vitals_daily_cap": 20000, "bounce_min_sample": 20, "connections_ratio": 0.8, "vitals_min_sample": 50, "queue_stuck_minutes": 30}'::jsonb, 'PRD 10 alert thresholds. database_bytes is the plan''s database size (Free 500 MB; raise it on Pro).'),
  ('alerts.recipients', 3, '[]'::jsonb, 'worker test'),
  ('analytics.muted_events', 3, '[]'::jsonb, 'worker test'),
  ('billing.add_ons', 1, '{"sponsored_post": {"pkr": 5000, "usd": 18, "days": 14}, "contact_credits": {"max": 100, "min": 5, "pkr": 300, "usd": 1.10, "days": 90}}'::jsonb, 'PRD 4a add-on prices (placeholders) and their validity'),
  ('billing.company', 1, '{"ntn": "", "bank": {"iban": "", "swift": "", "branch": "", "bank_name": "", "account_title": ""}, "strn": "", "email": "", "phone": "", "address": "", "legal_name": "", "trading_name": "Skilient"}'::jsonb, 'Phase 10 placeholder: company details printed on invoices; invoices say DRAFT until legal name, NTN and address are set'),
  ('billing.hire_fees', 1, '{"intern": 10000, "full_time": 30000}'::jsonb, 'PRD 4a hiring fee per recorded hire, PKR (placeholder)'),
  ('billing.lifecycle', 1, '{"grace_days": 7, "retry_days": [1, 3, 6], "trial_days": 7, "reminder_days": [7, 3, 1], "checkout_minutes": 60, "hire_fee_due_days": 30, "licence_grace_days": 14, "licence_terms_days": 30, "migrated_grant_days": 30, "offer_follow_up_days": 45, "hire_fee_dispute_days": 14, "sponsorship_notice_days": 30}'::jsonb, 'PRD 4b.5–4b.9 lifecycle timings'),
  ('billing.live_mode', 1, 'false'::jsonb, 'Phase 10: invoices not tied to a gateway payment (hiring fees, licences) are TEST until this is true'),
  ('billing.simulated_testers', 1, '[]'::jsonb, 'Phase 10: user ids allowed to use the simulated gateway in production (staff always may)'),
  ('code_check.limits', 1, '{"minutes": 10, "due_hours": 72, "max_lines": 40, "min_lines": 20, "answer_max": 2000, "pass_parts": 3, "ready_days": 7, "retry_days": 30, "grace_seconds": 30}'::jsonb, 'PRD 5.5 and 5.21 (decisions.md 2026-09-30)'),
  ('credentials.limits', 1, '{"max_active": 20, "max_pending": 5, "max_pdf_bytes": 5242880, "rejected_file_days": 30}'::jsonb, 'PRD 5.19 with the 5 MB PDF limit (decisions.md 2026-09-30)'),
  ('endorsements.limits', 1, '{"per_month": 20, "peer_verified_min": 2, "per_teammate_per_venture": 5}'::jsonb, 'PRD 5.16 launch values (decisions.md 2026-09-30)'),
  ('entitlements.test_grants', 2, '{}'::jsonb, 'Retired in phase 10: entitlement_grants replaces it (nothing reads this key)'),
  ('events.ticket_limits', 1, '{"max_pkr": 10000, "min_pkr": 100, "hold_hours": 24, "max_sessions": 10, "dispute_hours": 72, "feedback_days": 7, "max_questions": 8, "closeout_hours": 72, "max_ticket_types": 5, "refund_flag_days": 14, "feedback_min_group": 5, "receipt_delete_days": 90}'::jsonb, 'PRD 5.31: tickets PKR 100 to 10,000, 24-hour holds, 5 ticket types, 10 sessions, 8 questions, close-out for 72 hours, feedback for 7 days, receipts deleted after 90 days, disputes after 72 hours, unmarked refunds flagged after 14 days, feedback groups under 5 suppressed.'),
  ('feed.diversity', 1, '{"seen": 0.3, "page_size": 20, "same_author_page": 0.5}'::jsonb, 'PRD 5.28'),
  ('feed.placement', 1, '{"demoted": 0.3, "global_boost": 1.5, "shipped_boost": 1.5, "shipped_boost_hours": 24, "limited_outside_seed": 0.4}'::jsonb, 'PRD 5.28'),
  ('feed.relevance', 1, '{"cap": 2.0, "friend": 1.4, "same_batch": 1.1, "skills_max": 1.3, "skills_step": 0.1, "same_program": 1.2, "follows_venture": 1.4}'::jsonb, 'PRD 5.28; program = department + graduation year (decisions.md 2026-09-28)'),
  ('feed.score', 1, '{"base": 0.15, "bayes_k": 10, "gravity": 1.5, "conversation": 0.5, "platform_mean": 0.6, "friend_commenter": 0.5, "min_comment_chars": 10, "credible_penalty_max": 0.8, "credible_penalty_factor": 2}'::jsonb, 'PRD 5.28 launch values'),
  ('feed.stages', 1, '{"seed_hours": 2, "seed_views": 30, "full_answers": 5, "held_reports": 3, "boost_answers": 10, "full_positive": 0.4, "boost_positive": 0.5, "demote_answers": 10, "full_commenters": 3, "boost_commenters": 5, "demote_hide_rate": 0.3, "demote_min_views": 10, "boost_universities": 2, "demote_credible_negative": 0.3}'::jsonb, 'PRD 5.28 trigger table'),
  ('feed.window', 2, '{"candidates": 300, "score_pool": 1000, "max_age_days": 7, "session_minutes": 10, "shipped_age_days": 14, "exploration_every": 5, "exploration_max_hours": 2}'::jsonb, 'Two-step feed ranking: score at most score_pool posts (friends, followed ventures and own posts always; then the newest and the most-discussed)'),
  ('github.ai_agents', 1, '[{"name": "Claude", "match": "noreply@anthropic.com"}, {"name": "Claude", "match": "claude[bot]"}, {"name": "Claude", "match": "claude"}, {"name": "GitHub Copilot", "match": "copilot-swe-agent[bot]"}, {"name": "GitHub Copilot", "match": "198982749+copilot@users.noreply.github.com"}, {"name": "Devin", "match": "devin-ai-integration[bot]"}, {"name": "Cursor", "match": "cursoragent@cursor.com"}, {"name": "Codex", "match": "codex@openai.com"}, {"name": "Codex", "match": "chatgpt-codex-connector[bot]"}]'::jsonb, 'Decisions 2026-10-03: commits by these AI coding agents count as AI-assisted work.'),
  ('graduates.rule', 1, '{"day": 1, "month": 9}'::jsonb, 'Students graduate on 1 September of their graduation year (decisions.md 2026-10-02)'),
  ('marketing.live_at_min', 1, '10'::jsonb, 'Decisions 2026-10-02: "Live at" lists a live university once it has 10 verified students.'),
  ('marketing.stats_min', 1, '200'::jsonb, 'PRD 5.1: a live number shows only once it reaches 200.'),
  ('openings.limits', 1, '{"page": 30, "this_week_posts": 5, "this_week_min_informative": 3}'::jsonb, 'PRD 5.34: category pages show 30 items at a time; This week lists the 5 most informative posts with at least 3 people finding them informative.'),
  ('org.trial_limits', 2, '{}'::jsonb, 'Retired in phase 10: entitlement_grants replaces it (nothing reads this key)'),
  ('paths.seed', 1, '{"roles": [{"name": "Frontend", "role": "frontend", "skills": ["html", "css", "javascript", "typescript", "react", "tailwindcss", "redux", "tanstack-query", "nextjs", "vitest", "playwright"], "pictogram": "browser"}, {"name": "Backend", "role": "backend", "skills": ["javascript", "nodejs", "express", "sql", "postgresql", "typescript", "nestjs", "redis", "docker", "automated-testing", "api-documentation"], "pictogram": "database"}, {"name": "Mobile", "role": "mobile", "skills": ["dart", "flutter", "firebase", "kotlin", "android", "jetpack-compose", "swift", "swiftui", "ios", "react-native", "expo"], "pictogram": "device-mobile"}, {"name": "Data", "role": "data", "skills": ["python", "sql", "pandas", "numpy", "jupyter", "matplotlib", "seaborn", "scipy", "plotly", "postgresql"], "pictogram": "chart-line"}, {"name": "Machine learning", "role": "machine-learning", "skills": ["python", "numpy", "pandas", "jupyter", "matplotlib", "scikit-learn", "tensorflow", "pytorch", "keras", "opencv", "hugging-face-transformers"], "pictogram": "brain"}, {"name": "DevOps", "role": "devops", "skills": ["shell", "docker", "docker-compose", "github-actions", "continuous-integration", "nginx", "kubernetes", "terraform", "ansible", "aws", "helm"], "pictogram": "cloud"}, {"name": "UI/UX", "role": "ui-ux", "skills": ["html", "css", "javascript", "tailwindcss", "bootstrap", "react", "material-ui", "storybook", "d3", "threejs"], "pictogram": "pen-nib"}, {"name": "Product", "role": "product", "skills": ["javascript", "typescript", "react", "nextjs", "nodejs", "postgresql", "supabase", "vercel", "automated-testing", "api-documentation"], "pictogram": "compass"}], "min_tier": "shine", "min_share": 0.6, "max_follows": 2, "min_seniors": 10}'::jsonb, 'PRD 5.32: 8 roles from lib/github/taxonomy/paths.yaml; the order is the starter path until 10 seniors (Shine or higher, 60% of the role at L2) qualify.'),
  ('portals.enabled', 1, '{"faculty": true, "recruiter": false, "university": false}'::jsonb, 'Student-first track (decisions 2026-11-02): recruiter and university portals are off; faculty stays. Switching a portal back on restores its routes and signup.'),
  ('ranking.formula', 2, '{"caps": {"work": 1125, "record": 100, "skills": 500, "momentum": 375, "credentials": 125, "endorsements": 375}, "work": {"member": 1.0, "pr_cap": 200, "creator": 1.3, "pr_points": 10, "venture_points": 150, "unconfirmed_entry": 0.25}, "decay": {"floor": 0.4, "weekly": 0.02, "grace_days": 14}, "rings": {"window_days": 180}, "tiers": {"flare": 250, "shine": 500, "spark": 100, "radiant": 1000, "luminary": 2000, "drop_days": 14, "radiant_top": 0.1, "shine_level": 3, "luminary_top": 0.02, "flare_ventures": 2, "shine_completed": 1, "flare_endorsements": 3}, "record": {"places": {"1": 30, "2": 20, "3": 15}, "officer": 25, "finalist": 10, "hold_days": 30, "president": 35, "society_cap": 50, "min_entrants": 5, "volunteer_hour": 2, "volunteer_year_cap": 20}, "skills": {"span_bonus": 0.1, "level_points": {"2": 15, "3": 20, "4": 25}, "span_categories": 3}, "momentum": {"weeks": 12, "join_cap": 40, "join_hours": 72, "confirm_cap": 40, "content_cap": 175, "join_points": 4, "min_answers": 5, "week_points": 10, "confirm_points": 2, "citizenship_cap": 80, "consistency_cap": 120, "min_non_friends": 3}, "penalties": {"low": 50, "high": 300, "medium": 150, "months": 12}, "batch_size": 500, "complexity": {"base": 0.8, "span": 0.5, "max_tags": 8, "min_team": 2, "min_weeks": 1, "team_range": 4, "weeks_range": 15, "max_extra_deliverables": 3}, "rapid_gain": {"points": 150, "completions": 2, "completion_days": 7}, "credentials": {"points": 40, "recognised": 1.5}, "endorsements": {"mutual": 0.5, "points": 15, "tier_weights": {"raw": 0.5, "none": 0.5, "flare": 0.9, "shine": 1.1, "spark": 0.7, "radiant": 1.3, "luminary": 1.5}}}'::jsonb, 'PRD 5.30 formula v2: adds the Record component (at most 100 points; office-bearer terms, results with 5+ entrants, volunteer hours; 50 per society; attendance never counts)'),
  ('record.limits', 1, '{"pins": 3, "batch": 50, "claim_days": 180, "cv_entries": 8, "share_links": 10}'::jsonb, 'PRD 5.30: unclaimed entries expire after 180 days, 3 pinned highlights, 10 active share links, 8 entries on the CV, 50 entries signed per worker pass.'),
  ('recruit.limits', 1, '{"invite_days": 7, "max_message": 1000, "min_message": 50, "daily_contacts": 50, "spam_decline_rate": 0.8, "spam_min_requests": 10, "contact_expiry_days": 14, "decline_cooloff_days": 90}'::jsonb, 'PRD 5.20 launch values for contact requests and invites'),
  ('societies.limits', 1, '{"review_days": 3, "max_officers": 15, "induction_max_days": 30, "induction_questions": 3, "undecided_decline_days": 14}'::jsonb, 'PRD 5.31: at most 15 officers, 3 induction questions, rounds up to 30 days, undecided applications declined 14 days after the deadline, reviewed within 3 working days.'),
  ('storage.quota_bytes', 1, '1073741824'::jsonb, 'Supabase Free plan storage (decisions.md 2026-09-30)'),
  ('survey.appropriate_flag_min', 1, '3'::jsonb, 'PRD 5.28: 3 Appropriate crosses from non-friends flag the post for /ops'),
  ('survey.change_minutes', 1, '10'::jsonb, 'PRD 5.28: an answer can change for 10 minutes'),
  ('survey.min_latency_ms', 1, '800'::jsonb, 'PRD 5.28: answers under 0.8 s are discarded'),
  ('survey.public_min', 1, '3'::jsonb, 'PRD 5.28: a public part shows from 3 positive answers'),
  ('survey.shares', 1, '{"rest": 0.5, "informative": 0.25, "interesting": 0.25}'::jsonb, 'PRD 5.28 launch values'),
  ('survey.weights', 1, '{"new_account": 0.5, "straight_liner": 0.3, "new_account_days": 3, "friend_or_teammate": 0.5, "straight_liner_min": 20}'::jsonb, 'PRD 5.28 anti-gaming'),
  ('swaps.limits', 1, '{"ring_days": 30, "rapid_hours": 24, "request_days": 7, "inactive_days": 30, "open_requests": 5, "rapid_confirms": 3, "pair_week_minutes": 600, "upcoming_sessions": 3}'::jsonb, 'PRD 5.32: requests expire after 7 days, swaps close after 30 days without a session, 10 confirmed hours per pair a week, 5 open requests per learner, 3 upcoming sessions per swap; 3 confirmations in 24 hours or a three-person cycle in 30 days are flagged.'),
  ('tasks.limits', 1, '{"peers": 3, "active": 3, "reoffer_days": 7, "reviews_week": 5, "github_wait_minutes": 30}'::jsonb, 'PRD 5.32: 3 active tasks per student, 3 peers per offer, 5 reviews a week per peer, 3 more peers after 7 days, GitHub gets 30 minutes before peers are asked.'),
  ('teacher.limits', 1, '{"review_days": 14, "ideas_per_day": 10, "supervisions_max": 15, "concentration_min": 10, "concentration_days": 90, "endorsement_weight": 1.5, "review_remind_days": [7, 12], "concentration_share": 0.3, "grading_cap_default": 10, "grading_teacher_hours": 48, "endorsements_per_month": 40, "per_teammate_per_venture": 5, "open_review_requests_per_venture": 3}'::jsonb, 'PRD 5.21 launch values (decisions.md 2026-10-03)'),
  ('uni.test_plans', 2, '{}'::jsonb, 'Retired in phase 10: entitlement_grants replaces it (nothing reads this key)')

) as v(key, version, value, reason);
