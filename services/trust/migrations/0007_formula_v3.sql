-- Ranking Formula v3 (December 2026 rework, part 3.3; scope section 5.2, rounds 11 and 12):
-- verified-host event certificates (attended/completed) are worth 5 rank points within Record caps,
-- and Luminary drops the teacher-or-hire condition. Forward-only.

update trust.config_keys
   set schema = jsonb_set(
                  jsonb_set(
                    schema,
                    '{properties,record,properties,attended}',
                    '{"type": "number", "minimum": 0}'::jsonb
                  ),
                  '{properties,record,required}',
                  case
                    when (schema #> '{properties,record,required}') @> '["attended"]'::jsonb
                      then schema #> '{properties,record,required}'
                    else (schema #> '{properties,record,required}') || '["attended"]'::jsonb
                  end
                ),
       updated_at = now()
 where key = 'ranking.formula';

insert into trust.config (key, version, value, reason)
select c.key,
       3,
       jsonb_set(c.value, '{record,attended}', '5'::jsonb),
       'December 2026 rework formula v3: verified-host event certificates (attended/completed) worth 5 rank points within Record caps; Luminary drops teacher-or-hire condition.'
  from trust.config c
 where c.key = 'ranking.formula'
   and c.version = 2
on conflict (key, version) do nothing;
