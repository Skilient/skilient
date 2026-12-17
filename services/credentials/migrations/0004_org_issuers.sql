-- credentials: verified outside organisation certificate issuers (December 2026 rework, part 3.4; scope section 4.1 & 4.6).
-- Event-fed copy of market.organizations (via org.status_changed) and 'org' added to record_entries.issuer_type. Forward-only.

create table credentials.organizations (
  org_id uuid primary key,
  name text not null,
  slug text not null,
  status text not null,
  updated_at timestamptz not null default now()
);

alter table credentials.organizations enable row level security;
alter table credentials.organizations force row level security;
create policy organizations_owner on credentials.organizations for all to svc_credentials using (true) with check (true);
grant select, insert, update, delete on credentials.organizations to svc_credentials;

alter table credentials.record_entries drop constraint if exists record_entries_issuer_type_check;
alter table credentials.record_entries add constraint record_entries_issuer_type_check check (issuer_type in ('society', 'org', 'skilient'));
