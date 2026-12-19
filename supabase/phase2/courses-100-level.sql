insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Beginner', 'published',
  (select id from public.academic_levels where code = '100' limit 1)
from (values
  ('course-gst-111','GST 111','Communication in English','100 level General Studies: communication in English. Questions coming soon.'),
  ('course-gst-112','GST 112','Nigerian Peoples and Culture','100 level General Studies: Nigerian peoples and culture. Questions coming soon.'),
  ('course-phy-102','PHY 102','General Physics II','100 level general physics, second semester. Questions coming soon.'),
  ('course-chm-102','CHM 102','General Chemistry II','100 level general chemistry, second semester. Questions coming soon.'),
  ('course-mth-102','MTH 102','Mathematics II','100 level mathematics, second semester. Questions coming soon.'),
  ('course-zoo-101','ZOO 101','Zoology','100 level introductory zoology. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Beginner', 'published',
  (select id from public.academic_levels where code = '100' limit 1)
from (values
  ('course-cos-101','COS 101','Introduction to Computer Science','100 level introduction to computer science. Questions coming soon.'),
  ('course-chm-107','CHM 107','General Chemistry I','100 level general chemistry. Questions coming soon.'),
  ('course-chm-108','CHM 108','General Chemistry II','100 level general chemistry, second semester. Questions coming soon.'),
  ('course-bot-102','BOT 102','Botany II','100 level botany, second semester. Questions coming soon.'),
  ('course-bio-102','BIO 102','Biology II','100 level general biology, second semester. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Beginner', 'published',
  (select id from public.academic_levels where code = '100' limit 1)
from (values
  ('course-cms-110','CMS 110','Introduction to Human Communication','100 level course. Questions coming soon.'),
  ('course-cms-111','CMS 111','Writing for the Mass Media','100 level course. Questions coming soon.'),
  ('course-mcm-112','MCM 112','Foundation of Broadcasting and Film','100 level course. Questions coming soon.'),
  ('course-mcm-113','MCM 113','Principles of Public Relations','100 level course. Questions coming soon.'),
  ('course-mcn-114','MCN 114','Trends in Modern Broadcasting','100 level course (UNIBEN MCN 114). Questions coming soon.'),
  ('course-pol-111','POL 111','Introduction to Political Science','100 level course. Questions coming soon.'),
  ('course-ssa-110','SSA 110','Introduction to Sociology','100 level course. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Beginner', 'published',
  (select id from public.academic_levels where code = '100' limit 1)
from (values
  ('course-mcm-121','MCM 121','Introduction to Advertising','100 level course. Questions coming soon.'),
  ('course-mcm-122','MCM 122','Introduction to News Writing','100 level course. Questions coming soon.'),
  ('course-mcm-123','MCM 123','Introduction to Book Publishing','100 level course. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Beginner', 'published',
  (select id from public.academic_levels where code = '100' limit 1)
from (values
  ('course-mcm-124','MCM 124','African Communication System','100 level course. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;
