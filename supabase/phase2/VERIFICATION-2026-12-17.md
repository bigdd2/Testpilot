# TestPilot live Supabase verification

Date: 2026-12-17
Project: testpilot (`lxzivmzdnohjopenexrj`)
Mode: read-only. Nothing was seeded, modified, deleted or overwritten.

## Results

1. Connection: Management API read-only query succeeded against the testpilot project. App runtime connection uses the publishable key stored on the user's device and cannot be read back from here. Auth users: 0, profiles: 0, so no TestPilot account exists yet.
2. Tables: all 29 required public tables exist, plus 3 views (student_dashboard_stats, course_performance, leaderboard) and 3 storage buckets (avatars, course-assets, question-imports).
3. Row Level Security: enabled on every public table, 48 policies, no table without a policy. question_answer_keys has a single admin-only policy.
4. Server-side functions deployed: start_practice, check_practice_answer, start_exam, get_attempt_questions, save_attempt_answer, submit_attempt, get_attempt_review, plus is_admin, is_super_admin, has_permission, handle_new_user, protect_profile_role, log_admin_change.
5. Seed readiness: courses 0, topics 0, questions 0, options 0, answer keys 0, exams 0, exam questions 0. Plans 3, academic levels 6, semesters 3 already seeded by schema. The 20 courses, 129 questions and 20 examinations are ready to seed into empty tables.
6. Idempotency: unique seed_key constraints exist on courses, topics, questions and exams. Builder stand-in test seeded twice with 20 courses, 129 questions, 20 exams and zero duplicates. Live idempotency can only be proven by seeding live twice, which was not done in this read-only check.
7. Super-admin security: on_auth_user_created trigger creates profiles as student, protect_profile_role trigger blocks self-promotion, profile policies allow only own-row insert/update, and no super_admin exists yet. Promotion requires SQL/service context or an existing super_admin.

## Remaining before first live seed

1. Publishable key pasted into TestPilot connection panel and connection test passed in the app.
2. Destiny creates a TestPilot account with email and password.
3. That account is promoted to super_admin.
4. Seed runs from the panel, then live counts are verified: 20 courses, 129 questions, 20 examinations.
