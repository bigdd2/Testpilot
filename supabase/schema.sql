-- TestPilot — Supabase schema (prepared 2026-12-16)
-- Run this once in your Supabase project: Dashboard -> SQL Editor -> New query -> Run.
-- It creates the tables TestPilot needs, enables Row Level Security, and adds
-- safe starter policies. It does NOT insert the 129 sample questions; those
-- will be seeded/imported through the app's admin area after connection.
--
-- Security note: never put the Supabase service_role key in the frontend.
-- The frontend uses only the project URL + anon/publishable key, protected by RLS.
-- For production CBT integrity, move grading to a Postgres RPC / Edge Function
-- so correct answers are never sent to the browser during an exam.

create extension if not exists pgcrypto;

-- ---------- People ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text,
  role text not null default 'student' check (role in ('student','admin')),
  university text,
  faculty text,
  department text,
  academic_level text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- Academic structure ----------
create table if not exists public.universities (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.faculties (
  id uuid primary key default gen_random_uuid(),
  university_id uuid references public.universities(id) on delete set null,
  name text not null,
  created_at timestamptz not null default now(),
  unique (university_id, name)
);

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  faculty_id uuid references public.faculties(id) on delete set null,
  name text not null,
  created_at timestamptz not null default now(),
  unique (faculty_id, name)
);

create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  description text,
  faculty_id uuid references public.faculties(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  academic_level text,
  semester text,
  difficulty text check (difficulty in ('Beginner','Intermediate','Advanced')),
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.topics (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  unique (course_id, title)
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  topic_id uuid references public.topics(id) on delete set null,
  difficulty text not null default 'Intermediate'
    check (difficulty in ('Beginner','Intermediate','Advanced')),
  question_text text not null,
  option_a text not null,
  option_b text not null,
  option_c text not null,
  option_d text not null,
  correct_answer text not null check (correct_answer in ('A','B','C','D')),
  explanation text,
  is_published boolean not null default true,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- Student activity ----------
create table if not exists public.enrollments (
  user_id uuid not null references public.profiles(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, course_id)
);

create table if not exists public.bookmarks (
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, question_id)
);

create table if not exists public.practice_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  course_id uuid references public.courses(id) on delete set null,
  topic_id uuid references public.topics(id) on delete set null,
  mode text,
  total_questions int not null default 0,
  correct_count int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.exam_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  course_id uuid references public.courses(id) on delete set null,
  total_questions int not null default 0,
  correct_count int not null default 0,
  incorrect_count int not null default 0,
  unanswered_count int not null default 0,
  percentage numeric(5,2) not null default 0,
  passed boolean not null default false,
  time_spent_seconds int not null default 0,
  started_at timestamptz not null default now(),
  submitted_at timestamptz
);

create table if not exists public.attempt_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.exam_attempts(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  selected_answer text check (selected_answer in ('A','B','C','D')),
  is_correct boolean,
  marked_for_review boolean not null default false,
  unique (attempt_id, question_id)
);

create index if not exists idx_questions_course on public.questions(course_id);
create index if not exists idx_questions_topic on public.questions(topic_id);
create index if not exists idx_topics_course on public.topics(course_id);
create index if not exists idx_attempts_user on public.exam_attempts(user_id, submitted_at desc);
create index if not exists idx_bookmarks_user on public.bookmarks(user_id);

-- Leaderboard: aggregate view (no private answer data)
create or replace view public.leaderboard as
select
  p.id as user_id,
  coalesce(p.full_name, split_part(p.email, '@', 1)) as display_name,
  count(a.id) filter (where a.submitted_at is not null) as tests_completed,
  coalesce(round(avg(a.percentage) filter (where a.submitted_at is not null), 2), 0) as average_percentage,
  coalesce(sum(a.correct_count), 0) * 10 as points
from public.profiles p
left join public.exam_attempts a on a.user_id = p.id
group by p.id, p.full_name, p.email;

-- ---------- Row Level Security ----------
alter table public.profiles enable row level security;
alter table public.universities enable row level security;
alter table public.faculties enable row level security;
alter table public.departments enable row level security;
alter table public.courses enable row level security;
alter table public.topics enable row level security;
alter table public.questions enable row level security;
alter table public.enrollments enable row level security;
alter table public.bookmarks enable row level security;
alter table public.practice_sessions enable row level security;
alter table public.exam_attempts enable row level security;
alter table public.attempt_answers enable row level security;

