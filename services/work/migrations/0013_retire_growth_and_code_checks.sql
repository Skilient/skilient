-- work: code checks, paths, proof tasks and skill swaps are retired (docs/scope-2026-12-rework.md, section 3;
-- Ahmed, 2026-12-14). Their tables, settings and the ranking-flag copy that only the proof-task peer check read go.
-- A code check passed before this keeps its L4 (Ahmed, Q1): the passes are kept in work.code_check_passes, which
-- the level rule and the skill drawer read. No Taught or Proof task Record entry was ever issued (round 10), so
-- nothing else is kept. Forward-only.

create table work.code_check_passes (
  user_id uuid not null,
  skill_id text not null references work.skills (id),
  passed_at timestamptz not null,
  primary key (user_id, skill_id)
);
create index code_check_passes_skill_idx on work.code_check_passes (skill_id);

alter table work.code_check_passes enable row level security;
alter table work.code_check_passes force row level security;
create policy code_check_passes_owner on work.code_check_passes for all to svc_work using (true) with check (true);
grant select, insert, update, delete on work.code_check_passes to svc_work;

insert into work.code_check_passes (user_id, skill_id, passed_at)
select user_id, skill_id, min(coalesce(graded_at, submitted_at, requested_at))
  from work.code_checks
 where status = 'passed'
 group by user_id, skill_id;

drop table work.task_reviews;
drop table work.task_attempts;
drop table work.proof_tasks;
drop table work.path_follows;
drop table work.path_skills;
drop table work.paths;
drop table work.swap_notes;
drop table work.swap_sessions;
drop table work.swaps;
drop table work.swap_offers;
drop table work.swap_wants;
drop table work.code_checks;
drop table work.code_check_prompts;
drop table work.ranking_flags;

delete from work.config where key in ('code_check.limits', 'paths.seed', 'swaps.limits', 'tasks.limits');
