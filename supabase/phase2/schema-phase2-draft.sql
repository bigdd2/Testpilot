-- TestPilot Phase 2 — Supabase schema (prepared 2026-12-17)
-- ================================================================
-- Target project ONLY: testpilot (ref lxzivmzdnohjopenexrj), confirmed by
-- destiny on 2026-12-17 as a separate project. NEVER run this in the
-- cardioverse project. That project was verified empty (0 tables) before
-- this schema was prepared for application, so no starter-schema
-- migration adaptation is needed there.
--
-- Security model:
-- * Frontend uses only Project URL + publishable/anon key.
-- * Correct answers/explanations live in question_answer_keys, which has
--   no student read policy. Practice feedback, CBT grading and review
--   reach it only through the RPCs at the bottom of this file.
-- * Students have no direct write access to scores, attempt status,
--   roles, subscriptions or payments.
-- * Service role key: server/Edge Functions only, never in the frontend.

create extension if not exists pgcrypto;

-- ---------- Academic structure ----------
create table if not exists public.universities (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  short_name text,
  country text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.faculties (
  id uuid primary key default gen_random_uuid(),
  university_id uuid not null references public.universities(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (university_id, name)
);

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  faculty_id uuid not null references public.faculties(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (faculty_id, name)
);

create table if not exists public.academic_levels (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code in ('100','200','300','400','500','600')),
  label text not null,
  sort_order int not null,
  created_at timestamptz not null default now()
);

create table if not exists public.semesters (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code in ('first','second','third')),
  label text not null,
  sort_order int not null,
  created_at timestamptz not null default now()
);

insert into public.academic_levels (code, label, sort_order) values
  ('100','100 Level',1),('200','200 Level',2),('300','300 Level',3),
  ('400','400 Level',4),('500','500 Level',5),('600','600 Level',6)
on conflict (code) do nothing;

insert into public.semesters (code, label, sort_order) values
  ('first','First Semester',1),('second','Second Semester',2),('third','Third Semester',3)
on conflict (code) do nothing;

