-- Global project ideas (work.ideas) are reportable and removable by Trust moderators
-- (docs/scope-2026-12-rework.md, section 6). Forward-only.

alter table trust.report_cases drop constraint report_cases_target_type_check;
alter table trust.report_cases add constraint report_cases_target_type_check
  check (target_type in ('post', 'comment', 'message', 'profile', 'venture', 'idea', 'society', 'event', 'event_registration', 'record_entry'));
