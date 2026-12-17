-- TestPilot import: ANA 201 (Human Anatomy) - Lower Limb Blood Vessels
-- Topic slug: lower-limb-blood-vessels; sort_order: 19; questions: 50
-- Idempotent: safe to re-run. Upserts by seed_key / (question_id, label) / question_id.
-- Do not run against any project other than the TestPilot Supabase project.

begin;

-- Course lookup/creation guard: reuse the existing ANA 201 course if present.
insert into public.courses (code, title, status)
select 'ANA 201', 'Human Anatomy', 'published'
where not exists (select 1 from public.courses where code = 'ANA 201');

-- Topic upsert.
insert into public.topics (seed_key, course_id, title, description, sort_order)
select
  'anat-import-topic-lower-limb-blood-vessels',
  c.id,
  'Lower Limb Blood Vessels',
  'Lower limb blood vessels (slug: lower-limb-blood-vessels).',
  19
from (select id from public.courses where code = 'ANA 201' order by created_at limit 1) c
on conflict (seed_key) do update set
  course_id = excluded.course_id,
  title = excluded.title,
  description = excluded.description,
  sort_order = excluded.sort_order,
  updated_at = now();

-- Question data (50 rows).
create temp table _anat_lower_limb_blood_vessels_qdata (
  num int primary key,
  seed_key text not null unique,
  question_text text not null,
  option_a text not null,
  option_b text not null,
  option_c text not null,
  option_d text not null,
  correct_label text not null check (correct_label in ('A','B','C','D')),
  explanation text not null
) on commit drop;

insert into _anat_lower_limb_blood_vessels_qdata
  (num, seed_key, question_text, option_a, option_b, option_c, option_d, correct_label, explanation)
