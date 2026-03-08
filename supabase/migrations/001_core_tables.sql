-- ============================================================
-- MIGRATION 001: Core Tables for Kiwi AI
-- ============================================================

-- Enable UUID generation
create extension if not exists "uuid-ossp";

-- -----------------------------------------------------------
-- 1. exercises: Master list of all exercises
-- -----------------------------------------------------------
create table public.exercises (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  category text,
  equipment text,
  created_at timestamptz not null default now()
);

create index idx_exercises_name on public.exercises (name);

-- -----------------------------------------------------------
-- 2. workout_templates: Workout definitions
-- -----------------------------------------------------------
create table public.workout_templates (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------
-- 3. workout_template_exercises: Ordered exercises in a workout
-- -----------------------------------------------------------
create table public.workout_template_exercises (
  id uuid primary key default uuid_generate_v4(),
  workout_template_id uuid not null references public.workout_templates(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete restrict,
  station_order integer not null,
  sets integer not null default 3,
  reps integer not null default 10,
  rest_seconds integer,
  notes text,

  constraint unique_template_exercise_order
    unique (workout_template_id, station_order)
);

create index idx_wte_template on public.workout_template_exercises (workout_template_id);

-- -----------------------------------------------------------
-- 4. sessions: Actual workout sessions
-- -----------------------------------------------------------
create type session_status as enum ('in_progress', 'completed', 'abandoned');

create table public.sessions (
  id uuid primary key default uuid_generate_v4(),
  workout_template_id uuid references public.workout_templates(id) on delete set null,
  status session_status not null default 'in_progress',
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  notes text,
  timer_duration_seconds integer default 0,
  created_at timestamptz not null default now()
);

create index idx_sessions_status on public.sessions (status);
create index idx_sessions_started on public.sessions (started_at desc);

-- -----------------------------------------------------------
-- 5. session_entries: Individual set logs (THE core comparison data)
-- -----------------------------------------------------------
create table public.session_entries (
  id uuid primary key default uuid_generate_v4(),
  session_id uuid not null references public.sessions(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete restrict,
  station_order integer not null,
  set_number integer not null,
  target_reps integer not null,
  actual_reps integer,
  weight numeric(7,2),
  notes text,
  completed_at timestamptz,
  created_at timestamptz not null default now(),

  constraint unique_session_exercise_set
    unique (session_id, exercise_id, set_number)
);

create index idx_entries_exercise on public.session_entries (exercise_id);
create index idx_entries_session on public.session_entries (session_id);
create index idx_entries_exercise_reps on public.session_entries (exercise_id, target_reps);