create or replace function public.is_admin()
returns boolean language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

-- Profiles: own row, admins can read all
drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own or admin" on public.profiles
  for select using (id = auth.uid() or public.is_admin());
drop policy if exists "profiles insert own" on public.profiles;
create policy "profiles insert own" on public.profiles
  for insert with check (id = auth.uid());
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles
  for update using (id = auth.uid()) with check (id = auth.uid());

-- Catalogue: anyone can read published content; only admins write
do $$
declare t text;
begin
  foreach t in array array['universities','faculties','departments','courses','topics','questions']
  loop
    execute format('drop policy if exists "%s public read" on public.%I', t, t);
    execute format('drop policy if exists "%s admin write" on public.%I', t, t);
  end loop;
end $$;

create policy "universities public read" on public.universities for select using (true);
create policy "faculties public read" on public.faculties for select using (true);
create policy "departments public read" on public.departments for select using (true);
create policy "courses public read" on public.courses for select using (is_published or public.is_admin());
create policy "topics public read" on public.topics for select using (true);
create policy "questions public read" on public.questions for select using (is_published or public.is_admin());

create policy "universities admin write" on public.universities for all using (public.is_admin()) with check (public.is_admin());
create policy "faculties admin write" on public.faculties for all using (public.is_admin()) with check (public.is_admin());
create policy "departments admin write" on public.departments for all using (public.is_admin()) with check (public.is_admin());
create policy "courses admin write" on public.courses for all using (public.is_admin()) with check (public.is_admin());
create policy "topics admin write" on public.topics for all using (public.is_admin()) with check (public.is_admin());
create policy "questions admin write" on public.questions for all using (public.is_admin()) with check (public.is_admin());

-- Student-owned rows
drop policy if exists "enrollments own" on public.enrollments;
create policy "enrollments own" on public.enrollments for all using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "bookmarks own" on public.bookmarks;
create policy "bookmarks own" on public.bookmarks for all using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "practice own" on public.practice_sessions;
create policy "practice own" on public.practice_sessions for all using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
drop policy if exists "attempts own" on public.exam_attempts;
create policy "attempts own" on public.exam_attempts for all using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
drop policy if exists "answers own" on public.attempt_answers;
create policy "answers own" on public.attempt_answers for all
  using (exists (select 1 from public.exam_attempts a where a.id = attempt_id and (a.user_id = auth.uid() or public.is_admin())))
  with check (exists (select 1 from public.exam_attempts a where a.id = attempt_id and a.user_id = auth.uid()));

-- ---------- Role protection + automatic profile creation ----------
-- Without this, the "profiles update own" policy would let any signed-in
-- student set their own role to 'admin'. Force new profiles to 'student'
-- and block role changes unless an existing admin (or the SQL Editor /
-- service role, where auth.uid() is null) makes them.
create or replace function public.protect_profile_role()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    if auth.uid() is not null and not public.is_admin() then
      new.role := 'student';
    end if;
  elsif new.role is distinct from old.role then
    if auth.uid() is not null and not public.is_admin() then
      raise exception 'Only an admin can change a profile role';
    end if;
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists protect_profile_role on public.profiles;
create trigger protect_profile_role
  before insert or update on public.profiles
  for each row execute function public.protect_profile_role();

-- Create a profile row automatically when a student signs up via Supabase Auth,
-- so the app never has an authenticated user without a profile.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'full_name', split_part(new.email, '@', 1)),
    'student'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- After signing up once in TestPilot, make yourself admin with:
-- update public.profiles set role = 'admin' where email = 'you@example.com';

-- ---------- Columns the TestPilot app uses (added 2026-12-17) ----------
-- Safe to re-run: the whole file is idempotent, so if you ran an earlier
-- copy, just run this version again in the SQL Editor.
-- Practice and CBT sessions share exam_attempts (with attempt_answers) so
-- both keep their full answer review; kind/title tell them apart, and
-- position preserves the order questions were asked in.
alter table public.exam_attempts add column if not exists kind text not null default 'CBT';
alter table public.exam_attempts add column if not exists title text;
alter table public.attempt_answers add column if not exists position int not null default 0;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'exam_attempts_kind_check') then
    alter table public.exam_attempts
      add constraint exam_attempts_kind_check check (kind in ('CBT','Practice'));
  end if;
end $$;

grant select on public.leaderboard to anon, authenticated;
