-- The faculty portal is removed (docs/scope-2026-12-rework.md, section 3). In the (closed) university portal its
-- parts go with it: the teachers directory module, featured-faculty blocks on ecosphere pages, and the faculty
-- engagement area of the dashboard. Hackathon judging stays behind the portal gate until part 3 turns hackathons into events. Forward-only.

update market.ecosphere_config set modules = modules - 'teachers' where modules ? 'teachers';
alter table market.ecosphere_config
  alter column modules set default '{"feed": true, "ideas": true, "events": true, "job_board": true, "leaderboard": true}'::jsonb;

update market.ecosphere_pages
   set blocks = (select coalesce(jsonb_agg(b order by n), '[]'::jsonb)
                   from jsonb_array_elements(blocks) with ordinality as x(b, n)
                  where b ->> 'type' is distinct from 'faculty')
 where jsonb_path_exists(blocks, '$[*] ? (@.type == "faculty")');

delete from market.uni_stats where area = 'faculty';
alter table market.uni_stats drop constraint uni_stats_area_check;
alter table market.uni_stats add constraint uni_stats_area_check
  check (area in ('home', 'adoption', 'activity', 'skills', 'skills_gap', 'tiers', 'outcomes', 'benchmark'));

-- Billing's uni.faculty_panel key is gone (billing 0003): the copy of it goes too.
delete from market.entitlements where key = 'uni.faculty_panel';
