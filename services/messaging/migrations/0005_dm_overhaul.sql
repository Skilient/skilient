-- DM & Chat overhaul (December 2026 rework, part 5; scope section 9):
-- - "who can message me" (dm_policy, default university, Ahmed Q33) & show_active on messaging.profiles
-- - message request state, delivered marks, inbox pin (up to 3) & archive on messaging.members
-- - any single emoji reactions on messaging.reactions (Ahmed Q32)
-- Forward-only.

alter table messaging.profiles
  add column if not exists dm_policy text not null default 'university'
    check (dm_policy in ('everyone', 'university', 'friends')),
  add column if not exists show_active boolean not null default true;

alter table messaging.members
  add column if not exists request_state text not null default 'accepted'
    check (request_state in ('pending', 'accepted', 'declined')),
  add column if not exists last_delivered_at timestamptz,
  add column if not exists pinned_at timestamptz,
  add column if not exists archived_at timestamptz;

alter table messaging.reactions drop constraint if exists reactions_emoji_check;
alter table messaging.reactions
  add constraint reactions_emoji_len_check check (char_length(emoji) between 1 and 16);
