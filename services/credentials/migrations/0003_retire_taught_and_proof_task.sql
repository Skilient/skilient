-- The skill swap and proof tasks are retired (docs/scope-2026-12-rework.md, section 3; none of their entries was
-- ever issued): the Taught and Proof task kinds and the swap and task sources go from the Record. Forward-only.

delete from credentials.record_entries where kind in ('taught', 'proof_task') or source in ('swap', 'task');

alter table credentials.record_entries drop constraint record_entries_kind_check;
alter table credentials.record_entries add constraint record_entries_kind_check
  check (kind in ('attended', 'completed', 'result', 'office_bearer', 'volunteer', 'venture_completed'));

alter table credentials.record_entries drop constraint record_entries_source_check;
alter table credentials.record_entries add constraint record_entries_source_check
  check (source in ('event', 'session', 'term', 'venture'));
