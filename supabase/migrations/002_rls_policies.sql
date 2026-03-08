-- ============================================================
-- MIGRATION 002: Row Level Security (MVP - single user, no auth)
-- ============================================================
-- RLS = Row Level Security. It controls WHO can read/write WHICH rows.
-- For MVP, we allow anonymous access to everything since it's just you.
-- Before going multi-user, these policies MUST be replaced with proper auth.

alter table public.exercises enable row level security;
alter table public.workout_templates enable row level security;
alter table public.workout_template_exercises enable row level security;
alter table public.sessions enable row level security;
alter table public.session_entries enable row level security;

create policy "anon_full_access" on public.exercises
  for all to anon using (true) with check (true);

create policy "anon_full_access" on public.workout_templates
  for all to anon using (true) with check (true);

create policy "anon_full_access" on public.workout_template_exercises
  for all to anon using (true) with check (true);

create policy "anon_full_access" on public.sessions
  for all to anon using (true) with check (true);

create policy "anon_full_access" on public.session_entries
  for all to anon using (true) with check (true);
