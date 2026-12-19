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
