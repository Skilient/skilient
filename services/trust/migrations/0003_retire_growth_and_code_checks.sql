-- Skill swaps, paths, proof tasks and code checks are retired (docs/scope-2026-12-rework.md, section 3): reports
-- about swaps, appeals of code-check results, and the four config keys (every saved version) go, and the checks
-- no longer allow them. Forward-only.

delete from trust.appeals
 where decision_type = 'code_check'
    or (decision_type = 'report_case' and decision_id in (select id from trust.report_cases where target_type = 'swap'));
delete from trust.report_cases where target_type = 'swap';

alter table trust.report_cases drop constraint report_cases_target_type_check;
alter table trust.report_cases add constraint report_cases_target_type_check
  check (target_type in ('post', 'comment', 'message', 'profile', 'venture', 'society', 'event', 'event_registration', 'record_entry'));

alter table trust.appeals drop constraint appeals_decision_type_check;
alter table trust.appeals add constraint appeals_decision_type_check
  check (decision_type in ('sanction', 'report_case', 'cv_revocation', 'credential', 'record_revocation'));

delete from trust.config where key in ('code_check.limits', 'paths.seed', 'swaps.limits', 'tasks.limits');
delete from trust.config_keys where key in ('code_check.limits', 'paths.seed', 'swaps.limits', 'tasks.limits');
