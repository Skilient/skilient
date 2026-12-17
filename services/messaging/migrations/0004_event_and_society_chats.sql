-- messaging: event chats and society chats (December 2026 rework, part 3.5; docs/scope-2026-12-rework.md section 9.1 & 9.3).
-- Event chats: confirmed registrants with accounts auto-join, can leave, host/co-hosts moderate, read-only 7 days after event end.
-- Society chats: members auto-join, officers moderate, leaving society leaves chat. Forward-only.

alter table messaging.threads drop constraint if exists threads_type_check;
alter table messaging.threads drop constraint if exists threads_check;
alter table messaging.threads drop constraint if exists threads_check1;

alter table messaging.threads add column if not exists event_id uuid unique;
alter table messaging.threads add column if not exists society_id uuid unique;
alter table messaging.threads add column if not exists title text;
alter table messaging.threads add column if not exists read_only_after timestamptz;

alter table messaging.threads add constraint threads_type_check check (type in ('dm', 'group', 'event', 'society'));
alter table messaging.threads add constraint threads_kind_key_check check (
  (type = 'dm' and dm_key is not null and venture_id is null and event_id is null and society_id is null)
  or (type = 'group' and venture_id is not null and dm_key is null and event_id is null and society_id is null)
  or (type = 'event' and event_id is not null and dm_key is null and venture_id is null and society_id is null)
  or (type = 'society' and society_id is not null and dm_key is null and venture_id is null and event_id is null)
);

alter table messaging.members add column if not exists role text not null default 'member' check (role in ('member', 'moderator'));
alter table messaging.members add column if not exists muted_by_mod_until timestamptz;
