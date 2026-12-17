-- Forward-only migration for image-only posts, UX-103 (open feed without 2-hour seed gating),
-- and public post preview safety (author ban tracking on content.members).

-- Allow empty post body when images are attached (enforced in content's createPost/editPost).
alter table content.posts drop constraint if exists posts_body_check;
alter table content.posts add constraint posts_body_check check (char_length(btrim(body)) <= 2000);

-- UX-103: new posts start in 'limited' rather than 'seed' so small universities see them right away.
alter table content.posts alter column stage set default 'limited';

-- Author ban timestamp for signed-out public post preview checks.
alter table content.members add column if not exists banned_until timestamptz;
