-- The faculty portal is removed (docs/scope-2026-12-rework.md, section 3): its tour's saved progress goes and the
-- check no longer allows it. Forward-only.

delete from people.tour_progress where tour_id = 'faculty';
alter table people.tour_progress drop constraint tour_progress_tour_id_check;
alter table people.tour_progress add constraint tour_progress_tour_id_check check (tour_id in ('student', 'recruiter', 'uni_admin'));
