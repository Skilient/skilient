-- GIN indexes for `people.searchPeople` (W15 300-VU load test finding).
-- Covers the name+username tsvector branch and department ILIKE branch so Postgres executes a
-- BitmapOr of GIN index scans instead of sequential scans across `people.profiles`.

create index if not exists profiles_name_username_search_idx
  on people.profiles using gin (to_tsvector('simple', coalesce(full_name, '') || ' ' || coalesce(username, '')));

create index if not exists profiles_department_trgm_idx
  on people.profiles using gin (department extensions.gin_trgm_ops);
