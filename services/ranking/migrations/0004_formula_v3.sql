-- Ranking Formula v3 (December 2026 rework, part 3.3; scope section 5.2, rounds 11 and 12):
-- record_entries gains source_id (the event id) so attended/completed deduplicate one per event,
-- and formula v3 adds record.attended = 5 (verified-host event certificates count within Record caps;
-- Luminary drops the teacher-or-hire condition). Forward-only.

alter table ranking.record_entries add column if not exists source_id uuid;

insert into ranking.formulas (version, value, effective_at, reason) values
  (3,
   '{"caps": {"work": 1125, "record": 100, "skills": 500, "momentum": 375, "credentials": 125, "endorsements": 375}, "work": {"member": 1.0, "pr_cap": 200, "creator": 1.3, "pr_points": 10, "venture_points": 150, "unconfirmed_entry": 0.25}, "decay": {"floor": 0.4, "weekly": 0.02, "grace_days": 14}, "rings": {"window_days": 180}, "tiers": {"flare": 250, "shine": 500, "spark": 100, "radiant": 1000, "luminary": 2000, "drop_days": 14, "radiant_top": 0.1, "shine_level": 3, "luminary_top": 0.02, "flare_ventures": 2, "shine_completed": 1, "flare_endorsements": 3}, "record": {"places": {"1": 30, "2": 20, "3": 15}, "officer": 25, "attended": 5, "finalist": 10, "hold_days": 30, "president": 35, "society_cap": 50, "min_entrants": 5, "volunteer_hour": 2, "volunteer_year_cap": 20}, "skills": {"span_bonus": 0.1, "level_points": {"2": 15, "3": 20, "4": 25}, "span_categories": 3}, "momentum": {"weeks": 12, "join_cap": 40, "join_hours": 72, "confirm_cap": 40, "content_cap": 175, "join_points": 4, "min_answers": 5, "week_points": 10, "confirm_points": 2, "citizenship_cap": 80, "consistency_cap": 120, "min_non_friends": 3}, "penalties": {"low": 50, "high": 300, "medium": 150, "months": 12}, "batch_size": 500, "complexity": {"base": 0.8, "span": 0.5, "max_tags": 8, "min_team": 2, "min_weeks": 1, "team_range": 4, "weeks_range": 15, "max_extra_deliverables": 3}, "rapid_gain": {"points": 150, "completions": 2, "completion_days": 7}, "credentials": {"points": 40, "recognised": 1.5}, "endorsements": {"mutual": 0.5, "points": 15, "tier_weights": {"raw": 0.5, "none": 0.5, "flare": 0.9, "shine": 1.1, "spark": 0.7, "radiant": 1.3, "luminary": 1.5}}}'::jsonb,
   '2026-12-14 00:00:00+00',
   'December 2026 rework formula v3: verified-host event certificates (attended/completed) worth 5 rank points within Record caps; Luminary drops teacher-or-hire condition.')
on conflict (version) do nothing;