values
  (1, 'anat-import-lower-limb-blood-vessels-1', 'Which artery is the main arterial supply to the lower limb?', 'Axillary artery', 'Femoral artery', 'Brachial artery', 'Subclavian artery', 'B', 'Correct answer: B. Femoral artery.'),
  (2, 'anat-import-lower-limb-blood-vessels-2', 'The external iliac artery becomes the femoral artery after passing beneath which structure?', 'Inguinal ligament', 'Sacrospinous ligament', 'Pubic symphysis', 'Iliac crest', 'A', 'Correct answer: A. Inguinal ligament.'),
  (3, 'anat-import-lower-limb-blood-vessels-3', 'Which artery is the continuation of the femoral artery after it passes through the adductor hiatus?', 'Anterior tibial artery', 'Popliteal artery', 'Posterior tibial artery', 'Fibular artery', 'B', 'Correct answer: B. Popliteal artery.'),
  (4, 'anat-import-lower-limb-blood-vessels-4', 'Which artery supplies the anterior compartment of the leg?', 'Posterior tibial artery', 'Anterior tibial artery', 'Femoral artery', 'Fibular artery', 'B', 'Correct answer: B. Anterior tibial artery.'),
  (5, 'anat-import-lower-limb-blood-vessels-5', 'Which artery supplies the posterior compartment of the leg?', 'Anterior tibial artery', 'Posterior tibial artery', 'Dorsalis pedis artery', 'Popliteal artery', 'B', 'Correct answer: B. Posterior tibial artery.'),
  (6, 'anat-import-lower-limb-blood-vessels-6', 'Which artery is the continuation of the anterior tibial artery onto the dorsum of the foot?', 'Plantar artery', 'Dorsalis pedis artery', 'Fibular artery', 'Medial plantar artery', 'B', 'Correct answer: B. Dorsalis pedis artery.'),
  (7, 'anat-import-lower-limb-blood-vessels-7', 'Which artery gives rise to the medial and lateral plantar arteries?', 'Anterior tibial artery', 'Posterior tibial artery', 'Femoral artery', 'Popliteal artery', 'B', 'Correct answer: B. Posterior tibial artery.'),
  (8, 'anat-import-lower-limb-blood-vessels-8', 'Which artery supplies the deep posterior compartment of the leg through its branches?', 'Fibular artery', 'Femoral artery', 'Dorsalis pedis artery', 'Obturator artery', 'A', 'Correct answer: A. Fibular artery.'),
  (9, 'anat-import-lower-limb-blood-vessels-9', 'Which artery is commonly palpated on the dorsum of the foot?', 'Posterior tibial artery', 'Dorsalis pedis artery', 'Femoral artery', 'Popliteal artery', 'B', 'Correct answer: B. Dorsalis pedis artery.'),
  (10, 'anat-import-lower-limb-blood-vessels-10', 'Which artery is commonly palpated behind the medial malleolus?', 'Anterior tibial artery', 'Posterior tibial artery', 'Fibular artery', 'Femoral artery', 'B', 'Correct answer: B. Posterior tibial artery.'),
  (11, 'anat-import-lower-limb-blood-vessels-11', 'Which artery is found in the femoral triangle?', 'Brachial artery', 'Femoral artery', 'Radial artery', 'Axillary artery', 'B', 'Correct answer: B. Femoral artery.'),
  (12, 'anat-import-lower-limb-blood-vessels-12', 'Which branch of the femoral artery supplies much of the thigh?', 'Deep artery of the thigh', 'Dorsalis pedis artery', 'Anterior tibial artery', 'Fibular artery', 'A', 'Correct answer: A. Deep artery of the thigh.'),
  (13, 'anat-import-lower-limb-blood-vessels-13', 'What is another name for the deep artery of the thigh?', 'Profunda femoris artery', 'Popliteal artery', 'Obturator artery', 'Superior gluteal artery', 'A', 'Correct answer: A. Profunda femoris artery.'),
  (14, 'anat-import-lower-limb-blood-vessels-14', 'Which arteries arise from the profunda femoris artery and supply the femoral head region?', 'Circumflex femoral arteries', 'Plantar arteries', 'Tibial recurrent arteries', 'Dorsal metatarsal arteries', 'A', 'Correct answer: A. Circumflex femoral arteries.'),
  (15, 'anat-import-lower-limb-blood-vessels-15', 'Which artery is important in the blood supply of the femoral head in adults?', 'Medial circumflex femoral artery', 'Anterior tibial artery', 'Fibular artery', 'Dorsalis pedis artery', 'A', 'Correct answer: A. Medial circumflex femoral artery.'),
  (16, 'anat-import-lower-limb-blood-vessels-16', 'Which artery is located behind the knee joint?', 'Femoral artery', 'Popliteal artery', 'Anterior tibial artery', 'Dorsalis pedis artery', 'B', 'Correct answer: B. Popliteal artery.'),
  (17, 'anat-import-lower-limb-blood-vessels-17', 'Which artery is a continuation of the popliteal artery?', 'Brachial artery', 'Anterior tibial artery', 'Axillary artery', 'Radial artery', 'B', 'Correct answer: B. Anterior tibial artery.'),
  (18, 'anat-import-lower-limb-blood-vessels-18', 'Which artery gives rise to the posterior tibial artery?', 'Popliteal artery', 'Femoral artery', 'External iliac artery', 'Dorsalis pedis artery', 'A', 'Correct answer: A. Popliteal artery.'),
  (19, 'anat-import-lower-limb-blood-vessels-19', 'Which vein is the longest superficial vein in the human body?', 'Small saphenous vein', 'Great saphenous vein', 'Femoral vein', 'Popliteal vein', 'B', 'Correct answer: B. Great saphenous vein.'),
  (20, 'anat-import-lower-limb-blood-vessels-20', 'The great saphenous vein drains into which vein?', 'Popliteal vein', 'Femoral vein', 'Anterior tibial vein', 'Fibular vein', 'B', 'Correct answer: B. Femoral vein.'),
  (21, 'anat-import-lower-limb-blood-vessels-21', 'Which vein passes posterior to the lateral malleolus?', 'Great saphenous vein', 'Small saphenous vein', 'Femoral vein', 'Deep femoral vein', 'B', 'Correct answer: B. Small saphenous vein.'),
  (22, 'anat-import-lower-limb-blood-vessels-22', 'The small saphenous vein usually drains into which vein?', 'Femoral vein', 'Popliteal vein', 'External iliac vein', 'Great saphenous vein', 'B', 'Correct answer: B. Popliteal vein.'),
  (23, 'anat-import-lower-limb-blood-vessels-23', 'Which vein accompanies the femoral artery?', 'Femoral vein', 'Great saphenous vein', 'Small saphenous vein', 'Cephalic vein', 'A', 'Correct answer: A. Femoral vein.'),
  (24, 'anat-import-lower-limb-blood-vessels-24', 'Which vein becomes the external iliac vein after passing beneath the inguinal ligament?', 'Popliteal vein', 'Femoral vein', 'Great saphenous vein', 'Anterior tibial vein', 'B', 'Correct answer: B. Femoral vein.'),
  (25, 'anat-import-lower-limb-blood-vessels-25', 'Which vein is located in the popliteal fossa?', 'Popliteal vein', 'Cephalic vein', 'Axillary vein', 'Subclavian vein', 'A', 'Correct answer: A. Popliteal vein.'),
  (26, 'anat-import-lower-limb-blood-vessels-26', 'Which artery is commonly used to assess peripheral circulation in the foot?', 'Dorsalis pedis artery', 'Femoral artery', 'Popliteal artery', 'Obturator artery', 'A', 'Correct answer: A. Dorsalis pedis artery.'),
  (27, 'anat-import-lower-limb-blood-vessels-27', 'Which artery supplies the lateral side of the foot through its branches?', 'Lateral plantar artery', 'Radial artery', 'Femoral artery', 'Deep brachial artery', 'A', 'Correct answer: A. Lateral plantar artery.'),
  (28, 'anat-import-lower-limb-blood-vessels-28', 'Which artery contributes to the plantar arterial arch?', 'Lateral plantar artery', 'Brachial artery', 'Axillary artery', 'Radial artery', 'A', 'Correct answer: A. Lateral plantar artery.'),
  (29, 'anat-import-lower-limb-blood-vessels-29', 'Which artery contributes to the plantar arterial arch by connecting with the deep plantar branch?', 'Dorsalis pedis artery', 'Femoral artery', 'Popliteal artery', 'Superior gluteal artery', 'A', 'Correct answer: A. Dorsalis pedis artery.'),
  (30, 'anat-import-lower-limb-blood-vessels-30', 'Which artery supplies the gluteal region?', 'Superior gluteal artery', 'Radial artery', 'Ulnar artery', 'Anterior tibial artery', 'A', 'Correct answer: A. Superior gluteal artery.'),
  (31, 'anat-import-lower-limb-blood-vessels-31', 'Which artery passes through the greater sciatic foramen above the piriformis?', 'Inferior gluteal artery', 'Superior gluteal artery', 'Obturator artery', 'Femoral artery', 'B', 'Correct answer: B. Superior gluteal artery.'),
  (32, 'anat-import-lower-limb-blood-vessels-32', 'Which artery passes through the greater sciatic foramen below the piriformis?', 'Superior gluteal artery', 'Inferior gluteal artery', 'Femoral artery', 'Dorsalis pedis artery', 'B', 'Correct answer: B. Inferior gluteal artery.'),
  (33, 'anat-import-lower-limb-blood-vessels-33', 'Which artery supplies the medial compartment of the thigh?', 'Obturator artery', 'Anterior tibial artery', 'Dorsalis pedis artery', 'Fibular artery', 'A', 'Correct answer: A. Obturator artery.'),
  (34, 'anat-import-lower-limb-blood-vessels-34', 'Which artery is a branch of the internal iliac artery?', 'Obturator artery', 'Femoral artery', 'Popliteal artery', 'Anterior tibial artery', 'A', 'Correct answer: A. Obturator artery.'),
  (35, 'anat-import-lower-limb-blood-vessels-35', 'Which artery is the main blood supply to the anterior compartment of the thigh?', 'Femoral artery and its branches', 'Radial artery', 'Posterior tibial artery', 'Fibular artery', 'A', 'Correct answer: A. Femoral artery and its branches.'),
  (36, 'anat-import-lower-limb-blood-vessels-36', 'Which artery passes through the adductor hiatus?', 'Femoral artery', 'Popliteal artery', 'Anterior tibial artery', 'Posterior tibial artery', 'A', 'Correct answer: A. Femoral artery.'),
  (37, 'anat-import-lower-limb-blood-vessels-37', 'Which vein accompanies the posterior tibial artery?', 'Posterior tibial veins', 'Great saphenous vein', 'Femoral vein', 'Small saphenous vein', 'A', 'Correct answer: A. Posterior tibial veins.'),
  (38, 'anat-import-lower-limb-blood-vessels-38', 'Which vein accompanies the anterior tibial artery?', 'Anterior tibial veins', 'Great saphenous vein', 'Small saphenous vein', 'External iliac vein', 'A', 'Correct answer: A. Anterior tibial veins.'),
  (39, 'anat-import-lower-limb-blood-vessels-39', 'Which artery is involved in the blood supply of the lateral compartment of the leg?', 'Fibular artery', 'Radial artery', 'Axillary artery', 'Ulnar artery', 'A', 'Correct answer: A. Fibular artery.'),
  (40, 'anat-import-lower-limb-blood-vessels-40', 'Which artery is a branch of the posterior tibial artery?', 'Fibular artery', 'Dorsalis pedis artery', 'Femoral artery', 'Obturator artery', 'A', 'Correct answer: A. Fibular artery.'),
  (41, 'anat-import-lower-limb-blood-vessels-41', 'Which artery is commonly compressed to control bleeding from the lower limb at the groin?', 'Femoral artery', 'Dorsalis pedis artery', 'Posterior tibial artery', 'Fibular artery', 'A', 'Correct answer: A. Femoral artery.'),
  (42, 'anat-import-lower-limb-blood-vessels-42', 'Which vein is most commonly associated with varicose veins in the lower limb?', 'Great saphenous vein', 'Femoral vein', 'Popliteal vein', 'Anterior tibial vein', 'A', 'Correct answer: A. Great saphenous vein.'),
  (43, 'anat-import-lower-limb-blood-vessels-43', 'Which structure prevents backflow of blood in superficial veins?', 'Valves', 'Arterial walls', 'Tendons', 'Cartilage', 'A', 'Correct answer: A. Valves.'),
  (44, 'anat-import-lower-limb-blood-vessels-44', 'Which vein is located in the superficial fascia along the medial side of the lower limb?', 'Great saphenous vein', 'Femoral vein', 'Popliteal vein', 'Anterior tibial vein', 'A', 'Correct answer: A. Great saphenous vein.'),
  (45, 'anat-import-lower-limb-blood-vessels-45', 'Which artery is located anterior to the ankle joint?', 'Anterior tibial artery', 'Posterior tibial artery', 'Fibular artery', 'Femoral artery', 'A', 'Correct answer: A. Anterior tibial artery.'),
  (46, 'anat-import-lower-limb-blood-vessels-46', 'Which artery is the main continuation of the posterior tibial artery into the sole of the foot?', 'Lateral plantar artery', 'Radial artery', 'Dorsalis pedis artery', 'Femoral artery', 'A', 'Correct answer: A. Lateral plantar artery.'),
  (47, 'anat-import-lower-limb-blood-vessels-47', 'Which artery is responsible for supplying the medial side of the sole?', 'Medial plantar artery', 'Radial artery', 'Popliteal artery', 'Fibular artery', 'A', 'Correct answer: A. Medial plantar artery.'),
  (48, 'anat-import-lower-limb-blood-vessels-48', 'Which artery is located in the anatomical region of the femoral triangle and is an important site for arterial catheterization?', 'Femoral artery', 'Anterior tibial artery', 'Posterior tibial artery', 'Dorsalis pedis artery', 'A', 'Correct answer: A. Femoral artery.'),
  (49, 'anat-import-lower-limb-blood-vessels-49', 'Which artery is the main blood supply to the knee through its genicular branches?', 'Popliteal artery', 'Radial artery', 'Axillary artery', 'Brachial artery', 'A', 'Correct answer: A. Popliteal artery.'),
  (50, 'anat-import-lower-limb-blood-vessels-50', 'Which structure is responsible for the superficial venous drainage of the lateral foot and posterior leg?', 'Small saphenous vein', 'Great saphenous vein', 'Femoral vein', 'Deep femoral vein', 'A', 'Correct answer: A. Small saphenous vein.');

