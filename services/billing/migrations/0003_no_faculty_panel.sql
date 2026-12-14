-- billing (December rework, part 1, 2026-12-14): the faculty portal is gone, so university plans lose the faculty
-- panel. The key leaves the plans' grant templates, any grant or counter that names it, what was last published for it,
-- and the registry. Market drops its copy in its own 0006.
update billing.plans set grants = grants - 'uni.faculty_panel' where grants ? 'uni.faculty_panel';
delete from billing.published where name = 'uni.faculty_panel';
delete from billing.usage_counters where key = 'uni.faculty_panel';
delete from billing.entitlement_grants where key = 'uni.faculty_panel';
delete from billing.entitlement_key_aliases where key = 'uni.faculty_panel';
delete from billing.entitlement_keys where key = 'uni.faculty_panel';
