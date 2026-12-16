-- Hackathons are now community events with no judging in Skilient (docs/scope-2026-12-rework.md, section 4.1 & round 12).
-- Market's university hackathons and competition_judges retire here; recruiter skill competitions (host_type = 'org')
-- stay intact behind the recruiter portal flag. Forward-only.

drop table if exists market.competition_judges cascade;

delete from market.competitions where host_type = 'university';