-- Questions upsert.
insert into public.questions
  (seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text)
select
  d.seed_key,
  c.id,
  t.id,
  'mcq_text',
  'both',
  'Intermediate',
  'published',
  d.question_text
from _anat_lower_limb_blood_vessels_qdata d
cross join (select id from public.courses where code = 'ANA 201' order by created_at limit 1) c
join public.topics t on t.seed_key = 'anat-import-topic-lower-limb-blood-vessels'
on conflict (seed_key) do update set
  course_id = excluded.course_id,
  topic_id = excluded.topic_id,
  format = excluded.format,
  visibility = excluded.visibility,
  difficulty = excluded.difficulty,
  status = excluded.status,
  question_text = excluded.question_text,
  updated_at = now();

-- Options A-D upsert.
insert into public.question_options (question_id, label, option_text, sort_order)
select q.id, o.label, o.option_text, o.sort_order
from _anat_lower_limb_blood_vessels_qdata d
join public.questions q on q.seed_key = d.seed_key
cross join lateral (values
  ('A', d.option_a, 1),
  ('B', d.option_b, 2),
  ('C', d.option_c, 3),
  ('D', d.option_d, 4)
) as o(label, option_text, sort_order)
on conflict (question_id, label) do update set
  option_text = excluded.option_text,
  sort_order = excluded.sort_order;

-- Answer keys upsert.
insert into public.question_answer_keys (question_id, correct_option_id, correct_label, explanation)
select q.id, o.id, d.correct_label, d.explanation
from _anat_lower_limb_blood_vessels_qdata d
join public.questions q on q.seed_key = d.seed_key
join public.question_options o on o.question_id = q.id and o.label = d.correct_label
on conflict (question_id) do update set
  correct_option_id = excluded.correct_option_id,
  correct_label = excluded.correct_label,
  explanation = excluded.explanation,
  updated_at = now();

commit;
