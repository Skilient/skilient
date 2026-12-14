-- The skill swap is retired (docs/scope-2026-12-rework.md, section 3): its repeat and ring flags go, and flags are
-- rings and rapid gains again. Adjustments made from a swap flag keep their points; their flag link is cleared by
-- the foreign key. Forward-only.

delete from ranking.anti_gaming_flags where kind in ('swap_ring', 'swap_repeat');

alter table ranking.anti_gaming_flags drop constraint anti_gaming_flags_kind_check;
alter table ranking.anti_gaming_flags add constraint anti_gaming_flags_kind_check check (kind in ('ring', 'rapid_gain'));
