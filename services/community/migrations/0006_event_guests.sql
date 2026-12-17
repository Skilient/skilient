-- community: guests register for events by email (December 2026 rework, part 3.2; docs/scope-2026-12-rework.md
-- sections 4.4 and 5.1 to 5.3).
--
-- A guest is an email attendee (the table walk-ins already use) with a name, and their registration points at that
-- attendee instead of a user. Seats, the waitlist, approval, check-in and close-out stay one path: a guest's check-in
-- is an email check-in, so close-out lists them under walk_ins and credentials holds their entry for a claim.
-- When the guest later signs up with the same address, the registration gains their user id (it keeps the attendee,
-- so the emailed ticket still scans). Names and addresses are erased 180 days after the event.

alter table community.event_email_attendees add column name text check (name is null or char_length(name) between 1 and 120);
alter table community.event_email_attendees add column erased_at timestamptz;
alter table community.event_email_attendees alter column email drop not null;
alter table community.event_email_attendees add constraint event_email_attendees_erased check ((email is null) = (erased_at is not null));
create index event_email_attendees_email_idx on community.event_email_attendees (email) where email is not null;

alter table community.event_registrations alter column user_id drop not null;
alter table community.event_registrations add column email_attendee_id uuid references community.event_email_attendees (id) on delete cascade;
-- A guest's "stop emails" from their ticket page (reminders and the host's messages; never the ticket itself).
alter table community.event_registrations add column emails_off boolean not null default false;
alter table community.event_registrations add constraint event_registrations_who check (user_id is not null or email_attendee_id is not null);
create unique index event_registrations_guest_once on community.event_registrations (event_id, email_attendee_id) where email_attendee_id is not null;
create index event_registrations_attendee_idx on community.event_registrations (email_attendee_id) where email_attendee_id is not null;

-- A guest's form waiting for the 6-digit code sent to their address. Identity sends and checks the code (its
-- address codes: 15 minutes, 5 tries); this row keeps the form and identity's challenge until the code is entered.
create table community.guest_codes (
  id uuid primary key,
  event_id uuid not null references community.events (id) on delete cascade,
  email text not null check (char_length(email) between 6 and 254 and email = lower(email) and email ~ '^[^\s@]+@[^\s@]+$'),
  name text not null check (char_length(name) between 1 and 120),
  ticket_type_id uuid not null references community.event_ticket_types (id) on delete cascade,
  answers jsonb not null default '[]' check (jsonb_typeof(answers) = 'array'),
  challenge_id uuid not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
create index guest_codes_event_email_idx on community.guest_codes (event_id, email);
create index guest_codes_expires_idx on community.guest_codes (expires_at);

alter table community.guest_codes enable row level security;
alter table community.guest_codes force row level security;
create policy guest_codes_owner on community.guest_codes for all to svc_community using (true) with check (true);
grant select, insert, update, delete on community.guest_codes to svc_community;

-- How long guests' names and addresses are kept after the event (days), and forms started per address and per network an hour.
insert into community.config (key, value) values
  ('events.guests', '{"keep_days": 180, "per_email_hour": 5, "per_network_hour": 20}'::jsonb)
on conflict (key) do nothing;
