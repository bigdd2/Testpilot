alter table public.profiles add column if not exists sex text check (sex in ('Male','Female'));
alter table public.profiles add column if not exists matric_number text;
alter table public.profiles add column if not exists programme text;
