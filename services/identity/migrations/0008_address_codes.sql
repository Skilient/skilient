-- Codes that prove someone holds an address with no account behind it (December 2026 rework, part 3.2): a guest
-- registering for an event by email; later (part 3.3) a student claiming certificates held for another address.
-- Six digits, 15 minutes, five tries, as account codes; a new code replaces any open one for the same address and
-- purpose. Only an HMAC of the code (identity-refresh-pepper, bound to the row, purpose and address) and a hash of
-- the address are kept; the address itself only travels in the email. Removed a day after expiry by
-- purge-security-data. Forward-only.
create table identity.address_codes (
  id uuid primary key,
  purpose text not null check (purpose in ('event_guest', 'claim_address')),
  email_key text not null check (email_key ~ '^[0-9a-f]{64}$'),
  code_hash text not null check (code_hash ~ '^[0-9a-f]{64}$'),
  attempts smallint not null default 0 check (attempts between 0 and 5),
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null default now()
);
create index address_codes_open on identity.address_codes (email_key, purpose, created_at) where used_at is null;
create index address_codes_expires on identity.address_codes (expires_at);
alter table identity.address_codes enable row level security;
alter table identity.address_codes force row level security;
create policy address_codes_owner on identity.address_codes for all to svc_identity using (true) with check (true);
grant select, insert, update, delete on identity.address_codes to svc_identity;
