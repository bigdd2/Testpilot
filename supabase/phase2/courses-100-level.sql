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
