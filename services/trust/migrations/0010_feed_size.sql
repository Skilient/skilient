-- feed.window.feed_size (decisions 2026-12-29): a student's feed holds this many posts. With fewer recent ones, older
-- posts fill it; with more, the lowest-scoring go first, then the oldest. It replaces `candidates`, which stays
-- accepted so values saved before this still validate, but is no longer read. Content keeps the same default
-- (services/content/src/domain/config.ts). Forward-only.

update trust.config_keys
   set description = 'How far back the feed looks, and how many posts it holds (feed_size; candidates is no longer used).',
       schema = jsonb_set(
                  jsonb_set(schema, '{properties,feed_size}', '{"type": "integer", "minimum": 1, "maximum": 500}'::jsonb),
                  '{required}',
                  (schema -> 'required') - 'candidates'
                ),
       updated_at = now()
 where key = 'feed.window';

insert into trust.config (key, version, value, reason)
select c.key, c.version + 1, (c.value - 'candidates') || '{"feed_size": 150}'::jsonb,
       'Ahmed, 2026-12-29: the feed always holds 150 posts when there are that many; over that, the lowest-scoring go first, then the oldest.'
  from trust.config c
 where c.key = 'feed.window'
   and c.version = (select max(version) from trust.config where key = 'feed.window')
on conflict (key, version) do nothing;
