-- ranking: event-fed copy of outside organisations (`org.status_changed` from market) so verified
-- organisation event certificates score under Record (December 2026 rework, part 3.4; scope 4.6 & 5.2).
-- Forward-only.

create table ranking.organizations (
  org_id uuid primary key,
  status text not null,
  verified_at timestamptz
);

alter table ranking.organizations enable row level security;
alter table ranking.organizations force row level security;
create policy organizations_owner on ranking.organizations for all to svc_ranking using (true) with check (true);
grant select, insert, update, delete on ranking.organizations to svc_ranking;
