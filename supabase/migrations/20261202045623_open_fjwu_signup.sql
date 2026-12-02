-- Open student signup at Fatima Jinnah Women University, as requested.
-- The live_at transition also queues the usual launch email for confirmed requesters.
do $$
declare
  v_university uuid;
begin
  select u.id into v_university
    from public.universities u
   where u.slug = 'fatima-jinnah-women-university'
     and exists (
       select 1 from public.university_domains d
        where d.university_id = u.id and d.domain = 'fjwu.edu.pk'
     );

  if v_university is null then
    raise exception 'Fatima Jinnah Women University with fjwu.edu.pk domain was not found';
  end if;

  update public.universities
     set live_at = coalesce(live_at, now())
   where id = v_university;
end;
$$;