-- ---------- People, roles, preferences ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text,
  avatar_url text,
  role text not null default 'student'
    check (role in ('student','admin','super_admin')),
  university_id uuid references public.universities(id) on delete set null,
  faculty_id uuid references public.faculties(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  academic_level_id uuid references public.academic_levels(id) on delete set null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.role_permissions (
  role text not null check (role in ('student','admin','super_admin')),
  permission text not null,
  primary key (role, permission)
);

insert into public.role_permissions (role, permission) values
  ('student','practice'),('student','sit_exams'),('student','view_own_results'),
  ('admin','practice'),('admin','sit_exams'),('admin','view_own_results'),
  ('admin','manage_courses'),('admin','manage_questions'),('admin','manage_exams'),
  ('admin','view_students'),('admin','view_platform_stats'),
  ('super_admin','practice'),('super_admin','sit_exams'),('super_admin','view_own_results'),
  ('super_admin','manage_courses'),('super_admin','manage_questions'),
  ('super_admin','manage_exams'),('super_admin','view_students'),
  ('super_admin','manage_students'),('super_admin','manage_roles'),
  ('super_admin','manage_subscriptions'),('super_admin','view_platform_stats')
on conflict do nothing;

create table if not exists public.student_preferences (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  theme text not null default 'system' check (theme in ('light','dark','system')),
  notifications_enabled boolean not null default true,
  daily_question_goal int not null default 20 check (daily_question_goal between 1 and 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.student_enrolments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  university_id uuid not null references public.universities(id) on delete cascade,
  faculty_id uuid references public.faculties(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  academic_level_id uuid references public.academic_levels(id) on delete set null,
  semester_id uuid references public.semesters(id) on delete set null,
  is_primary boolean not null default true,
  created_at timestamptz not null default now(),
  unique (user_id, university_id, department_id, academic_level_id, semester_id)
);

-- ---------- Courses and topics ----------
create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  seed_key text unique,
  university_id uuid references public.universities(id) on delete set null,
  faculty_id uuid references public.faculties(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  academic_level_id uuid references public.academic_levels(id) on delete set null,
  semester_id uuid references public.semesters(id) on delete set null,
  code text not null,
  title text not null,
  description text,
  difficulty text check (difficulty in ('Beginner','Intermediate','Advanced')),
  status text not null default 'published' check (status in ('draft','published','archived')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (university_id, code)
);

create table if not exists public.topics (
  id uuid primary key default gen_random_uuid(),
  seed_key text unique,
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  description text,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (course_id, title)
);

create table if not exists public.course_enrolments (
  user_id uuid not null references public.profiles(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, course_id)
);

-- ---------- Question bank ----------
-- NOTE: no correct_answer / explanation columns here by design.
create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  seed_key text unique,
  university_id uuid references public.universities(id) on delete set null,
  course_id uuid not null references public.courses(id) on delete cascade,
  topic_id uuid references public.topics(id) on delete set null,
  academic_level_id uuid references public.academic_levels(id) on delete set null,
  format text not null default 'mcq_text' check (format in ('mcq_text')),
  visibility text not null default 'both' check (visibility in ('practice','exam','both')),
  difficulty text not null default 'Intermediate'
    check (difficulty in ('Beginner','Intermediate','Advanced')),
  status text not null default 'published' check (status in ('draft','published','archived')),
  question_text text not null,
  created_by uuid references public.profiles(id) on delete set null,
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.question_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  label text not null check (label in ('A','B','C','D')),
  option_text text not null,
  sort_order int not null,
  unique (question_id, label)
);

-- Private: admins only via RLS; students reach this only through RPCs.
create table if not exists public.question_answer_keys (
  question_id uuid primary key references public.questions(id) on delete cascade,
  correct_option_id uuid not null references public.question_options(id) on delete cascade,
  correct_label text not null check (correct_label in ('A','B','C','D')),
  explanation text,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

-- ---------- Practice ----------
create table if not exists public.practice_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  course_id uuid references public.courses(id) on delete set null,
  topic_id uuid references public.topics(id) on delete set null,
  mode text not null default 'topic'
    check (mode in ('topic','random','difficult','incorrect','custom','bookmarked')),
  difficulty text check (difficulty in ('Beginner','Intermediate','Advanced')),
  total_questions int not null default 0,
  correct_count int not null default 0,
  started_at timestamptz not null default now(),
  completed_at timestamptz
);

create table if not exists public.practice_answers (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.practice_sessions(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  selected_option_id uuid references public.question_options(id) on delete set null,
  selected_label text check (selected_label in ('A','B','C','D')),
  is_correct boolean,
  position int not null default 0,
  answered_at timestamptz,
  unique (session_id, question_id)
);

-- ---------- CBT examinations ----------
create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  seed_key text unique,
  university_id uuid references public.universities(id) on delete set null,
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  instructions text,
  duration_minutes int not null check (duration_minutes between 1 and 600),
  pass_percentage numeric(5,2) not null default 50 check (pass_percentage between 0 and 100),
  status text not null default 'published' check (status in ('draft','published','archived')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.exam_questions (
  exam_id uuid not null references public.exams(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  position int not null,
  points numeric(6,2) not null default 1 check (points > 0),
  primary key (exam_id, question_id),
  unique (exam_id, position)
);

create table if not exists public.exam_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  exam_id uuid references public.exams(id) on delete set null,
  course_id uuid references public.courses(id) on delete set null,
  title text,
  status text not null default 'in_progress'
    check (status in ('in_progress','submitted','expired','abandoned')),
  total_questions int not null default 0,
  correct_count int not null default 0,
  incorrect_count int not null default 0,
  unanswered_count int not null default 0,
  score numeric(8,2) not null default 0,
  max_score numeric(8,2) not null default 0,
  percentage numeric(5,2) not null default 0,
  passed boolean not null default false,
  time_spent_seconds int not null default 0,
  started_at timestamptz not null default now(),
  expires_at timestamptz,
  submitted_at timestamptz
);

create table if not exists public.attempt_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.exam_attempts(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  selected_option_id uuid references public.question_options(id) on delete set null,
  selected_label text check (selected_label in ('A','B','C','D')),
  is_correct boolean,
  marked_for_review boolean not null default false,
  position int not null default 0,
  answered_at timestamptz,
  unique (attempt_id, question_id)
);

-- ---------- Student features ----------
create table if not exists public.bookmarks (
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, question_id)
);

create table if not exists public.achievements (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  description text,
  icon text,
  points int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.student_achievements (
  user_id uuid not null references public.profiles(id) on delete cascade,
  achievement_id uuid not null references public.achievements(id) on delete cascade,
  earned_at timestamptz not null default now(),
  primary key (user_id, achievement_id)
);

-- ---------- Administration ----------
create table if not exists public.admin_activity_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- ---------- Subscriptions and payments (architecture only) ----------
create table if not exists public.plans (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code in ('free','pro','institutional')),
  name text not null,
  description text,
  price_amount numeric(12,2) not null default 0,
  currency text not null default 'NGN',
  billing_period text check (billing_period in ('monthly','yearly','one_time')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.plan_entitlements (
  plan_id uuid not null references public.plans(id) on delete cascade,
  entitlement text not null,
  limit_value int,
  primary key (plan_id, entitlement)
);

insert into public.plans (code, name, description) values
  ('free','Free','Core practice and CBT access'),
  ('pro','TestPilot Pro','Expanded question bank, analytics and exam access'),
  ('institutional','Institutional','University/department plans and admin seats')
on conflict (code) do nothing;

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete cascade,
  university_id uuid references public.universities(id) on delete cascade,
  plan_id uuid not null references public.plans(id) on delete restrict,
  status text not null default 'active'
    check (status in ('trialing','active','past_due','cancelled','expired')),
  provider text check (provider in ('paystack','flutterwave','manual')),
  provider_subscription_id text,
  seats int check (seats is null or seats > 0),
  current_period_start timestamptz,
  current_period_end timestamptz,
  expires_at timestamptz,
  renewal_status text not null default 'manual'
    check (renewal_status in ('auto','manual','cancelled','not_applicable')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (user_id is not null or university_id is not null)
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  subscription_id uuid references public.subscriptions(id) on delete set null,
  user_id uuid references public.profiles(id) on delete set null,
  university_id uuid references public.universities(id) on delete set null,
  provider text not null check (provider in ('paystack','flutterwave','manual')),
  payment_reference text not null unique,
  amount numeric(12,2) not null check (amount >= 0),
  currency text not null default 'NGN',
  status text not null default 'pending'
    check (status in ('pending','successful','failed','refunded')),
  paid_at timestamptz,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- Indexes ----------
create index if not exists idx_courses_university on public.courses(university_id);
create index if not exists idx_courses_department on public.courses(department_id);
create index if not exists idx_topics_course on public.topics(course_id);
create index if not exists idx_questions_course on public.questions(course_id, status);
create index if not exists idx_questions_topic on public.questions(topic_id);
create index if not exists idx_questions_level on public.questions(academic_level_id);
create index if not exists idx_options_question on public.question_options(question_id, sort_order);
create index if not exists idx_practice_user on public.practice_sessions(user_id, started_at desc);
create index if not exists idx_attempts_user on public.exam_attempts(user_id, submitted_at desc);
create index if not exists idx_attempts_exam on public.exam_attempts(exam_id);
create index if not exists idx_bookmarks_user on public.bookmarks(user_id);
create index if not exists idx_subscriptions_user on public.subscriptions(user_id, status);
create index if not exists idx_payments_user on public.payments(user_id, created_at desc);
create index if not exists idx_admin_logs_actor on public.admin_activity_logs(actor_id, created_at desc);

-- ---------- Helper functions ----------
create or replace function public.is_admin()
returns boolean language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles
                 where id = auth.uid() and role in ('admin','super_admin') and is_active);
$$;

create or replace function public.is_super_admin()
returns boolean language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles
                 where id = auth.uid() and role = 'super_admin' and is_active);
$$;

create or replace function public.has_permission(p_permission text)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles p
    join public.role_permissions rp on rp.role = p.role
    where p.id = auth.uid() and p.is_active and rp.permission = p_permission
  );
$$;

-- Students can never promote themselves. Only a super_admin, or the SQL
-- Editor / service role (auth.uid() is null), may change a role.
create or replace function public.protect_profile_role()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    if auth.uid() is not null and not public.is_super_admin() then
      new.role := 'student';
    end if;
  elsif new.role is distinct from old.role then
    if auth.uid() is not null and not public.is_super_admin() then
      raise exception 'Only a super admin can change a profile role';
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

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (new.id, new.email,
          coalesce(new.raw_user_meta_data ->> 'full_name', split_part(new.email, '@', 1)),
          'student')
  on conflict (id) do nothing;
  insert into public.student_preferences (user_id) values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.log_admin_change()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and public.is_admin() then
    insert into public.admin_activity_logs (actor_id, action, entity_type, entity_id)
    values (auth.uid(), lower(tg_op), tg_table_name,
            coalesce((case when tg_op = 'DELETE' then old.id else new.id end)::text, ''));
  end if;
  return coalesce(new, old);
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['courses','topics','questions','exams','universities',
                           'faculties','departments','plans','subscriptions']
  loop
    execute format('drop trigger if exists log_admin_change on public.%I', t);
    execute format('create trigger log_admin_change after insert or update or delete on public.%I
                    for each row execute function public.log_admin_change()', t);
  end loop;
end $$;

-- ---------- Row Level Security ----------
do $$
declare t text;
begin
  foreach t in array array[
    'universities','faculties','departments','academic_levels','semesters',
    'profiles','role_permissions','student_preferences','student_enrolments',
    'courses','topics','course_enrolments','questions','question_options',
    'question_answer_keys','practice_sessions','practice_answers','exams',
    'exam_questions','exam_attempts','attempt_answers','bookmarks',
    'achievements','student_achievements','admin_activity_logs','plans',
    'plan_entitlements','subscriptions','payments']
  loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Catalogue: public read, admin write.
do $$
declare t text;
begin
  foreach t in array array['universities','faculties','departments',
                           'academic_levels','semesters','topics','achievements']
  loop
    execute format('drop policy if exists "%s read" on public.%I', t, t);
    execute format('create policy "%s read" on public.%I for select using (true)', t, t);
    execute format('drop policy if exists "%s admin write" on public.%I', t, t);
    execute format('create policy "%s admin write" on public.%I for all
                    using (public.is_admin()) with check (public.is_admin())', t, t);
  end loop;
end $$;

drop policy if exists "courses read" on public.courses;
create policy "courses read" on public.courses for select
  using (status = 'published' or public.is_admin());
drop policy if exists "courses admin write" on public.courses;
create policy "courses admin write" on public.courses for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "exams read" on public.exams;
create policy "exams read" on public.exams for select
  using (status = 'published' or public.is_admin());
drop policy if exists "exams admin write" on public.exams;
create policy "exams admin write" on public.exams for all
  using (public.is_admin()) with check (public.is_admin());

-- Practice-visible questions/options are readable; exam-only questions and
-- all answer keys are not. CBT delivery goes through get_attempt_questions().
drop policy if exists "questions read" on public.questions;
create policy "questions read" on public.questions for select
  using (public.is_admin()
         or (status = 'published' and visibility in ('practice','both')));
drop policy if exists "questions admin write" on public.questions;
create policy "questions admin write" on public.questions for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "options read" on public.question_options;
create policy "options read" on public.question_options for select
  using (public.is_admin() or exists (
    select 1 from public.questions q
    where q.id = question_id and q.status = 'published'
      and q.visibility in ('practice','both')));
drop policy if exists "options admin write" on public.question_options;
create policy "options admin write" on public.question_options for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "answer keys admin only" on public.question_answer_keys;
create policy "answer keys admin only" on public.question_answer_keys for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "exam questions admin only" on public.exam_questions;
create policy "exam questions admin only" on public.exam_questions for all
  using (public.is_admin()) with check (public.is_admin());

-- Profiles and student-owned data.
drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select
  using (id = auth.uid() or public.is_admin());
drop policy if exists "profiles insert own" on public.profiles;
create policy "profiles insert own" on public.profiles for insert
  with check (id = auth.uid());
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles for update
  using (id = auth.uid() or public.is_super_admin())
  with check (id = auth.uid() or public.is_super_admin());

drop policy if exists "preferences own" on public.student_preferences;
create policy "preferences own" on public.student_preferences for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "student enrolments own" on public.student_enrolments;
create policy "student enrolments own" on public.student_enrolments for all
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());
drop policy if exists "course enrolments own" on public.course_enrolments;
create policy "course enrolments own" on public.course_enrolments for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "bookmarks own" on public.bookmarks;
create policy "bookmarks own" on public.bookmarks for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Practice/exam records: students read their own; writes go through RPCs
-- so scores, correctness and status cannot be forged from the browser.
drop policy if exists "practice sessions read own" on public.practice_sessions;
create policy "practice sessions read own" on public.practice_sessions for select
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists "practice answers read own" on public.practice_answers;
create policy "practice answers read own" on public.practice_answers for select
  using (public.is_admin() or exists (
    select 1 from public.practice_sessions s
    where s.id = session_id and s.user_id = auth.uid()));
drop policy if exists "attempts read own" on public.exam_attempts;
create policy "attempts read own" on public.exam_attempts for select
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists "attempt answers read own" on public.attempt_answers;
create policy "attempt answers read own" on public.attempt_answers for select
  using (public.is_admin() or exists (
    select 1 from public.exam_attempts a
    where a.id = attempt_id and a.user_id = auth.uid()));

drop policy if exists "student achievements read" on public.student_achievements;
create policy "student achievements read" on public.student_achievements for select
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists "student achievements admin write" on public.student_achievements;
create policy "student achievements admin write" on public.student_achievements for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "role permissions read" on public.role_permissions;
create policy "role permissions read" on public.role_permissions for select
  using (auth.uid() is not null);
drop policy if exists "role permissions super write" on public.role_permissions;
create policy "role permissions super write" on public.role_permissions for all
  using (public.is_super_admin()) with check (public.is_super_admin());

drop policy if exists "admin logs read" on public.admin_activity_logs;
create policy "admin logs read" on public.admin_activity_logs for select
  using (public.is_admin());

-- Plans are public; subscriptions/payments are private and server-written.
drop policy if exists "plans read" on public.plans;
create policy "plans read" on public.plans for select using (is_active or public.is_admin());
drop policy if exists "plans admin write" on public.plans;
create policy "plans admin write" on public.plans for all
  using (public.is_admin()) with check (public.is_admin());
drop policy if exists "entitlements read" on public.plan_entitlements;
create policy "entitlements read" on public.plan_entitlements for select using (true);
drop policy if exists "entitlements admin write" on public.plan_entitlements;
create policy "entitlements admin write" on public.plan_entitlements for all
  using (public.is_admin()) with check (public.is_admin());
drop policy if exists "subscriptions read own" on public.subscriptions;
create policy "subscriptions read own" on public.subscriptions for select
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists "subscriptions super write" on public.subscriptions;
create policy "subscriptions super write" on public.subscriptions for all
  using (public.is_super_admin()) with check (public.is_super_admin());
drop policy if exists "payments read own" on public.payments;
create policy "payments read own" on public.payments for select
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists "payments super write" on public.payments;
create policy "payments super write" on public.payments for all
  using (public.is_super_admin()) with check (public.is_super_admin());

-- ---------- Practice RPCs ----------
create or replace function public.start_practice(
  p_course_id uuid, p_topic_id uuid, p_difficulty text,
  p_mode text, p_quantity int)
returns table (session_id uuid, question_id uuid, "position" int,
               question_text text, options jsonb)
language plpgsql security definer set search_path = public as $$
declare v_session uuid; v_count int;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  insert into public.practice_sessions (user_id, course_id, topic_id, mode, difficulty)
  values (auth.uid(), p_course_id, p_topic_id, coalesce(p_mode,'topic'), p_difficulty)
  returning id into v_session;

  insert into public.practice_answers (session_id, question_id, position)
  select v_session, q.id, row_number() over (order by random()) - 1
  from public.questions q
  where q.status = 'published' and q.visibility in ('practice','both')
    and (p_course_id is null or q.course_id = p_course_id)
    and (p_topic_id is null or q.topic_id = p_topic_id)
    and (p_difficulty is null or q.difficulty = p_difficulty)
    and (coalesce(p_mode,'topic') <> 'bookmarked' or exists (
           select 1 from public.bookmarks b
           where b.user_id = auth.uid() and b.question_id = q.id))
    and (coalesce(p_mode,'topic') <> 'incorrect' or exists (
           select 1 from public.practice_answers pa
           join public.practice_sessions ps on ps.id = pa.session_id
           where ps.user_id = auth.uid() and pa.question_id = q.id
             and pa.is_correct = false))
  order by random()
  limit greatest(1, least(coalesce(p_quantity, 10), 200));

  select count(*) into v_count from public.practice_answers pa where pa.session_id = v_session;
  update public.practice_sessions set total_questions = v_count where id = v_session;

  return query
  select v_session, q.id, pa.position, q.question_text,
         (select jsonb_agg(jsonb_build_object('label', o.label, 'text', o.option_text)
                           order by o.sort_order)
          from public.question_options o where o.question_id = q.id)
  from public.practice_answers pa
  join public.questions q on q.id = pa.question_id
  where pa.session_id = v_session
  order by pa.position;
end;
$$;

create or replace function public.check_practice_answer(
  p_session_id uuid, p_question_id uuid, p_selected_label text)
returns table (is_correct boolean, correct_label text, explanation text)
language plpgsql security definer set search_path = public as $$
declare v_answer public.practice_answers; v_key public.question_answer_keys;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  select pa.* into v_answer from public.practice_answers pa
  join public.practice_sessions ps on ps.id = pa.session_id
  where pa.session_id = p_session_id and pa.question_id = p_question_id
    and ps.user_id = auth.uid();
  if not found then raise exception 'Practice question not found'; end if;
  select * into v_key from public.question_answer_keys where question_id = p_question_id;
  if not found then raise exception 'Answer key missing'; end if;

  if v_answer.answered_at is null then
    update public.practice_answers
    set selected_label = p_selected_label,
        selected_option_id = (select id from public.question_options
                              where question_id = p_question_id and label = p_selected_label),
        is_correct = (p_selected_label = v_key.correct_label),
        answered_at = now()
    where id = v_answer.id;
    update public.practice_sessions ps
    set correct_count = (select count(*) from public.practice_answers pa
                         where pa.session_id = p_session_id and pa.is_correct),
        completed_at = case when not exists (
          select 1 from public.practice_answers
          where session_id = p_session_id and answered_at is null)
          then now() else ps.completed_at end
    where ps.id = p_session_id;
  end if;

  return query select (p_selected_label = v_key.correct_label),
                      v_key.correct_label, v_key.explanation;
end;
$$;

-- ---------- CBT RPCs: secure delivery and server-side grading ----------
create or replace function public.start_exam(p_exam_id uuid)
returns table (attempt_id uuid, expires_at timestamptz, total_questions int)
language plpgsql security definer set search_path = public as $$
declare v_exam public.exams; v_attempt uuid; v_total int;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  select * into v_exam from public.exams where id = p_exam_id and status = 'published';
  if not found then raise exception 'Examination not available'; end if;
  select count(*) into v_total from public.exam_questions where exam_id = p_exam_id;
  if v_total = 0 then raise exception 'Examination has no questions'; end if;

  insert into public.exam_attempts
    (user_id, exam_id, course_id, title, total_questions, max_score, expires_at)
  values (auth.uid(), v_exam.id, v_exam.course_id, v_exam.title, v_total,
          (select coalesce(sum(points),0) from public.exam_questions where exam_id = p_exam_id),
          now() + make_interval(mins => v_exam.duration_minutes))
  returning id into v_attempt;

  insert into public.attempt_answers (attempt_id, question_id, position)
  select v_attempt, eq.question_id, eq.position
  from public.exam_questions eq where eq.exam_id = p_exam_id;

  return query select v_attempt,
    (select a.expires_at from public.exam_attempts a where a.id = v_attempt), v_total;
end;
$$;

-- Returns question text and options ONLY. No correct answers, no explanations.
create or replace function public.get_attempt_questions(p_attempt_id uuid)
returns table ("position" int, question_id uuid, question_text text,
               options jsonb, selected_label text, marked_for_review boolean)
language plpgsql security definer set search_path = public as $$
declare v_attempt public.exam_attempts;
begin
  select * into v_attempt from public.exam_attempts
  where id = p_attempt_id and user_id = auth.uid();
  if not found then raise exception 'Attempt not found'; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'Attempt already submitted'; end if;
  if v_attempt.expires_at is not null and now() > v_attempt.expires_at then
    raise exception 'Attempt expired';
  end if;
  return query
  select aa.position, q.id, q.question_text,
         (select jsonb_agg(jsonb_build_object('label', o.label, 'text', o.option_text)
                           order by o.sort_order)
          from public.question_options o where o.question_id = q.id),
         aa.selected_label, aa.marked_for_review
  from public.attempt_answers aa
  join public.questions q on q.id = aa.question_id
  where aa.attempt_id = p_attempt_id
  order by aa.position;
end;
$$;

create or replace function public.save_attempt_answer(
  p_attempt_id uuid, p_question_id uuid,
  p_selected_label text, p_marked_for_review boolean)
returns boolean language plpgsql security definer set search_path = public as $$
declare v_attempt public.exam_attempts;
begin
  select * into v_attempt from public.exam_attempts
  where id = p_attempt_id and user_id = auth.uid();
  if not found then raise exception 'Attempt not found'; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'Attempt already submitted'; end if;
  if v_attempt.expires_at is not null and now() > v_attempt.expires_at then
    raise exception 'Attempt expired';
  end if;
  update public.attempt_answers
  set selected_label = p_selected_label,
      selected_option_id = (select id from public.question_options
                            where question_id = p_question_id and label = p_selected_label),
      marked_for_review = coalesce(p_marked_for_review, marked_for_review),
      answered_at = case when p_selected_label is null then null else now() end
  where attempt_id = p_attempt_id and question_id = p_question_id;
  if not found then raise exception 'Question is not part of this attempt'; end if;
  return true;
end;
$$;

-- Grades server-side, locks the attempt, and is idempotent: calling it again
-- after submission/expiry returns the stored result unchanged.
create or replace function public.submit_attempt(p_attempt_id uuid)
returns public.exam_attempts
language plpgsql security definer set search_path = public as $$
declare v_attempt public.exam_attempts; v_exam public.exams;
begin
  select * into v_attempt from public.exam_attempts
  where id = p_attempt_id and user_id = auth.uid() for update;
  if not found then raise exception 'Attempt not found'; end if;
  if v_attempt.status in ('submitted','expired') then return v_attempt; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'Attempt is not active'; end if;
  select * into v_exam from public.exams where id = v_attempt.exam_id;

  update public.attempt_answers aa
  set is_correct = (aa.selected_label is not null
                    and aa.selected_label = k.correct_label)
  from public.question_answer_keys k
  where k.question_id = aa.question_id and aa.attempt_id = p_attempt_id;

  update public.exam_attempts a set
    correct_count = (select count(*) from public.attempt_answers
                     where attempt_id = p_attempt_id and is_correct),
    incorrect_count = (select count(*) from public.attempt_answers
                       where attempt_id = p_attempt_id
                         and selected_label is not null and not is_correct),
    unanswered_count = (select count(*) from public.attempt_answers
                        where attempt_id = p_attempt_id and selected_label is null),
    score = case when a.exam_id is null then
              (select count(*) from public.attempt_answers
               where attempt_id = p_attempt_id and is_correct)
            else (select coalesce(sum(eq.points),0)
             from public.attempt_answers aa
             join public.exam_questions eq
               on eq.exam_id = a.exam_id and eq.question_id = aa.question_id
             where aa.attempt_id = p_attempt_id and aa.is_correct) end,
    submitted_at = now(),
    time_spent_seconds = greatest(0, extract(epoch from (now() - a.started_at))::int),
    status = case when a.expires_at is not null and now() > a.expires_at
                  then 'expired' else 'submitted' end
  where a.id = p_attempt_id
  returning * into v_attempt;

  update public.exam_attempts set
    percentage = case when max_score > 0 then round(score / max_score * 100, 2) else 0 end
  where id = p_attempt_id returning * into v_attempt;

  update public.exam_attempts set
    passed = percentage >= coalesce(v_exam.pass_percentage, 50)
  where id = p_attempt_id returning * into v_attempt;

  return v_attempt;
end;
$$;

-- Correct answers and explanations are revealed only after submission/expiry.
create or replace function public.get_attempt_review(p_attempt_id uuid)
returns table ("position" int, question_id uuid, question_text text, options jsonb,
               selected_label text, correct_label text, explanation text,
               is_correct boolean)
language plpgsql security definer set search_path = public as $$
declare v_attempt public.exam_attempts;
begin
  select * into v_attempt from public.exam_attempts
  where id = p_attempt_id and user_id = auth.uid();
  if not found then raise exception 'Attempt not found'; end if;
  if v_attempt.status not in ('submitted','expired') then
    raise exception 'Review is available after submission';
  end if;
  return query
  select aa.position, q.id, q.question_text,
         (select jsonb_agg(jsonb_build_object('label', o.label, 'text', o.option_text)
                           order by o.sort_order)
          from public.question_options o where o.question_id = q.id),
         aa.selected_label, k.correct_label, k.explanation, aa.is_correct
  from public.attempt_answers aa
  join public.questions q on q.id = aa.question_id
  join public.question_answer_keys k on k.question_id = q.id
  where aa.attempt_id = p_attempt_id
  order by aa.position;
end;
$$;

revoke execute on function public.start_practice(uuid,uuid,text,text,int) from public;
revoke execute on function public.check_practice_answer(uuid,uuid,text) from public;
revoke execute on function public.start_exam(uuid) from public;
revoke execute on function public.get_attempt_questions(uuid) from public;
revoke execute on function public.save_attempt_answer(uuid,uuid,text,boolean) from public;
revoke execute on function public.submit_attempt(uuid) from public;
revoke execute on function public.get_attempt_review(uuid) from public;
grant execute on function public.start_practice(uuid,uuid,text,text,int) to authenticated;
grant execute on function public.check_practice_answer(uuid,uuid,text) to authenticated;
grant execute on function public.start_exam(uuid) to authenticated;
grant execute on function public.get_attempt_questions(uuid) to authenticated;
grant execute on function public.save_attempt_answer(uuid,uuid,text,boolean) to authenticated;
grant execute on function public.submit_attempt(uuid) to authenticated;
grant execute on function public.get_attempt_review(uuid) to authenticated;

-- ---------- Analytics views ----------
create or replace view public.student_dashboard_stats
with (security_invoker = true) as
select p.id as user_id,
  (select count(*) from public.practice_answers pa
   join public.practice_sessions ps on ps.id = pa.session_id
   where ps.user_id = p.id and pa.answered_at is not null)
  + (select count(*) from public.attempt_answers aa
     join public.exam_attempts a on a.id = aa.attempt_id
     where a.user_id = p.id and aa.selected_label is not null
       and a.status in ('submitted','expired')) as total_questions_attempted,
  (select count(*) from public.practice_sessions
   where user_id = p.id and completed_at is not null) as practice_sessions_completed,
  (select count(*) from public.exam_attempts
   where user_id = p.id and status in ('submitted','expired')) as cbt_examinations_completed,
  (select coalesce(round(avg(percentage),2),0) from public.exam_attempts
   where user_id = p.id and status in ('submitted','expired')) as average_percentage,
  (select count(*) from public.bookmarks where user_id = p.id) as bookmarked_questions
from public.profiles p;

create or replace view public.course_performance
with (security_invoker = true) as
select a.user_id, a.course_id, c.code as course_code, c.title as course_title,
  count(*) as attempts,
  round(avg(a.percentage),2) as average_percentage,
  max(a.submitted_at) as last_attempt_at
from public.exam_attempts a
join public.courses c on c.id = a.course_id
where a.status in ('submitted','expired')
group by a.user_id, a.course_id, c.code, c.title;

-- Leaderboard exposes display name and aggregates only: no email, no answers.
create or replace view public.leaderboard as
select p.id as user_id,
  coalesce(p.full_name, split_part(p.email,'@',1)) as display_name,
  count(a.id) filter (where a.status in ('submitted','expired')) as tests_completed,
  coalesce(round(avg(a.percentage) filter
    (where a.status in ('submitted','expired')),2),0) as average_percentage,
  coalesce(sum(a.correct_count) filter
    (where a.status in ('submitted','expired')),0) * 10
  + coalesce((select sum(ac.points) from public.student_achievements sa
              join public.achievements ac on ac.id = sa.achievement_id
              where sa.user_id = p.id),0) as points
from public.profiles p
left join public.exam_attempts a on a.user_id = p.id
group by p.id, p.full_name, p.email;

grant select on public.leaderboard to anon, authenticated;
grant select on public.student_dashboard_stats to authenticated;
grant select on public.course_performance to authenticated;

-- ---------- Data API grants ----------
-- Since 2026-10-30 Supabase no longer auto-grants new public tables to
-- anon/authenticated/service_role, so without these explicit grants the
-- Data API (PostgREST) cannot see the tables at all, regardless of RLS.
-- Grants only open the door; the RLS policies above still decide which
-- rows each role can read or write. Practice/exam record tables are
-- select-only for students because writes go through the RPCs.
grant select on public.universities, public.faculties, public.departments,
  public.academic_levels, public.semesters, public.topics,
  public.achievements, public.courses, public.exams, public.questions,
  public.question_options, public.plans, public.plan_entitlements
  to anon;
grant select, insert, update, delete on public.universities,
  public.faculties, public.departments, public.academic_levels,
  public.semesters, public.topics, public.achievements, public.courses,
  public.exams, public.questions, public.question_options,
  public.question_answer_keys, public.exam_questions, public.plans,
  public.plan_entitlements, public.role_permissions,
  public.student_preferences, public.student_enrolments,
  public.course_enrolments, public.bookmarks, public.student_achievements,
  public.subscriptions, public.payments
  to authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.practice_sessions, public.practice_answers,
  public.exam_attempts, public.attempt_answers, public.admin_activity_logs
  to authenticated;
grant select, insert, update, delete on all tables in schema public
  to service_role;
grant execute on function public.is_admin(), public.is_super_admin(),
  public.has_permission(text) to anon, authenticated;

-- ---------- Storage buckets ----------
insert into storage.buckets (id, name, public) values
  ('avatars','avatars',true),
  ('course-assets','course-assets',true),
  ('question-imports','question-imports',false)
on conflict (id) do nothing;

drop policy if exists "avatars public read" on storage.objects;
create policy "avatars public read" on storage.objects for select
  using (bucket_id = 'avatars');
drop policy if exists "avatars owner write" on storage.objects;
create policy "avatars owner write" on storage.objects for all
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars'
              and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "course assets public read" on storage.objects;
create policy "course assets public read" on storage.objects for select
  using (bucket_id = 'course-assets');
drop policy if exists "course assets admin write" on storage.objects;
create policy "course assets admin write" on storage.objects for all
  using (bucket_id = 'course-assets' and public.is_admin())
  with check (bucket_id = 'course-assets' and public.is_admin());
drop policy if exists "question imports admin only" on storage.objects;
create policy "question imports admin only" on storage.objects for all
  using (bucket_id = 'question-imports' and public.is_admin())
  with check (bucket_id = 'question-imports' and public.is_admin());

-- After signing up once in TestPilot, make yourself super admin with:
-- update public.profiles set role = 'super_admin' where email = 'you@example.com';
-- Seeding note: insert courses/questions with stable seed_key values and
-- "on conflict (seed_key) do nothing" so the 20 courses / 129 questions
-- are never duplicated when seed runs more than once.
