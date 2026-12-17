-- Code checks and the "AI-assisted" label are retired (docs/scope-2026-12-rework.md, section 3): recruiters can no
-- longer filter talent by a passed code check, and the index keeps neither list. Saved searches drop the filter so
-- they still run.
update market.saved_searches set filters = filters - 'code_check' where filters ? 'code_check';
alter table market.talent_index drop column checked_skills, drop column ai_skills;
