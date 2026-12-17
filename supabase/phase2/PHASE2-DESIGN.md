# TestPilot Phase 2 — Backend and Database Development

Status: **design stage only. Nothing in this folder has been run against any
Supabase project.** Do not execute the draft SQL until destiny confirms the
correct Supabase project and its existing tables have been inspected read-only
for collisions. In particular, do not assume `cardioverse` belongs to TestPilot.

Frontend rule for every stage: preserve TestPilot version 2 exactly as the
foundation — no redesign, no colour or navigation changes, no removed pages,
no typography changes, no rebuilt components. Backend work changes the service
layer behind the existing screens.

## Stage 1 inspection findings

Existing TestPilot (Muse Space, live v2):
- React + TypeScript, Tailwind, Lucide, Recharts, internal navigation, CSS
  transitions, light/dark themes, white/deep-navy/soft-blue/emerald palette.
- Pages already present: landing, registration, login, forgot password,
  student dashboard, course library/details, topic selection, practice centre,
  CBT setup/interface, results, answer review, analytics, leaderboard,
  bookmarks, history, profile, settings, admin dashboard, admin course
  management, admin question-bank management, Supabase connection panel.
- Current data: 20 mock courses and 129 mock questions in the frontend;
  demo/mock accounts; bookmarks, results, history, theme and admin edits in
  localStorage. Not yet connected to a live Supabase project.
- Existing Supabase panel/service layer: Project URL + publishable/anon key
  entered on the user's device, connection test, setup SQL, account creation,
  make-me-admin guidance, seeding, local-demo fallback, refusal of
  service_role/secret keys. Keep and extend this; do not replace it.

Existing starter schema (`../schema.sql`) gaps against Phase 2:
- Roles are only student/admin; no super_admin, permissions, or activity log.
- Academic levels and semesters are text fields, not relational entities.
- Profile university/faculty/department/level are text, not enrolments.
- No student preferences, achievements, progress/statistics model.
- Questions store options A–D, `correct_answer` and `explanation` in the same
  publicly readable row — correct answers would leak during CBT.
- No question status/format/university/academic-level/seed key, so seeding
  could duplicate the 20 courses / 129 questions.
- No examination templates or examination-question sets; attempts have no
  status, expiry lock, or server-side grading, and scores/answers are
  client-writable under the starter policies.
- No subscriptions, plans, entitlements, or payment records.
- No Storage buckets or policies.

## Stage 2 target architecture

### Identity and roles
- Supabase Auth (email/password, password reset, persistent sessions).
- `profiles` row auto-created on sign-up, always starting as `student`.
- Roles: `student`, `admin`, `super_admin`. A trigger forces new profiles to
  student and allows role changes only by a super_admin (or the SQL
  Editor/service role, where `auth.uid()` is null). Students can edit their
  own profile fields but never their role, subscription, or scores.
- `role_permissions` records what each role may do; RLS and RPCs enforce it.
  The frontend hiding admin screens is convenience only, never the security.

### Academic structure
`universities -> faculties -> departments`, plus `academic_levels`
(100–600 where applicable) and `semesters`. Courses link to university,
faculty, department, level and semester. Topics belong to courses. This
supports many universities and disciplines without hardcoding names in the app.

### Students
- `profiles`, `student_preferences` (theme, notifications, daily goal),
  `student_enrolments` (university/faculty/department/level/semester),
  `course_enrolments`, `bookmarks`.
- Dashboard and analytics read only the authenticated student's records via
  RLS-protected tables and aggregate views/RPCs. No hardcoded statistics once
  connected; local demo data remains only as the disconnected fallback.

### Question bank (secure by construction)
- `questions`: course, topic, university, academic level, difficulty, status
  (`draft`/`published`/`archived`), format (`mcq_text` now, extensible later),
  visibility (`practice`/`exam`/`both`), `seed_key` unique for idempotent
  seeding, created/updated by and at.
- `question_options`: one row per option, label A–D, text, order.
- `question_answer_keys`: correct option and explanation in a **separate
  table with no student read policy**. Admins manage it; practice feedback,
  CBT grading and post-submission review reach it only through RPCs.
- Admin search/filter by university, course, topic, level, difficulty, status.
- Future CSV/Excel import: private Storage bucket `question-imports`, an
  import job table can be added later; `seed_key`/natural-key uniqueness is
  the deduplication foundation. No import UI in this phase unless requested.

