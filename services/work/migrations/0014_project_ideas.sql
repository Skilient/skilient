-- work: Global project ideas, Reddit-style votes (never feed ranking, feed, or anything paid; deliberate
-- exception documented in docs/scope-2026-12-rework.md §6 & §11), one-level comments, and optional
-- venture -> idea link. Forward-only. Every new table has forced row-level security with one policy for svc_work.

create table work.ideas (
  id uuid primary key,
  author_id uuid not null,
  university_id uuid not null,
  title text not null check (char_length(btrim(title)) between 3 and 120),
  problem text not null check (char_length(btrim(problem)) between 10 and 2000),
  skill_ids text[] not null default '{}' check (cardinality(skill_ids) <= 10),
  team_size smallint not null default 4 check (team_size between 2 and 6),
  link text check (link is null or (link ~ '^https://' and char_length(link) <= 500)),
  image_path text check (image_path is null or char_length(image_path) <= 200),
  status text not null default 'open' check (status in ('open', 'closed')),
  removed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index ideas_created_idx on work.ideas (created_at desc) where removed_at is null;
create index ideas_author_idx on work.ideas (author_id, created_at desc);
create index ideas_skills_idx on work.ideas using gin (skill_ids);

create table work.idea_votes (
  idea_id uuid not null references work.ideas (id) on delete cascade,
  user_id uuid not null,
  value smallint not null check (value in (-1, 1)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (idea_id, user_id)
);
create index idea_votes_idea_idx on work.idea_votes (idea_id);
create index idea_votes_user_idx on work.idea_votes (user_id);

create table work.idea_comments (
  id uuid primary key,
  idea_id uuid not null references work.ideas (id) on delete cascade,
  author_id uuid not null,
  parent_id uuid references work.idea_comments (id) on delete cascade,
  body text not null check (deleted_at is not null or char_length(btrim(body)) between 1 and 1000),
  deleted_at timestamptz,
  created_at timestamptz not null default now()
);
create index idea_comments_idea_idx on work.idea_comments (idea_id, created_at);
create index idea_comments_author_idx on work.idea_comments (author_id);

alter table work.ventures add column if not exists idea_id uuid references work.ideas (id) on delete set null;
create index if not exists ventures_idea_idx on work.ventures (idea_id) where idea_id is not null;

alter table work.ideas enable row level security;
alter table work.ideas force row level security;
create policy ideas_owner on work.ideas for all to svc_work using (true) with check (true);
grant select, insert, update, delete on work.ideas to svc_work;

alter table work.idea_votes enable row level security;
alter table work.idea_votes force row level security;
create policy idea_votes_owner on work.idea_votes for all to svc_work using (true) with check (true);
grant select, insert, update, delete on work.idea_votes to svc_work;

alter table work.idea_comments enable row level security;
alter table work.idea_comments force row level security;
create policy idea_comments_owner on work.idea_comments for all to svc_work using (true) with check (true);
grant select, insert, update, delete on work.idea_comments to svc_work;
