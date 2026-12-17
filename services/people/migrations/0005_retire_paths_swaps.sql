-- Paths and Skill swap are retired (docs/scope-2026-12-rework.md, part 1): their first-visit tips and work's
-- `paths.next` fact go.
delete from people.tips_seen where tip_id in ('swaps', 'paths');
alter table people.tips_seen drop constraint tips_seen_tip_id_check;
alter table people.tips_seen
  add constraint tips_seen_tip_id_check
  check (tip_id in ('opportunities', 'venture', 'cv', 'score', 'privacy', 'credentials'));

delete from people.fact_values where key = 'paths.next';
