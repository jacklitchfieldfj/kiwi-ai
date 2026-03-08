-- ============================================================
-- MIGRATION 003: "Last Time" comparison RPC function
-- ============================================================
-- This function powers the core feature: showing what you did last time
-- for the same exercise with the same set/rep configuration.
-- It works ACROSS workouts — if Workout A and Workout B both have
-- 5x5 barbell bench, they share the same comparison history.

create or replace function get_last_performance(
  p_exercise_id uuid,
  p_target_reps integer,
  p_set_count integer
)
returns table (
  session_id uuid,
  session_date timestamptz,
  set_number integer,
  actual_reps integer,
  weight numeric(7,2)
)
language sql
stable
as $$
  with matching_sessions as (
    select
      se.session_id,
      s.started_at as session_date,
      count(*) as entry_count
    from public.session_entries se
    join public.sessions s on s.id = se.session_id
    where se.exercise_id = p_exercise_id
      and se.target_reps = p_target_reps
      and s.status = 'completed'
      and se.actual_reps is not null
    group by se.session_id, s.started_at
    having count(*) = p_set_count
    order by s.started_at desc
    limit 1
  )
  select
    se.session_id,
    ms.session_date,
    se.set_number,
    se.actual_reps,
    se.weight
  from public.session_entries se
  join matching_sessions ms on ms.session_id = se.session_id
  where se.exercise_id = p_exercise_id
    and se.target_reps = p_target_reps
  order by se.set_number;
$$;
