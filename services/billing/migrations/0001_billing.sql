-- billing (W12): the entitlement registry, plans, grants, usage counters, trials, checkout, subscriptions, payments,
-- gateway events, invoices and their gapless counters, tax rates, add-ons, hiring fees, billing tasks and reminders
-- (docs/azure/prd.md, "Service catalogue"). Tables as the stack's (20261023..25_billing_*.sql) at their latest
-- definitions; foreign keys to other services' tables are gone (ids only); `billing_` prefixes dropped inside the
-- schema. Added: billing details (the province, NTN and address the stack kept on organisations and universities),
-- the copies billing reads (students' facts from profile.updated; billing.* config), the staff audit log, and what
-- was last published as entitlement.changed. Forward-only. Every table: row-level security enabled and forced, one
-- policy for the owning role (prd.md, "Layout").

create type billing.subject as enum ('user', 'org', 'university');
create type billing.grant_source as enum ('plan', 'add_on', 'sponsorship', 'trial', 'admin');
create type billing.entitlement_kind as enum ('bool', 'int', 'limit', 'enum');
create type billing.subscription_status as enum ('trialing', 'active', 'past_due', 'expired', 'cancelled');

-- ---------------------------------------------------------------------------------------------------------------
-- The registry (PRD 4b.3): a key that isn't here (or an alias of one) is denied everywhere
-- ---------------------------------------------------------------------------------------------------------------
create table billing.entitlement_keys (
  key text primary key check (key ~ '^[a-z][a-z_]*(\.[a-z_]+)+$'),
  subject billing.subject not null,
  kind billing.entitlement_kind not null,
  period text not null default 'none' check (period in ('none', 'billing_period', 'month', 'quarter', 'licence_year')),
  free_value jsonb not null,
  levels text[],
  label text not null check (char_length(label) between 2 and 80),
  check ((kind = 'enum') = (levels is not null)),
  check ((kind = 'limit') = (period <> 'none'))
);

create table billing.entitlement_key_aliases (
  alias text primary key,
  key text not null references billing.entitlement_keys (key)
);
create index entitlement_key_aliases_key_idx on billing.entitlement_key_aliases (key);

insert into billing.entitlement_keys (key, subject, kind, period, free_value, levels, label) values
  ('student.plan', 'user', 'enum', 'none', '"free"', array['free', 'pro'], 'Student plan'),
  ('cv.pdf_export', 'user', 'bool', 'none', 'false', null, 'ATS PDF export'),
  ('cv.refresh_on_demand', 'user', 'bool', 'none', 'false', null, 'Refresh your CV anytime'),
  ('cv.templates', 'user', 'int', 'none', '1', null, 'CV layouts'),
  ('cv.insights', 'user', 'bool', 'none', 'false', null, 'CV insights'),
  ('cv.viewer_names', 'user', 'bool', 'none', 'false', null, 'Company names on CV views'),
  ('privacy.record_viewers', 'user', 'bool', 'none', 'false', null, 'Who at your university viewed your record'),
  ('insights.post_survey', 'user', 'bool', 'none', 'false', null, 'Full survey breakdown on your posts'),
  ('org.plan', 'org', 'enum', 'none', '"explore"', array['explore', 'starter', 'growth', 'enterprise'], 'Recruiter plan'),
  ('talent.full_profile', 'org', 'bool', 'none', 'false', null, 'Full profiles, CVs and evidence'),
  ('contact.credits', 'org', 'limit', 'billing_period', '0', null, 'Contact requests'),
  ('org.seats', 'org', 'int', 'none', '1', null, 'Seats'),
  ('recruit.shortlists', 'org', 'bool', 'none', 'false', null, 'Shortlists and private notes'),
  ('recruit.saved_searches', 'org', 'bool', 'none', 'false', null, 'Saved searches'),
  ('recruit.analytics', 'org', 'bool', 'none', 'false', null, 'Hiring analytics'),
  ('jobs.active_posts', 'org', 'int', 'none', '1', null, 'Live job posts'),
  ('competitions.run', 'org', 'limit', 'quarter', '0', null, 'Skill competitions'),
  ('api.access', 'org', 'bool', 'none', 'false', null, 'API and ATS export'),
  ('hire_fee.waived', 'org', 'bool', 'none', 'false', null, 'Hiring fee waived'),
  ('org.sso', 'org', 'bool', 'none', 'false', null, 'Single sign-on'),
  ('uni.plan', 'university', 'enum', 'none', '"free"', array['free', 'basic', 'growth', 'campus'], 'University licence'),
  ('uni.dashboard', 'university', 'enum', 'none', '"none"', array['none', 'summary', 'full', 'accreditation'], 'Analytics dashboard'),
  ('uni.exports', 'university', 'bool', 'none', 'false', null, 'CSV and PDF exports'),
  ('uni.student_records', 'university', 'bool', 'none', 'false', null, 'Individual student records'),
  ('uni.skills_gap', 'university', 'bool', 'none', 'false', null, 'Skills gap'),
  ('uni.outcomes', 'university', 'bool', 'none', 'false', null, 'Placement outcomes'),
  ('uni.faculty_panel', 'university', 'bool', 'none', 'false', null, 'Faculty panel'),
  ('uni.benchmark', 'university', 'bool', 'none', 'false', null, 'Benchmarks'),
  ('uni.accreditation', 'university', 'bool', 'none', 'false', null, 'Accreditation reports'),
  ('uni.sponsored_pro', 'university', 'enum', 'none', '"none"', array['none', 'final_year', 'all'], 'Sponsored Student Pro'),
  ('uni.job_fairs', 'university', 'limit', 'licence_year', '0', null, 'Digital job fairs'),
  ('uni.hackathons', 'university', 'limit', 'licence_year', '0', null, 'University hackathons'),
  ('uni.admin_seats', 'university', 'int', 'none', '1', null, 'Admin seats');

insert into billing.entitlement_key_aliases (alias, key) values
  ('privacy.viewer_names', 'cv.viewer_names'),
  ('seats', 'org.seats'),
  ('saved_searches', 'recruit.saved_searches'),
  ('analytics', 'recruit.analytics'),
  ('competitions.create', 'competitions.run');

create table billing.plans (
  id text primary key check (id ~ '^[a-z][a-z0-9_]{2,60}$'),
  audience billing.subject not null,
  tier text not null check (tier ~ '^[a-z]{3,20}$'),
  label text not null check (char_length(label) between 2 and 60),
  interval text not null check (interval in ('month', 'year')),
  price_pkr numeric(12, 2) check (price_pkr is null or price_pkr > 0),
  price_usd numeric(12, 2) check (price_usd is null or price_usd > 0),
  grants jsonb not null check (jsonb_typeof(grants) = 'object'),
  self_serve boolean not null default false,
  active boolean not null default true,
  position smallint not null default 0
);

insert into billing.plans (id, audience, tier, label, interval, price_pkr, price_usd, self_serve, position, grants) values
  ('student_pro_monthly', 'user', 'pro', 'Student Pro', 'month', 399, null, true, 1,
   '{"student.plan": "pro", "cv.pdf_export": true, "cv.refresh_on_demand": true, "cv.templates": 5, "cv.insights": true,
     "cv.viewer_names": true, "privacy.record_viewers": true, "insights.post_survey": true}'),
  ('student_pro_yearly', 'user', 'pro', 'Student Pro', 'year', 3499, null, true, 2,
   '{"student.plan": "pro", "cv.pdf_export": true, "cv.refresh_on_demand": true, "cv.templates": 5, "cv.insights": true,
     "cv.viewer_names": true, "privacy.record_viewers": true, "insights.post_survey": true}'),
  ('recruiter_starter_monthly', 'org', 'starter', 'Starter', 'month', 15000, 55, true, 1,
   '{"org.plan": "starter", "talent.full_profile": true, "contact.credits": 25, "org.seats": 1, "recruit.shortlists": true,
     "recruit.saved_searches": true, "jobs.active_posts": 3}'),
  ('recruiter_starter_yearly', 'org', 'starter', 'Starter', 'year', 150000, 550, true, 2,
   '{"org.plan": "starter", "talent.full_profile": true, "contact.credits": 25, "org.seats": 1, "recruit.shortlists": true,
     "recruit.saved_searches": true, "jobs.active_posts": 3}'),
  ('recruiter_growth_monthly', 'org', 'growth', 'Growth', 'month', 45000, 160, true, 3,
   '{"org.plan": "growth", "talent.full_profile": true, "contact.credits": 100, "org.seats": 5, "recruit.shortlists": true,
     "recruit.saved_searches": true, "recruit.analytics": true, "jobs.active_posts": 10, "competitions.run": 1,
     "api.access": true, "hire_fee.waived": true}'),
  ('recruiter_growth_yearly', 'org', 'growth', 'Growth', 'year', 450000, 1600, true, 4,
   '{"org.plan": "growth", "talent.full_profile": true, "contact.credits": 100, "org.seats": 5, "recruit.shortlists": true,
     "recruit.saved_searches": true, "recruit.analytics": true, "jobs.active_posts": 10, "competitions.run": 1,
     "api.access": true, "hire_fee.waived": true}'),
  ('recruiter_enterprise_yearly', 'org', 'enterprise', 'Enterprise', 'year', null, null, false, 5,
   '{"org.plan": "enterprise", "talent.full_profile": true, "contact.credits": 500, "org.seats": 25, "recruit.shortlists": true,
     "recruit.saved_searches": true, "recruit.analytics": true, "jobs.active_posts": 100000, "competitions.run": 4,
     "api.access": true, "hire_fee.waived": true, "org.sso": true}'),
  ('uni_basic_yearly', 'university', 'basic', 'Basic', 'year', 300000, null, false, 1,
   '{"uni.plan": "basic", "uni.dashboard": "summary", "uni.admin_seats": 2}'),
  ('uni_growth_yearly', 'university', 'growth', 'Growth', 'year', 900000, null, false, 2,
   '{"uni.plan": "growth", "uni.dashboard": "full", "uni.exports": true, "uni.student_records": true, "uni.skills_gap": true,
     "uni.outcomes": true, "uni.faculty_panel": true, "uni.benchmark": true, "uni.sponsored_pro": "final_year",
     "uni.job_fairs": 1, "uni.hackathons": 2, "uni.admin_seats": 5}'),
  ('uni_campus_yearly', 'university', 'campus', 'Campus', 'year', 2000000, null, false, 3,
   '{"uni.plan": "campus", "uni.dashboard": "accreditation", "uni.exports": true, "uni.student_records": true, "uni.skills_gap": true,
     "uni.outcomes": true, "uni.faculty_panel": true, "uni.benchmark": true, "uni.accreditation": true, "uni.sponsored_pro": "all",
     "uni.job_fairs": 2, "uni.hackathons": 4, "uni.admin_seats": 10}');

-- ---------------------------------------------------------------------------------------------------------------
-- Grants, counters, trials
-- ---------------------------------------------------------------------------------------------------------------
create table billing.entitlement_grants (
  id uuid primary key default gen_random_uuid(),
  subject_type billing.subject not null,
  subject_id uuid not null,
  key text not null references billing.entitlement_keys (key),
  value jsonb not null,
  source billing.grant_source not null,
  source_id uuid,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  reason text check (reason is null or char_length(btrim(reason)) between 3 and 500),
  consumed integer not null default 0 check (consumed >= 0),
  notice_sent_at timestamptz,
  created_by uuid,
  created_at timestamptz not null default now(),
  revoked_at timestamptz,
  revoked_reason text check (revoked_reason is null or char_length(btrim(revoked_reason)) between 3 and 500),
  check (ends_at is null or ends_at > starts_at),
  check (source <> 'admin' or reason is not null),
  check ((revoked_at is null) = (revoked_reason is null))
);
create index entitlement_grants_subject_idx on billing.entitlement_grants (subject_type, subject_id, key) where revoked_at is null;
create index entitlement_grants_source_idx on billing.entitlement_grants (source, source_id);
create index entitlement_grants_key_idx on billing.entitlement_grants (key);
create index entitlement_grants_ends_idx on billing.entitlement_grants (ends_at) where revoked_at is null and ends_at is not null;

-- The stack's check_grant trigger: the key's subject and the value's shape (the same rule as src/domain/entitlements.ts).
create function billing.check_grant() returns trigger language plpgsql set search_path = '' as $$
declare
  k billing.entitlement_keys;
begin
  select * into k from billing.entitlement_keys where key = new.key;
  if k.subject <> new.subject_type then
    raise exception 'entitlement % belongs to a % subject', new.key, k.subject using errcode = '22023';
  end if;
  if (k.kind = 'bool' and jsonb_typeof(new.value) <> 'boolean')
     or (k.kind in ('int', 'limit') and (jsonb_typeof(new.value) <> 'number' or (new.value #>> '{}')::numeric < 0
                                         or (new.value #>> '{}')::numeric <> trunc((new.value #>> '{}')::numeric)))
     or (k.kind = 'enum' and (jsonb_typeof(new.value) <> 'string' or not (new.value #>> '{}' = any (k.levels)))) then
    raise exception 'that value doesn''t fit entitlement %', new.key using errcode = '22023';
  end if;
  if new.source = 'add_on' and k.kind <> 'limit' then
    raise exception 'add-ons only top up limits' using errcode = '22023';
  end if;
  return new;
end;
$$;
create trigger entitlement_grants_check before insert or update of key, value, subject_type, source on billing.entitlement_grants
  for each row execute function billing.check_grant();

create table billing.usage_counters (
  subject_type billing.subject not null,
  subject_id uuid not null,
  key text not null references billing.entitlement_keys (key),
  period_start timestamptz not null,
  used integer not null default 0 check (used >= 0),
  primary key (subject_type, subject_id, key, period_start)
);

create table billing.trial_claims (
  user_id uuid primary key,
  claimed_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------------------------------------------
-- Lifecycle
-- ---------------------------------------------------------------------------------------------------------------
create table billing.tax_rates (
  id uuid primary key default gen_random_uuid(),
  province text not null check (province in ('Punjab', 'Sindh', 'KP', 'Balochistan', 'ICT', 'AJK', 'GB')),
  label text not null check (char_length(btrim(label)) between 3 and 60),
  rate numeric(6, 4) not null check (rate >= 0 and rate <= 0.5),
  effective_from date not null,
  reason text not null check (char_length(btrim(reason)) between 3 and 500),
  entered_by uuid,
  created_at timestamptz not null default now(),
  unique (province, effective_from)
);

create table billing.checkout_sessions (
  id uuid primary key default gen_random_uuid(),
  subject_type billing.subject not null,
  subject_id uuid not null,
  created_by uuid,
  purpose text not null check (purpose in ('subscription', 'add_on', 'invoice')),
  plan_id text references billing.plans (id),
  change text check (change is null or change in ('new', 'upgrade', 'renew_prepaid')),
  add_on_order_id uuid,
  invoice_id uuid,
  quote jsonb not null,
  amount numeric(12, 2) not null check (amount > 0),
  currency text not null check (currency in ('PKR', 'USD')),
  gateway text not null check (gateway in ('simulated', 'safepay', 'payfast', 'paddle')),
  live boolean not null,
  gateway_session_ref text,
  idempotency_key text not null check (char_length(idempotency_key) between 16 and 80),
  status text not null default 'open' check (status in ('open', 'paid', 'failed', 'cancelled', 'expired')),
  failure_reason text,
  subscription_id uuid,
  expires_at timestamptz not null,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (created_by, idempotency_key),
  check ((purpose = 'subscription') = (plan_id is not null and change is not null)),
  check ((purpose = 'add_on') = (add_on_order_id is not null)),
  check ((purpose = 'invoice') = (invoice_id is not null))
);
create index checkout_sessions_subject_idx on billing.checkout_sessions (subject_type, subject_id, created_at desc);
create index checkout_sessions_open_idx on billing.checkout_sessions (expires_at) where status = 'open';

create table billing.subscriptions (
  id uuid primary key default gen_random_uuid(),
  subject_type billing.subject not null,
  subject_id uuid not null,
  plan_id text not null references billing.plans (id),
  status billing.subscription_status not null,
  gateway text not null check (gateway in ('simulated', 'safepay', 'payfast', 'paddle', 'manual', 'comp', 'none')),
  live boolean not null,
  payment_method text not null check (payment_method in ('card', 'wallet', 'bank_transfer', 'none')),
  currency text not null default 'PKR' check (currency in ('PKR', 'USD')),
  period_amount numeric(12, 2) not null default 0 check (period_amount >= 0),
  gateway_customer_ref text,
  gateway_subscription_ref text,
  saved_method_ref text,
  current_period_start timestamptz not null,
  current_period_end timestamptz not null,
  cancel_at_period_end boolean not null default false,
  next_period_paid boolean not null default false,
  next_plan_id text references billing.plans (id),
  trial_ends_at timestamptz,
  grace_ends_at timestamptz,
  retry_count smallint not null default 0,
  next_retry_at timestamptz,
  charge_pending boolean not null default false,
  pending_charge jsonb,
  simulate_fail_next boolean not null default false,
  po_number text check (po_number is null or char_length(btrim(po_number)) between 1 and 60),
  renewal_invoice_id uuid,
  created_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  ended_at timestamptz,
  ended_reason text,
  check (current_period_end > current_period_start)
);
create unique index subscriptions_one_current_idx on billing.subscriptions (subject_type, subject_id) where status in ('trialing', 'active', 'past_due');
create index subscriptions_subject_idx on billing.subscriptions (subject_type, subject_id, created_at desc);
create index subscriptions_due_idx on billing.subscriptions (current_period_end) where status in ('trialing', 'active', 'past_due');
create index subscriptions_gateway_ref_idx on billing.subscriptions (gateway, gateway_subscription_ref) where gateway_subscription_ref is not null;

create table billing.payments (
  id uuid primary key default gen_random_uuid(),
  subject_type billing.subject not null,
  -- Null once the account is deleted (kept for the accounts).
  subject_id uuid,
  subscription_id uuid references billing.subscriptions (id) on delete set null,
  checkout_session_id uuid references billing.checkout_sessions (id) on delete set null,
  invoice_id uuid,
  kind text not null check (kind in ('subscription', 'add_on', 'hire_fee', 'licence', 'invoice')),
  amount numeric(12, 2) not null check (amount > 0),
  currency text not null check (currency in ('PKR', 'USD')),
  gateway text not null,
  gateway_payment_id text not null check (char_length(gateway_payment_id) between 3 and 200),
  method text not null check (method in ('card', 'wallet', 'bank_transfer')),
  status text not null default 'succeeded' check (status in ('succeeded', 'refunded', 'partially_refunded')),
  refunded_amount numeric(12, 2) not null default 0 check (refunded_amount >= 0),
  mor_invoice_ref text,
  live boolean not null,
  created_at timestamptz not null default now(),
  unique (gateway, gateway_payment_id),
  check (refunded_amount <= amount)
);
create index payments_subject_idx on billing.payments (subject_type, subject_id, created_at desc);
create index payments_subscription_idx on billing.payments (subscription_id);
create index payments_live_idx on billing.payments (created_at) where live;

-- Verified gateway events, stored once (gateway + event id unique; PRD 4b.12). Kept 400 days.
create table billing.webhook_events (
  id bigint generated always as identity primary key,
  gateway text not null check (gateway in ('simulated', 'safepay', 'payfast', 'paddle', 'worker')),
  event_id text not null check (char_length(event_id) between 3 and 200),
  type text not null check (char_length(type) between 3 and 80),
  payload jsonb not null,
  event jsonb not null,
  live boolean not null,
  received_at timestamptz not null default now(),
  processed_at timestamptz,
  outcome text,
  attempts integer not null default 0,
  error text,
  unique (gateway, event_id)
);
create index webhook_events_received_idx on billing.webhook_events (gateway, received_at desc);
create index webhook_events_pending_idx on billing.webhook_events (received_at) where processed_at is null;

create table billing.invoice_counters (
  series text not null check (series in ('SKL', 'TEST', 'SKL-CN', 'TEST-CN')),
  year integer not null,
  last integer not null default 0,
  primary key (series, year)
);

create table billing.invoices (
  id uuid primary key default gen_random_uuid(),
  number text not null unique,
  series text not null,
  kind text not null check (kind in ('invoice', 'receipt', 'credit_note')),
  subject_type billing.subject not null,
  -- Null once the account is deleted: the invoice stays as a tax record.
  subject_id uuid,
  credits_invoice_id uuid references billing.invoices (id),
  payment_id uuid references billing.payments (id) on delete set null,
  purpose text not null check (purpose in ('subscription', 'add_on', 'hire_fee', 'licence', 'refund')),
  lines jsonb not null check (jsonb_typeof(lines) = 'array'),
  subtotal numeric(12, 2) not null,
  tax_lines jsonb not null default '[]'::jsonb check (jsonb_typeof(tax_lines) = 'array'),
  tax_total numeric(12, 2) not null default 0,
  total numeric(12, 2) not null,
  currency text not null check (currency in ('PKR', 'USD')),
  status text not null check (status in ('issued', 'paid', 'void')),
  issued_at timestamptz not null default now(),
  due_at timestamptz,
  paid_at timestamptz,
  voided_at timestamptz,
  void_reason text,
  po_number text,
  bill_to jsonb not null,
  seller jsonb not null,
  draft_reasons text[] not null default '{}',
  live boolean not null,
  content_hash text not null check (content_hash ~ '^[0-9a-f]{64}$'),
  created_by uuid,
  check ((kind = 'credit_note') = (credits_invoice_id is not null))
);
create index invoices_subject_idx on billing.invoices (subject_type, subject_id, issued_at desc);
create index invoices_open_idx on billing.invoices (due_at) where status = 'issued';
alter table billing.payments add constraint payments_invoice_fk foreign key (invoice_id) references billing.invoices (id) on delete set null;
alter table billing.checkout_sessions add constraint checkout_sessions_invoice_fk foreign key (invoice_id) references billing.invoices (id) on delete cascade;
alter table billing.checkout_sessions add constraint checkout_sessions_subscription_fk foreign key (subscription_id) references billing.subscriptions (id) on delete set null;
alter table billing.subscriptions add constraint subscriptions_renewal_invoice_fk foreign key (renewal_invoice_id) references billing.invoices (id) on delete set null;

-- An issued document never changes (its content hash is printed): only its status, due date, payment and, for a
-- deleted account, the subject id may (cleared to null).
create function billing.invoice_immutable() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'DELETE' then
    raise exception 'invoices are never deleted; void them with a credit note' using errcode = '42501';
  end if;
  if (new.number, new.kind, new.lines, new.subtotal, new.tax_lines, new.tax_total, new.total, new.currency, new.bill_to, new.seller,
      new.issued_at, new.live, new.content_hash)
     is distinct from
     (old.number, old.kind, old.lines, old.subtotal, old.tax_lines, old.tax_total, old.total, old.currency, old.bill_to, old.seller,
      old.issued_at, old.live, old.content_hash)
     or (new.subject_id is distinct from old.subject_id and new.subject_id is not null) then
    raise exception 'an issued invoice can''t change; issue a credit note' using errcode = '42501';
  end if;
  return new;
end;
$$;
create trigger invoices_immutable before update or delete on billing.invoices
  for each row execute function billing.invoice_immutable();

create table billing.add_on_orders (
  id uuid primary key default gen_random_uuid(),
  subject_type billing.subject not null check (subject_type = 'org'),
  subject_id uuid not null,
  kind text not null check (kind in ('contact_credits', 'sponsored_post')),
  quantity integer not null check (quantity between 1 and 100),
  job_id uuid,
  amount numeric(12, 2) not null check (amount > 0),
  currency text not null check (currency in ('PKR', 'USD')),
  status text not null default 'pending' check (status in ('pending', 'fulfilled', 'cancelled', 'refunded')),
  live boolean not null,
  fulfilled_at timestamptz,
  grant_id uuid references billing.entitlement_grants (id) on delete set null,
  -- A sponsored post's end (job_posts.sponsored_until on the stack; market shows the label, billing-status.md Q6).
  sponsored_until timestamptz,
  created_by uuid,
  created_at timestamptz not null default now(),
  check ((kind = 'sponsored_post') = (job_id is not null) or status <> 'pending')
);
create index add_on_orders_subject_idx on billing.add_on_orders (subject_id, created_at desc);
alter table billing.checkout_sessions add constraint checkout_sessions_add_on_fk foreign key (add_on_order_id) references billing.add_on_orders (id) on delete cascade;

create table billing.hire_fees (
  id uuid primary key default gen_random_uuid(),
  hire_id uuid unique,
  org_id uuid not null,
  kind text not null check (kind in ('intern', 'full_time')),
  amount numeric(12, 2) not null check (amount >= 0),
  currency text not null default 'PKR' check (currency = 'PKR'),
  status text not null check (status in ('pending', 'invoiced', 'paid', 'disputed', 'void', 'waived')),
  invoice_id uuid references billing.invoices (id) on delete set null,
  due_at timestamptz,
  dispute_kind text check (dispute_kind is null or dispute_kind in ('candidate_withdrew', 'marked_in_error')),
  dispute_reason text check (dispute_reason is null or char_length(btrim(dispute_reason)) between 10 and 1000),
  disputed_at timestamptz,
  resolved_at timestamptz,
  resolved_by uuid,
  resolution_reason text,
  overdue_notified_at timestamptz,
  created_at timestamptz not null default now()
);
create index hire_fees_org_idx on billing.hire_fees (org_id, created_at desc);
create index hire_fees_overdue_idx on billing.hire_fees (due_at) where status = 'invoiced';

create table billing.tasks (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('offer_follow_up', 'unreported_hire', 'amount_mismatch', 'licence_request')),
  subject_type billing.subject not null,
  subject_id uuid not null,
  ref_id uuid,
  detail jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  done_at timestamptz,
  done_by uuid,
  note text,
  unique (kind, ref_id)
);
create index tasks_open_idx on billing.tasks (created_at) where done_at is null;

create table billing.reminders (
  subscription_id uuid not null references billing.subscriptions (id) on delete cascade,
  period_end timestamptz not null,
  kind text not null,
  sent_at timestamptz not null default now(),
  primary key (subscription_id, period_end, kind)
);

-- Province, NTN and address on invoices (the stack's organizations.province/billing_ntn/billing_address and
-- universities.billing_ntn/billing_address; a university's province came from people's universities table).
create table billing.details (
  subject_type billing.subject not null check (subject_type in ('org', 'university')),
  subject_id uuid primary key,
  province text check (province is null or province in ('Punjab', 'Sindh', 'KP', 'Balochistan', 'ICT', 'AJK', 'GB')),
  ntn text check (ntn is null or char_length(btrim(ntn)) between 3 and 30),
  address text check (address is null or char_length(btrim(address)) between 5 and 300),
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------------------------------------------
-- Copies, config, audit, publishing
-- ---------------------------------------------------------------------------------------------------------------
-- Students' facts for trials, checkout and sponsorship (people's profile.updated; no names).
create table billing.members (
  user_id uuid primary key,
  role text not null default 'student',
  status text not null default 'active',
  university_id uuid,
  graduation_year integer,
  onboarding_complete boolean not null default false,
  updated_at timestamptz not null default now()
);
create index members_university_idx on billing.members (university_id) where role = 'student';

-- billing.* config (trust's config.changed for the copied keys; the stack's latest values until one arrives).
create table billing.config (
  key text primary key check (key ~ '^[a-z_]+\.[a-z_]+$'),
  value jsonb not null,
  version integer not null default 1,
  updated_at timestamptz not null default now()
);
insert into billing.config (key, value) values
  ('billing.add_ons', '{"contact_credits": {"pkr": 300, "usd": 1.10, "min": 5, "max": 100, "days": 90}, "sponsored_post": {"pkr": 5000, "usd": 18, "days": 14}}'),
  ('billing.lifecycle', '{"trial_days": 7, "grace_days": 7, "retry_days": [1, 3, 6], "reminder_days": [7, 3, 1], "licence_terms_days": 30, "licence_grace_days": 14, "sponsorship_notice_days": 30, "hire_fee_due_days": 30, "hire_fee_dispute_days": 14, "offer_follow_up_days": 45, "checkout_minutes": 60, "migrated_grant_days": 30}'),
  ('billing.hire_fees', '{"intern": 10000, "full_time": 30000}'),
  ('billing.company', '{"legal_name": "", "trading_name": "Skilient", "ntn": "", "strn": "", "address": "", "email": "", "phone": "", "bank": {"account_title": "", "bank_name": "", "iban": "", "swift": "", "branch": ""}}'),
  ('billing.live_mode', 'false'),
  ('billing.simulated_testers', '[]');

-- Staff actions on billing's data (ops_audit_log on the stack), copied to trust's /ops audit view by audit.recorded.
create table billing.audit_log (
  id uuid primary key,
  staff_id uuid,
  action text not null,
  target_type text not null,
  target_id text not null,
  reason text,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now()
);
create index audit_log_target_idx on billing.audit_log (target_type, target_id);

-- What entitlement.changed last said for each subject and published name, so a change is published once and only
-- when the effective value (or a limit's counter period) changes.
create table billing.published (
  subject_id uuid not null,
  name text not null,
  value jsonb,
  period_start timestamptz,
  updated_at timestamptz not null default now(),
  primary key (subject_id, name)
);

-- ---------------------------------------------------------------------------------------------------------------
-- Row-level security and grants: one policy each for svc_billing; documents and gateway events append-only (update
-- only where the stack's lifecycle changes a status); counters advance in place
-- ---------------------------------------------------------------------------------------------------------------
alter table billing.entitlement_keys enable row level security;
alter table billing.entitlement_keys force row level security;
create policy entitlement_keys_owner on billing.entitlement_keys for all to svc_billing using (true) with check (true);
alter table billing.entitlement_key_aliases enable row level security;
alter table billing.entitlement_key_aliases force row level security;
create policy entitlement_key_aliases_owner on billing.entitlement_key_aliases for all to svc_billing using (true) with check (true);
alter table billing.plans enable row level security;
alter table billing.plans force row level security;
create policy plans_owner on billing.plans for all to svc_billing using (true) with check (true);
alter table billing.entitlement_grants enable row level security;
alter table billing.entitlement_grants force row level security;
create policy entitlement_grants_owner on billing.entitlement_grants for all to svc_billing using (true) with check (true);
alter table billing.usage_counters enable row level security;
alter table billing.usage_counters force row level security;
create policy usage_counters_owner on billing.usage_counters for all to svc_billing using (true) with check (true);
alter table billing.trial_claims enable row level security;
alter table billing.trial_claims force row level security;
create policy trial_claims_owner on billing.trial_claims for all to svc_billing using (true) with check (true);
alter table billing.tax_rates enable row level security;
alter table billing.tax_rates force row level security;
create policy tax_rates_owner on billing.tax_rates for all to svc_billing using (true) with check (true);
alter table billing.checkout_sessions enable row level security;
alter table billing.checkout_sessions force row level security;
create policy checkout_sessions_owner on billing.checkout_sessions for all to svc_billing using (true) with check (true);
alter table billing.subscriptions enable row level security;
alter table billing.subscriptions force row level security;
create policy subscriptions_owner on billing.subscriptions for all to svc_billing using (true) with check (true);
alter table billing.payments enable row level security;
alter table billing.payments force row level security;
create policy payments_owner on billing.payments for all to svc_billing using (true) with check (true);
alter table billing.webhook_events enable row level security;
alter table billing.webhook_events force row level security;
create policy webhook_events_owner on billing.webhook_events for all to svc_billing using (true) with check (true);
alter table billing.invoice_counters enable row level security;
alter table billing.invoice_counters force row level security;
create policy invoice_counters_owner on billing.invoice_counters for all to svc_billing using (true) with check (true);
alter table billing.invoices enable row level security;
alter table billing.invoices force row level security;
create policy invoices_owner on billing.invoices for all to svc_billing using (true) with check (true);
alter table billing.add_on_orders enable row level security;
alter table billing.add_on_orders force row level security;
create policy add_on_orders_owner on billing.add_on_orders for all to svc_billing using (true) with check (true);
alter table billing.hire_fees enable row level security;
alter table billing.hire_fees force row level security;
create policy hire_fees_owner on billing.hire_fees for all to svc_billing using (true) with check (true);
alter table billing.tasks enable row level security;
alter table billing.tasks force row level security;
create policy tasks_owner on billing.tasks for all to svc_billing using (true) with check (true);
alter table billing.reminders enable row level security;
alter table billing.reminders force row level security;
create policy reminders_owner on billing.reminders for all to svc_billing using (true) with check (true);
alter table billing.details enable row level security;
alter table billing.details force row level security;
create policy details_owner on billing.details for all to svc_billing using (true) with check (true);
alter table billing.members enable row level security;
alter table billing.members force row level security;
create policy members_owner on billing.members for all to svc_billing using (true) with check (true);
alter table billing.config enable row level security;
alter table billing.config force row level security;
create policy config_owner on billing.config for all to svc_billing using (true) with check (true);
alter table billing.audit_log enable row level security;
alter table billing.audit_log force row level security;
create policy audit_log_owner on billing.audit_log for all to svc_billing using (true) with check (true);
alter table billing.published enable row level security;
alter table billing.published force row level security;
create policy published_owner on billing.published for all to svc_billing using (true) with check (true);

grant select on billing.entitlement_keys, billing.entitlement_key_aliases to svc_billing;
grant select, update on billing.plans to svc_billing;
grant select, insert, update, delete on billing.entitlement_grants, billing.usage_counters, billing.trial_claims to svc_billing;
grant select, insert on billing.tax_rates to svc_billing;
grant select, insert, update on billing.checkout_sessions, billing.subscriptions, billing.payments, billing.add_on_orders, billing.hire_fees, billing.tasks to svc_billing;
grant select, insert, update on billing.webhook_events, billing.invoice_counters, billing.invoices to svc_billing;
grant select, insert, delete on billing.reminders to svc_billing;
grant select, insert, update, delete on billing.details, billing.members, billing.published to svc_billing;
grant select, insert, update on billing.config to svc_billing;
grant select, insert, update on billing.audit_log to svc_billing;
grant usage on all sequences in schema billing to svc_billing;
