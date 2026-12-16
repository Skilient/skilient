-- Direct (non-bell) Web Push entries on notify.push_queue (Part 5 / UX-081 chat push fix). Forward-only.
-- Chat messages stay off notify.notifications (bell), so they enqueue their push payload directly on push_queue.

alter table notify.push_queue
  alter column notification_id drop not null;

alter table notify.push_queue
  add column if not exists payload jsonb check (payload is null or jsonb_typeof(payload) = 'object');

alter table notify.push_queue
  add constraint push_queue_source_check
  check (notification_id is not null or payload is not null);
