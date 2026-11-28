-- Job health for trust's watchdog (W10; the stack's alert_conditions read pg_cron's log and every pgmq queue).
-- Each service sees only its own jobs and schedules (row-level security by owner), so the watchdog reads this one
-- aggregate instead: per owner and kind, failures not followed by a success, the oldest overdue queued job, and
-- schedules that missed their slot. Kinds, owners and short error text only: no payloads. Forward-only.
create function platform.job_health(p_stuck_minutes integer, p_slow_minutes integer)
returns table (owner text, kind text, problem text, since timestamptz, detail text)
language sql
stable
security definer
set search_path = ''
as $$
  -- A kind whose latest finished job failed (after its last try) and no later one succeeded.
  select distinct on (j.owner, j.kind) j.owner, j.kind, 'failed', j.finished_at, left(coalesce(j.last_error, 'no error text'), 300)
    from platform.jobs j
   where j.status = 'failed' and j.finished_at > now() - interval '8 days'
     and not exists (select 1 from platform.jobs later
                      where later.owner = j.owner and later.kind = j.kind and later.status = 'done' and later.finished_at > j.finished_at)
  union all
  -- Work nobody is draining: due for longer than p_stuck_minutes.
  select j.owner, j.kind, 'stuck', min(j.run_at), count(*)::text || ' waiting'
    from platform.jobs j
   where j.status = 'queued' and j.run_at < now() - make_interval(mins => p_stuck_minutes)
   group by j.owner, j.kind
  union all
  -- A job locked past its lease and still running after p_slow_minutes.
  select j.owner, j.kind, 'slow', min(j.locked_until), count(*)::text || ' running'
    from platform.jobs j
   where j.status = 'running' and j.locked_until < now() - make_interval(mins => p_slow_minutes)
   group by j.owner, j.kind
  union all
  -- A schedule whose slot passed more than 15 minutes ago without a run.
  select s.owner, s.name, 'missed', s.next_run_at, coalesce('last ran ' || to_char(s.last_run_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || ' UTC', 'never ran')
    from platform.schedules s
   where s.next_run_at < now() - interval '15 minutes';
$$;

-- The function's owner reads every owner's rows (the tables force row-level security, even for their owner).
do $$
begin
  execute format('create policy jobs_health_read on platform.jobs for select to %I using (true)', current_user);
  execute format('create policy schedules_health_read on platform.schedules for select to %I using (true)', current_user);
end $$;

revoke all on function platform.job_health(integer, integer) from public;
grant execute on function platform.job_health(integer, integer) to svc;
