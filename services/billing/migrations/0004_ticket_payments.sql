-- billing (December 2026 rework, part 3b): paid event tickets on simulated gateway.
-- Host payout accounts (provider token + last 4 digits only; never raw CNIC or full IBAN),
-- ticket checkouts (15-min hold, fee split), append-only double-entry ticket ledger, and payout batches.
-- Forward-only. Every table: row-level security enabled and forced, one policy for svc_billing.

create table billing.host_payout_accounts (
  id uuid primary key default gen_random_uuid(),
  host_type text not null check (host_type in ('user', 'society', 'org')),
  host_id uuid not null,
  method text not null check (method in ('bank', 'jazzcash', 'easypaisa', 'raast')),
  bank_name text,
  account_title text not null,
  account_last4 text not null check (char_length(account_last4) = 4),
  provider_ref text not null,
  status text not null check (status in ('proposed', 'verified', 'rejected', 'paused')),
  proposed_by uuid,
  confirmed_by uuid,
  verified_at timestamptz,
  paused_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index host_payout_accounts_host_idx on billing.host_payout_accounts (host_type, host_id, created_at desc);
create unique index host_payout_accounts_one_verified_idx on billing.host_payout_accounts (host_type, host_id) where status = 'verified';

create table billing.ticket_checkouts (
  id uuid primary key default gen_random_uuid(),
  registration_id uuid not null unique,
  event_id uuid not null,
  host_type text not null check (host_type in ('user', 'society', 'org')),
  host_id uuid not null,
  host_verified boolean not null default false,
  buyer_user_id uuid,
  buyer_email_hash text,
  ticket_price_pkr integer not null check (ticket_price_pkr > 0),
  skilient_fee_pkr integer not null default 0 check (skilient_fee_pkr >= 0),
  gateway_fee_pkr integer not null default 0 check (gateway_fee_pkr >= 0),
  total_buyer_pkr integer not null check (total_buyer_pkr > 0),
  net_host_pkr integer not null check (net_host_pkr >= 0),
  fee_bearer text not null default 'buyer' check (fee_bearer in ('buyer', 'host')),
  first_paid_event boolean not null default false,
  gateway text not null default 'simulated',
  payment_method text,
  live boolean not null default false,
  status text not null check (status in ('pending', 'paid', 'failed', 'cancelled', 'refunded', 'expired')),
  expires_at timestamptz not null,
  event_ends_at timestamptz not null,
  paid_at timestamptz,
  refunded_at timestamptz,
  refund_pkr integer not null default 0,
  refund_cancelled_by text check (refund_cancelled_by in ('host', 'buyer')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index ticket_checkouts_event_idx on billing.ticket_checkouts (event_id, status);
create index ticket_checkouts_host_idx on billing.ticket_checkouts (host_type, host_id, paid_at desc);
create index ticket_checkouts_buyer_idx on billing.ticket_checkouts (buyer_user_id) where buyer_user_id is not null;

-- Append-only double-entry ledger for paid tickets (no update, no delete).
create table billing.ticket_ledger_entries (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null,
  checkout_id uuid references billing.ticket_checkouts (id),
  host_type text not null check (host_type in ('user', 'society', 'org')),
  host_id uuid not null,
  kind text not null check (kind in ('buyer_paid', 'skilient_fee', 'gateway_fee', 'payable_host', 'payout_released', 'refund_buyer', 'refund_fee_host', 'refund_fee_buyer', 'chargeback')),
  amount_pkr integer not null,
  note text,
  created_at timestamptz not null default now()
);
create index ticket_ledger_entries_event_idx on billing.ticket_ledger_entries (event_id, created_at);
create index ticket_ledger_entries_checkout_idx on billing.ticket_ledger_entries (checkout_id) where checkout_id is not null;
create index ticket_ledger_entries_host_idx on billing.ticket_ledger_entries (host_type, host_id, created_at desc);

create table billing.payout_batches (
  id uuid primary key default gen_random_uuid(),
  host_type text not null check (host_type in ('user', 'society', 'org')),
  host_id uuid not null,
  event_id uuid not null,
  kind text not null check (kind in ('early_80', 'final_release')),
  gross_pkr integer not null default 0,
  fee_pkr integer not null default 0,
  refund_pkr integer not null default 0,
  net_pkr integer not null default 0,
  status text not null check (status in ('held', 'pending_review', 'approved', 'paid', 'paused')),
  release_after timestamptz not null,
  first_payout boolean not null default false,
  reviewed_by uuid,
  reviewed_at timestamptz,
  paid_at timestamptz,
  pause_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index payout_batches_open_event_kind_idx on billing.payout_batches (event_id, kind) where status <> 'paid';
create index payout_batches_event_idx on billing.payout_batches (event_id, created_at);
create index payout_batches_host_idx on billing.payout_batches (host_type, host_id, created_at desc);
create index payout_batches_status_idx on billing.payout_batches (status, release_after);

-- Row-level security and grants
alter table billing.host_payout_accounts enable row level security;
alter table billing.host_payout_accounts force row level security;
create policy billing_own on billing.host_payout_accounts for all to svc_billing using (true) with check (true);

alter table billing.ticket_checkouts enable row level security;
alter table billing.ticket_checkouts force row level security;
create policy billing_own on billing.ticket_checkouts for all to svc_billing using (true) with check (true);

alter table billing.ticket_ledger_entries enable row level security;
alter table billing.ticket_ledger_entries force row level security;
create policy billing_own on billing.ticket_ledger_entries for all to svc_billing using (true) with check (true);

alter table billing.payout_batches enable row level security;
alter table billing.payout_batches force row level security;
create policy billing_own on billing.payout_batches for all to svc_billing using (true) with check (true);

grant select, insert, update on billing.host_payout_accounts, billing.ticket_checkouts, billing.payout_batches to svc_billing;
grant select, insert on billing.ticket_ledger_entries to svc_billing;
revoke update, delete on billing.ticket_ledger_entries from svc_billing;

insert into billing.config (key, value) values
  ('events.ticket_fee', '{"rate_pct": 0, "gateway_fee_pct": 2.5, "pass_gateway_fee": false, "monthly_payout_cap_pkr": 500000, "payout_hold_days": 3, "verified_early_pct": 80, "gateway_enabled": false}'::jsonb)
on conflict (key) do nothing;
