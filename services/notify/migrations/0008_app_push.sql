-- The Android app's phones (docs/mobile/plan.md §6), beside the browsers in push_subscriptions. Additive and
-- forward-only: nothing is sent until a phone is registered and Key Vault holds notify-fcm-service-account.

-- One row per phone. fcm_token is where Firebase Cloud Messaging delivers; p256dh and auth are the phone's own keys,
-- which its pushes are encrypted to, checked as a browser's are.
create table notify.push_devices (
  id uuid primary key,
  user_id uuid not null,
  platform text not null check (platform in ('android')),
  fcm_token text not null unique check (char_length(fcm_token) between 1 and 1000),
  p256dh text not null check (p256dh ~ '^[A-Za-z0-9_-]{80,100}$'),
  auth text not null check (auth ~ '^[A-Za-z0-9_-]{16,30}$'),
  app_version text check (app_version is null or char_length(app_version) <= 40),
  created_at timestamptz not null default now(),
  last_used_at timestamptz,
  failures smallint not null default 0
);
create index push_devices_user_idx on notify.push_devices (user_id);

alter table notify.push_devices enable row level security;
alter table notify.push_devices force row level security;
create policy push_devices_owner on notify.push_devices for all to svc_notify using (true) with check (true);
grant select, insert, update, delete on notify.push_devices to svc_notify;
