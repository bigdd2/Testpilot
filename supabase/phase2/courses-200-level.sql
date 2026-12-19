insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-ana-203','ANA 203','Histology','200 level core course, 2 units. Questions coming soon.'),
  ('course-ana-214','ANA 214','Anatomy Practical I','200 level core course, 1 unit. Questions coming soon.'),
  ('course-ant-215','ANT 215','Anatomy Practical II','200 level core course, 1 unit. Questions coming soon.'),
  ('course-ent-211','ENT 211','Entrepreneurship and Innovation','200 level core course, 2 units. Questions coming soon.'),
  ('course-gst-212','GST 212','Philosophy, Logic and Human Existence','200 level core course, 1 unit. Questions coming soon.'),
  ('course-phy-201','PHY 201','Electro-physics I','200 level core course, 2 units. Questions coming soon.'),
  ('course-pio-201','PIO 201','Introductory Physiology and Blood','200 level core course, 2 units. Questions coming soon.'),
  ('course-pio-214','PIO 214','Introduction to Cardiovascular & Respiratory Physiology','200 level core course, 3 units. Questions coming soon.'),
  ('course-psy-211','PSY 211','Developmental Psychology','200 level core course, 2 units. Questions coming soon.'),
  ('course-sta-211','STA 211','Statistics','200 level statistics. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-ana-204','ANA 204','Anatomy of Thorax, Abdomen, Pelvis & Perineum','200 level core course, 3 units. Questions coming soon.'),
  ('course-mbc-202','MBC 202','General Biochemistry II','200 level core course, 2 units. Questions coming soon.'),
  ('course-mbc-221','MBC 221','Metabolism of Carbohydrate, Proteins and Lipids','200 level core course, 3 units. Questions coming soon.'),
  ('course-mbc-224','MBC 224','General Biochemistry Practicals II','200 level core course, 1 unit. Questions coming soon.'),
  ('course-phy-202','PHY 202','Electro-physics II','200 level core course, 2 units. Questions coming soon.'),
  ('course-pio-212','PIO 212','Renal & Body Fluids Physiology','200 level core course, 2 units. Questions coming soon.'),
  ('course-pio-216','PIO 216','Gastrointestinal Physiology','200 level core course, 2 units. Questions coming soon.'),
  ('course-pio-218','PIO 218','Practical Physiology','200 level core course, 1 unit. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-che-211','CHE 211','Introduction to Chemical Engineering','200 level course, 2 units. Questions coming soon.'),
  ('course-cve-211','CVE 211','Strength of Materials','200 level course, 3 units. Questions coming soon.'),
  ('course-ecp-281','ECP 281','Engineering Computer Programming','200 level course, 2 units. Questions coming soon.'),
  ('course-eee-211','EEE 211','Electrical Engineering I','200 level course, 3 units. Questions coming soon.'),
  ('course-ema-281','EMA 281','Engineering Mathematics I','200 level course, 2 units. Questions coming soon.'),
  ('course-ens-211','ENS 211','Engineering in Society','200 level course, 2 units. Questions coming soon.'),
  ('course-mee-211','MEE 211','Engineering Mechanics I','200 level course, 3 units. Questions coming soon.'),
  ('course-mee-221','MEE 221','Engineering Drawing I','200 level course, 3 units. Questions coming soon.'),
  ('course-pre-211','PRE 211','Manufacturing Technology I','200 level course, 2 units. Questions coming soon.'),
  ('course-ela-201','ELA 201','Basic Engineering Laboratory and Workshop Practice I','200 level course, 2 units. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-age-202','AGE 202','Agricultural Engineering Concept','200 level course, 2 units. Questions coming soon.'),
  ('course-che-222','CHE 222','Material Science','200 level course, 3 units. Questions coming soon.'),
  ('course-eee-212','EEE 212','Electrical Engineering II','200 level course, 3 units. Questions coming soon.'),
  ('course-ema-282','EMA 282','Engineering Mathematics II','200 level course, 4 units. Questions coming soon.'),
  ('course-mee-212','MEE 212','Engineering Mechanics II','200 level course, 3 units. Questions coming soon.'),
  ('course-mee-222','MEE 222','Engineering Drawing II','200 level course, 2 units. Questions coming soon.'),
  ('course-pre-212','PRE 212','Manufacturing Technology II','200 level course, 2 units. Questions coming soon.'),
  ('course-ela-202','ELA 202','Laboratory/Workshop Practice II','200 level course, 2 units. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-cms-200','CMS 200','History of the Nigerian Mass Media','200 level first semester course. Questions coming soon.'),
  ('course-mcm-211','MCM 211','Critical and Review Writing','200 level first semester course. Questions coming soon.'),
  ('course-mcm-212','MCM 212','Editing and Graphics of Communication','200 level first semester course. Questions coming soon.'),
  ('course-mcm-213','MCM 213','Feature Writing','200 level first semester course. Questions coming soon.'),
  ('course-mcm-214','MCM 214','Advanced and Specialized Reporting','200 level first semester course. Questions coming soon.'),
  ('course-mcm-215','MCM 215','Techniques in Book Publishing','200 level first semester course. Questions coming soon.'),
  ('course-mcm-216','MCM 216','Manuscript Editing, Layout and Design in Book Publishing','200 level first semester course. Questions coming soon.'),
  ('course-mcm-217','MCM 217','Radio/TV News Reporting and Production','200 level first semester course. Questions coming soon.'),
  ('course-mcm-218','MCM 218','Radio/Television Programme Writing','200 level first semester course. Questions coming soon.'),
  ('course-mcm-219','MCM 219','Introduction to Skit Writing and Skit Making','200 level first semester course. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-mcm-220','MCM 220','Drama, Film and Documentary Production','200 level course. Questions coming soon.'),
  ('course-mcm-221','MCM 221','Presentation and Performance','200 level course. Questions coming soon.'),
  ('course-mcm-222','MCM 222','Basics of Screenwriting and Film Animation','200 level course. Questions coming soon.'),
  ('course-mcm-223','MCM 223','Marketing Foundations for Public Relations and Advertising','200 level course. Questions coming soon.'),
  ('course-mcm-224','MCM 224','Writing for Public Relations','200 level course. Questions coming soon.'),
  ('course-mcm-225','MCM 225','Advert Copy Writing','200 level course. Questions coming soon.'),
  ('course-mcm-226','MCM 226','Advertising Media Planning','200 level course. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

insert into public.courses (seed_key, code, title, description, difficulty, status, academic_level_id)
select v.seed_key, v.code, v.title, v.description, 'Intermediate', 'published',
  (select id from public.academic_levels where code = '200' limit 1)
from (values
  ('course-mcm-227','MCM 227','Fundamentals of Media Relations','200 level course. Questions coming soon.')
) as v(seed_key, code, title, description)
on conflict (seed_key) do nothing;

