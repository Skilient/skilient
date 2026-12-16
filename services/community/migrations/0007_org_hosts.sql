-- community: outside organisation event hosts (December 2026 rework, part 3.4; docs/scope-2026-12-rework.md section 4.3).
-- Event-fed copies of market.organizations and market.org_members (via org.status_changed and org.member_changed)
-- so community never reads market's schema. Forward-only.

create table community.organizations (
  org_id uuid primary key,
  name text not null,
  slug text not null,
  logo_path text,
  status text not null,
  verified_at timestamptz,
  updated_at timestamptz not null default now()
);

create table community.org_members (
  org_id uuid not null,
  user_id uuid not null,
  updated_at timestamptz not null default now(),
  primary key (org_id, user_id)
);
create index org_members_user_idx on community.org_members (user_id);

alter table community.organizations enable row level security;
alter table community.organizations force row level security;
create policy organizations_owner on community.organizations for all to svc_community using (true) with check (true);
grant select, insert, update, delete on community.organizations to svc_community;

alter table community.org_members enable row level security;
alter table community.org_members force row level security;
create policy org_members_owner on community.org_members for all to svc_community using (true) with check (true);
grant select, insert, update, delete on community.org_members to svc_community;
