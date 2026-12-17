-- The faculty portal is removed (docs/scope-2026-12-rework.md, section 3): portals.enabled loses its faculty switch
-- (as a new version, so the history stays) and its schema no longer allows one. Forward-only.

insert into trust.config (key, version, value, reason)
select c.key, c.version + 1, c.value - 'faculty', 'The faculty portal was removed (December 2026 rework, part 1).'
  from trust.config c
 where c.key = 'portals.enabled'
   and c.version = (select max(version) from trust.config where key = 'portals.enabled')
   and c.value ? 'faculty';

update trust.config_keys
   set description = 'Which portals are open. While one is off its routes answer 404, its signup is refused and student pages hide its parts.',
       schema = '{"type": "object", "required": ["recruiter", "university"], "properties": {"recruiter": {"type": "boolean"}, "university": {"type": "boolean"}}, "additionalProperties": false}'::jsonb,
       updated_at = now()
 where key = 'portals.enabled';
