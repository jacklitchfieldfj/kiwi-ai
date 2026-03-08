-- ============================================================
-- MIGRATION 004: Seed data - starter exercises + sample workout
-- ============================================================

-- Common exercises to get started
insert into public.exercises (name, category, equipment) values
  ('Barbell Bench Press', 'chest', 'barbell'),
  ('Incline Dumbbell Press', 'chest', 'dumbbell'),
  ('Cable Fly', 'chest', 'cable'),
  ('Dumbbell Fly', 'chest', 'dumbbell'),
  ('Barbell Squat', 'legs', 'barbell'),
  ('Front Squat', 'legs', 'barbell'),
  ('Leg Press', 'legs', 'machine'),
  ('Romanian Deadlift', 'legs', 'barbell'),
  ('Leg Curl', 'legs', 'machine'),
  ('Leg Extension', 'legs', 'machine'),
  ('Bulgarian Split Squat', 'legs', 'dumbbell'),
  ('Barbell Row', 'back', 'barbell'),
  ('Lat Pulldown', 'back', 'cable'),
  ('Seated Cable Row', 'back', 'cable'),
  ('Pull-Up', 'back', 'bodyweight'),
  ('Overhead Press', 'shoulders', 'barbell'),
  ('Lateral Raise', 'shoulders', 'dumbbell'),
  ('Face Pull', 'shoulders', 'cable'),
  ('Barbell Curl', 'arms', 'barbell'),
  ('Dumbbell Curl', 'arms', 'dumbbell'),
  ('Hammer Curl', 'arms', 'dumbbell'),
  ('Tricep Pushdown', 'arms', 'cable'),
  ('Overhead Tricep Extension', 'arms', 'cable'),
  ('Dip', 'arms', 'bodyweight'),
  ('Deadlift', 'back', 'barbell'),
  ('Plank', 'core', 'bodyweight'),
  ('Hanging Leg Raise', 'core', 'bodyweight'),
  ('Cable Crunch', 'core', 'cable');

-- Sample workout: Chest Day
insert into public.workout_templates (name, description) values
  ('Chest Day', 'Heavy chest focus with compound and isolation movements');

-- Add exercises to the sample workout
-- (We reference exercises by name using a subquery since we don't know the UUIDs)
insert into public.workout_template_exercises (workout_template_id, exercise_id, station_order, sets, reps, rest_seconds, notes)
select
  wt.id,
  e.id,
  v.station_order,
  v.sets,
  v.reps,
  v.rest_seconds,
  v.notes
from (values
  ('Barbell Bench Press', 1, 5, 5, 180, 'Warm up with bar first'),
  ('Incline Dumbbell Press', 2, 4, 8, 120, null),
  ('Cable Fly', 3, 3, 12, 90, 'Squeeze at the top'),
  ('Dip', 4, 3, 10, 90, 'Lean forward for chest emphasis')
) as v(exercise_name, station_order, sets, reps, rest_seconds, notes)
join public.exercises e on e.name = v.exercise_name
cross join (select id from public.workout_templates where name = 'Chest Day' limit 1) wt;

-- Sample workout: Full Body
insert into public.workout_templates (name, description) values
  ('Full Body A', 'Compound-focused full body workout');

insert into public.workout_template_exercises (workout_template_id, exercise_id, station_order, sets, reps, rest_seconds, notes)
select
  wt.id,
  e.id,
  v.station_order,
  v.sets,
  v.reps,
  v.rest_seconds,
  v.notes
from (values
  ('Barbell Squat', 1, 5, 5, 180, 'Below parallel'),
  ('Barbell Bench Press', 2, 5, 5, 180, null),
  ('Barbell Row', 3, 5, 5, 180, null),
  ('Overhead Press', 4, 3, 8, 120, null),
  ('Barbell Curl', 5, 3, 10, 90, null),
  ('Tricep Pushdown', 6, 3, 10, 90, null)
) as v(exercise_name, station_order, sets, reps, rest_seconds, notes)
join public.exercises e on e.name = v.exercise_name
cross join (select id from public.workout_templates where name = 'Full Body A' limit 1) wt;
