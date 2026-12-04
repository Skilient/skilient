-- Transactional emails sent by web through notify (W13 Q2): university_request, org_invite,
-- uni_admin_invite and fair_invite. Never held by the daily notification cap (like ops_alert).
-- Forward-only.
alter table notify.email_queue drop constraint if exists email_queue_kind_check;
alter table notify.email_queue
  add constraint email_queue_kind_check
  check (kind in ('instant', 'digest', 'university_launch', 'record_claim', 'ops_alert', 'transactional'));