### Practice mode
Existing interface, database-backed: select course/topic/difficulty/quantity,
`start_practice` creates a session, `check_practice_answer` records the
answer and only then returns correct answer + explanation, session results
and progress are saved. Retry-incorrect and bookmarked practice query the
student's own recorded answers/bookmarks.

### CBT examination engine (server-graded)
- `exams` (course, title, instructions, duration, pass mark, status),
  `exam_questions` (ordered question set), `exam_attempts`
  (`in_progress`/`submitted`/`expired`/`abandoned`, started/expires/submitted
  timestamps, score fields), `attempt_answers`.
- `start_exam` RPC creates the attempt and answer placeholders server-side.
- `get_attempt_questions` RPC returns question text and options only — never
  correct answers or explanations — and only for the attempt owner while the
  attempt is active.
- `save_attempt_answer` RPC validates ownership, active status and expiry.
- `submit_attempt` RPC grades against `question_answer_keys`, calculates
  correct/incorrect/unanswered/percentage/pass/time, locks the attempt, and
  is idempotent. Auto-submit on expiry calls the same RPC; the server clock
  (`expires_at`) decides, not the browser timer alone.
- Students have no direct update policy on scores, status, or submitted
  answers, so scores cannot be manipulated from the browser.
- `get_attempt_review` returns correct answers/explanations only after
  submission/expiry.

### Achievements, leaderboard, progress
`achievements`, `student_achievements`, and aggregate views for dashboard
statistics, course performance, study statistics and leaderboard records
(display name, points, average, tests completed — no private answer data).

### Administration
Existing admin dashboard connected to real counts and management screens for
students, universities, faculties, departments, levels, semesters, courses,
topics, questions, examinations, subscriptions and platform statistics.
`admin_activity_logs` records who changed what and when; logs are append-only
for admins. Only admin/super_admin roles pass RLS/RPC checks.

### Subscriptions and payments (architecture only)
`plans` (Free, TestPilot Pro, Institutional), `plan_entitlements`,
`subscriptions` (user or university, status, start/expiry, renewal status,
provider), `payments` (provider `paystack`/`flutterwave`/`manual`, unique
payment reference, amount, currency, status, metadata). No payment gateway
integration in this phase. Payment/subscription writes will be server-only
(webhook Edge Function with the service role); students can read only their
own records, admins can read/manage according to role.

### Storage
- `avatars` (public read, owner write), `course-assets` (public read, admin
  write), `question-imports` (private, admin only). No secret keys in the app.

### Security rules that must hold in testing
1. Student reads/updates only their own profile, preferences, enrolments,
   bookmarks, practice sessions, attempts and payments.
2. Student cannot insert/update/delete courses, topics, questions, options,
   answer keys, exams, plans, or another student's records.
3. Student cannot change their role, score, attempt status, or subscription.
4. No correct answer or explanation is present in any network response during
   an active CBT attempt.
5. Submitted/expired attempts cannot be changed or re-graded to a new score.
6. Only publishable/anon key + Project URL in the frontend; service role only
   in Supabase Edge Functions/server jobs, never in TestPilot code or chat.
7. Seeding the 20 courses / 129 questions twice creates no duplicates.

## Implementation order after project confirmation

1. Confirm the correct Supabase project. If `cardioverse` is a live project
   for something else, use a separate TestPilot project instead.
2. Read-only inventory of existing tables/policies in that project; adapt the
   draft SQL to collisions instead of overwriting anything.
3. Apply the Phase 2 schema as a migration; enable Email Auth; decide email
   confirmation; create the first account and promote it to super_admin in
   the SQL Editor.
4. Extend the existing service layer/panel to the Phase 2 tables and RPCs.
   Preserve every existing page, component, colour, navigation and theme.
5. Seed idempotently; verify counts are exactly 20 courses / 129 questions
   after running seed twice.
6. Connect auth, practice, CBT, dashboard/analytics, bookmarks/history,
   admin management, achievements/leaderboard, subscription records.
7. Security test with separate student and admin accounts, including network
   inspection during CBT and attempted role/score manipulation.
8. Only then consider CSV/Excel import and Paystack/Flutterwave integration.

## Open decision before any database write

Which Supabase project is TestPilot's?
- `cardioverse` (the only project found so far), or
- a different existing project, or
- a new dedicated TestPilot project.

Until that is confirmed: no SQL execution, no table creation, no writes to
any Supabase project.
