-- Paths and the skill swap are retired (docs/scope-2026-12-rework.md, section 3): their Openings cards go, so
-- the "seen" marks for them go too. Forward-only.

delete from market.openings_seen where category in ('paths', 'swaps');
