-- GitHub accounts that came over at the cutover have no tokens (they stayed in Supabase Vault), and were meant to
-- arrive as revoked so the student sees Reconnect (decisions 2026-11-26, W5). The import left revoked_at empty, so
-- the settings card says Connected while every nightly sync stops at "no token". Marks each live account that has
-- no tokens as revoked, and tells people (github.connected), as markRevoked does (src/store/github.ts). Commits,
-- evidence and levels stay; connecting the same GitHub account clears it. Linking stores the account and its
-- tokens in one transaction, so no working account matches. Forward-only.
with revoked as (
  update work.github_accounts a
     set revoked_at = now(), updated_at = now()
   where a.revoked_at is null
     and not exists (select 1 from work.github_tokens t where t.user_id = a.user_id)
  returning a.user_id
)
insert into platform.events (id, type, subjects, payload, producer)
select gen_random_uuid(), 'milestone.cleared', array[user_id],
       jsonb_build_object('user_id', user_id, 'key', 'github.connected'), 'svc_work'
  from revoked;
