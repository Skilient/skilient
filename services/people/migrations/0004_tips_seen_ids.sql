-- Allow first-visit tips for Skill swaps, Paths and Credentials (UX-121).
alter table people.tips_seen drop constraint if exists tips_seen_tip_id_check;
alter table people.tips_seen
  add constraint tips_seen_tip_id_check
  check (tip_id in ('opportunities', 'venture', 'cv', 'score', 'privacy', 'swaps', 'paths', 'credentials'));
