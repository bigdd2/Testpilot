# Connecting TestPilot to Supabase

Prepared for destiny on 2026-12-16. TestPilot currently runs frontend-only with
mock data and localStorage. This is the plan to move it to Supabase without
rebuilding the interface.

Start with `SETUP-CHECKLIST.md` — the click-by-click version of this plan.
The schema also auto-creates a student profile on sign-up and blocks students
from promoting themselves to admin (added 2026-12-16, before first run).

## What I need from you (do not paste secrets in chat)

One of these two paths:

### A. You already have a Supabase project
- Project URL, e.g. `https://<project-ref>.supabase.co` — safe to share in chat.
- The **anon / publishable** key — this is designed to be used in the frontend
  and is protected by Row Level Security. I will ask for it through a secure
  entry card, not in plain chat, if we store it as a Muse credential.
- **Never** share the `service_role` key for the frontend. It bypasses RLS.

### B. You don't have a project yet
- Create a free project at supabase.com (choose a region close to your students,
  set a strong database password and keep it in your password manager).
- Then follow path A. I can walk you through each screen.

Optional, only if you want me to create tables / manage the project for you
instead of running SQL yourself:
- A Supabase personal access token, entered through Muse's secure entry card.
  That connects Muse to the Supabase Management API (`api.supabase.com`).
  It is a secret and must never go in chat or in the app.

## Steps once we have the project

1. Run `schema.sql` in Supabase Dashboard -> SQL Editor.
   Creates: profiles, universities, faculties, departments, courses, topics,
   questions, enrollments, bookmarks, practice_sessions, exam_attempts,
   attempt_answers, leaderboard view, RLS policies, admin helper.
2. In Supabase Auth settings, enable Email auth. Decide whether email
   confirmation is required for students.
3. Wire TestPilot's service layer to Supabase:
   - Auth: registration, login, forgot password, session -> `profiles` row.
   - Catalogue: courses/topics/questions read from Supabase, with the current
     20 courses / 129 questions kept as seed/fallback until seeded.
   - Student data: enrollments, bookmarks, practice sessions, exam attempts
     and answers saved per signed-in user instead of only localStorage.
   - Admin: course and question-bank CRUD writes to Supabase (admin role only).
   - Analytics/leaderboard: computed from `exam_attempts` / `leaderboard` view.
   - Keep localStorage as an offline/demo fallback so the app never breaks
     if Supabase is unreachable.
4. Seed the 20 courses and 129 questions, then verify:
   sign up, practise, sit a CBT exam, check the attempt + answers rows,
   bookmark a question, create/edit a question as admin, confirm a non-admin
   cannot write to the question bank.
5. Make your account admin after first sign-up:
   `update public.profiles set role = 'admin' where email = 'you@example.com';`

## Production note on exam integrity

In the prototype, correct answers are in the frontend question data and are
only hidden during CBT. With Supabase, the next hardening step is server-side
grading (Postgres RPC or Edge Function) so `correct_answer` and explanations
are not sent to the browser until after submission. The schema is ready for
that; it is not required to get the first connected version working.
