-- Guests' event emails (December 2026 rework, part 3.2; docs/scope-2026-12-rework.md section 5.3). A guest registers
-- for an event without an account, so their ticket, waitlist and decision, reminders, the host's messages, changes
-- and a cancellation are emailed. The queue holds the registration id and what happened; the address, name and
-- ticket link are read from community (GuestContacts) when the email is sent.
alter table notify.email_queue drop constraint if exists email_queue_kind_check;
alter table notify.email_queue
  add constraint email_queue_kind_check
  check (kind in ('instant', 'digest', 'university_launch', 'record_claim', 'ops_alert', 'transactional', 'guest_event'));
