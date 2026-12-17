-- Chat privacy & presence settings (Part 5: DM & Chat Overhaul, Ahmed Q33). Forward-only.
-- dm_policy controls who may send a DM request (default 'university'); show_active controls live presence visibility.

alter table people.profiles
  add column if not exists dm_policy text not null default 'university'
    check (dm_policy in ('everyone', 'university', 'friends'));

alter table people.profiles
  add column if not exists show_active boolean not null default true;
