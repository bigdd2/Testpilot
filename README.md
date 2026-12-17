# TestPilot

University test-drilling platform for Nigerian students: multiple-choice practice, timed CBT, answer review, performance tracking.

Tagline: Prepare Smarter. Practise Harder.

## Contents
- supabase/ — database schema, RPCs, verification, email templates
- imports/ — idempotent question import SQL (600 Human Anatomy questions)

Backend: Supabase project testpilot (PostgreSQL, Auth, RLS, Storage). Frontend currently runs as a Muse Space; standalone deployment pending.

Never commit secret keys, service_role keys, tokens, or passwords. Frontend uses only Project URL + publishable key.

## Standalone frontend (Vercel)
Vite + React + TypeScript app at repo root (`src/`, `index.html`, `vercel.json` SPA rewrite).
Connects directly to Supabase with `@supabase/supabase-js`.

Environment variables (set in Vercel → Project → Settings → Environment Variables):
- `VITE_SUPABASE_URL` = https://lxzivmzdnohjopenexrj.supabase.co
- `VITE_SUPABASE_PUBLISHABLE_KEY` = Supabase publishable (anon) key (safe for frontend, RLS-protected; never the secret/service_role key)

Local: copy `.env.example` to `.env.local`, fill the publishable key, then `npm install && npm run dev`.
Build: `npm run build` (output `dist/`).
