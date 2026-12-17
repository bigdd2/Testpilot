# TestPilot → Supabase: setup checklist

Work top to bottom. Tick each box; nothing here needs the `service_role` key.

## 1. Create the project (skip if you already have one)
- [ ] Go to supabase.com → **New project**
- [ ] Name: `testpilot`
- [ ] Region: closest to your students
- [ ] Database password: generate a strong one and save it in your password manager (you won't need to share it)
- [ ] Wait for the project to finish provisioning

## 2. Get the two values TestPilot needs
In your project dashboard:
- [ ] **Project URL** — Project Settings → API → Project URL (`https://<ref>.supabase.co`). Safe to share with Baxter in chat.
- [ ] **anon / publishable key** — Project Settings → API → Project API keys. This one is designed for the frontend and is protected by Row Level Security.
- [ ] Do **not** copy the `service_role` key anywhere near the app or chat — it bypasses all security.

## 3. Create the tables
- [ ] Dashboard → **SQL Editor** → New query
- [ ] Paste the whole of `schema.sql` → **Run**
- [ ] Confirm no errors. It creates profiles, courses, topics, questions, bookmarks, practice sessions, exam attempts/answers and the leaderboard, turns on Row Level Security, auto-creates a student profile on sign-up, and blocks students from promoting themselves to admin.

## 4. Turn on email sign-in
- [ ] Authentication → Providers → **Email**: enabled
- [ ] Decide: require email confirmation for students, or let them in immediately (faster for a class demo; confirmation is safer for a public launch)

## 5. Hand over to Baxter
- [ ] Send Baxter the Project URL and say whether email confirmation is on
- [ ] Baxter wires TestPilot's auth, courses/questions, bookmarks, practice/CBT results, analytics and admin CRUD to Supabase (keeping localStorage as a demo fallback) and seeds the 20 courses / 129 questions

## 6. Make yourself admin
After your first sign-up inside TestPilot, run in the SQL Editor (with your email):
```sql
update public.profiles set role = 'admin' where email = 'you@example.com';
```

## 7. Verify together
- [ ] Sign up as a student → profile row appears automatically
- [ ] Practise + sit a CBT exam → attempt and answers saved
- [ ] Bookmark a question → saved to your account, not just the browser
- [ ] As admin, create/edit a question → appears for students
- [ ] As a student, confirm you cannot edit the question bank or change your role
