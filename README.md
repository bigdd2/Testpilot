# TestPilot

University test-drilling platform for Nigerian students: multiple-choice practice, timed CBT, answer review, performance tracking.

Tagline: Prepare Smarter. Practise Harder.

## Contents
- supabase/ — database schema, RPCs, verification, email templates
- imports/ — idempotent question import SQL (600 Human Anatomy questions)

Backend: Supabase project testpilot (PostgreSQL, Auth, RLS, Storage). Frontend currently runs as a Muse Space; standalone deployment pending.

Never commit secret keys, service_role keys, tokens, or passwords. Frontend uses only Project URL + publishable key.
