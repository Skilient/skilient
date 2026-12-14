-- community: events for everyone (December 2026 rework, part 3; docs/scope-2026-12-rework.md section 4).
-- An event has exactly one host: a society (as before), a student (host_user_id) or an organisation
-- (host_org_id, from part 3.4). Co-hosts can be any of the three and accept the invite. Organisation events
-- may have no university. Audiences gain "chosen universities" and "public". Students host at most
-- events.limits.student_upcoming upcoming published events, and only once their account is
-- events.limits.student_account_days old (members.joined_at). Forward-only.

alter table community.events alter column society_id drop not null;
alter table community.events add column host_user_id uuid;
alter table community.events add column host_org_id uuid;
alter table community.events add column host_type text generated always as (
  case when society_id is not null then 'society' when host_user_id is not null then 'user' else 'org' end) stored;
alter table community.events add constraint events_one_host check (num_nonnulls(society_id, host_user_id, host_org_id) = 1);
alter table community.events alter column university_id drop not null;
alter table community.events add constraint events_university check (university_id is not null or host_org_id is not null);
alter table community.events drop constraint events_eligibility_check;
alter table community.events add constraint events_eligibility_check check (
  jsonb_typeof(eligibility) = 'object'
  and eligibility ->> 'scope' in ('university', 'all', 'groups', 'universities', 'public')
  and (eligibility ->> 'scope' <> 'universities'
       or (jsonb_typeof(eligibility -> 'universities') = 'array' and jsonb_array_length(eligibility -> 'universities') between 1 and 20)));
create index events_host_user_idx on community.events (host_user_id, status, starts_at) where host_user_id is not null;
create index events_host_org_idx on community.events (host_org_id, status, starts_at) where host_org_id is not null;

-- Co-hosts by kind: a society, a student or an organisation, one per row.
alter table community.event_cohosts drop constraint event_cohosts_pkey;
alter table community.event_cohosts alter column society_id drop not null;
alter table community.event_cohosts add column user_id uuid;
alter table community.event_cohosts add column org_id uuid;
alter table community.event_cohosts add constraint event_cohosts_one check (num_nonnulls(society_id, user_id, org_id) = 1);
alter table community.event_cohosts add constraint event_cohosts_society_key unique (event_id, society_id);
alter table community.event_cohosts add constraint event_cohosts_user_key unique (event_id, user_id);
alter table community.event_cohosts add constraint event_cohosts_org_key unique (event_id, org_id);
create index event_cohosts_user_idx on community.event_cohosts (user_id) where user_id is not null;

-- When community first saw the student (the first profile.updated, at signup). Existing rows count from their
-- last profile change: the copy kept no earlier time (decisions.md 2026-12-14).
alter table community.members add column joined_at timestamptz not null default now();
update community.members set joined_at = least(updated_at, joined_at);

-- Settings now follow trust's config.changed (staff edit them in /ops): the copy keeps trust's version.
alter table community.config add column version integer not null default 1;
insert into community.config (key, value) values
  ('events.limits', '{"student_upcoming": 3, "student_account_days": 14}'::jsonb);
