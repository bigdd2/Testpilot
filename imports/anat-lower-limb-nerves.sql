-- TestPilot import: Human Anatomy (ANA 201) - Lower Limb Nerves
-- Topic: Lower Limb Nerves (slug: lower-limb-nerves), sort_order 18
-- 50 MCQs (mcq_text / both / Intermediate / published), options A-D, answer keys.
-- Idempotent: safe to re-run. Topics/questions upsert on seed_key,
-- options upsert on (question_id, label), answer keys upsert on question_id.
-- Source: runtime.messages 2d6b6320-3aaf-40f5-a517-cf3473ff4050
-- Run against the testpilot Supabase project only (never cardioverse).
begin;

-- Ensure the course exists (no-op if ANA 201 is already present).
insert into public.courses (code, title, status)
select 'ANA 201', 'Human Anatomy', 'published'
where not exists (select 1 from public.courses where code = 'ANA 201');

-- Topic (upsert by seed_key)
insert into public.topics (seed_key, course_id, title, sort_order)
select 'anat-import-topic-lower-limb-nerves', c.id, 'Lower Limb Nerves', 18
from (select id from public.courses where code = 'ANA 201'
      order by created_at, id limit 1) c
on conflict (seed_key) do update set
  course_id = excluded.course_id,
  title = excluded.title,
  sort_order = excluded.sort_order,
  updated_at = now();

-- Question data (50 rows)
drop table if exists pg_temp.qdata;
create temp table qdata (
  num int primary key,
  seed_key text not null unique,
  question_text text not null,
  option_a text not null,
  option_b text not null,
  option_c text not null,
  option_d text not null,
  correct_label text not null check (correct_label in ('A','B','C','D'))
) on commit drop;

insert into qdata (num, seed_key, question_text, option_a, option_b, option_c, option_d, correct_label) values
  (1, 'anat-import-lower-limb-nerves-1', 'Which plexus supplies most of the nerves of the lower limb?', 'Brachial plexus', 'Lumbar and sacral plexuses', 'Cervical plexus', 'Coccygeal plexus', 'B'),
  (2, 'anat-import-lower-limb-nerves-2', 'Which nerve is the largest nerve in the human body?', 'Femoral nerve', 'Sciatic nerve', 'Obturator nerve', 'Tibial nerve', 'B'),
  (3, 'anat-import-lower-limb-nerves-3', 'Which nerve supplies the anterior compartment of the thigh?', 'Obturator nerve', 'Femoral nerve', 'Tibial nerve', 'Sciatic nerve', 'B'),
  (4, 'anat-import-lower-limb-nerves-4', 'Which nerve supplies most muscles of the medial compartment of the thigh?', 'Femoral nerve', 'Obturator nerve', 'Tibial nerve', 'Common fibular nerve', 'B'),
  (5, 'anat-import-lower-limb-nerves-5', 'Which nerve supplies the posterior compartment of the thigh?', 'Femoral nerve', 'Sciatic nerve', 'Obturator nerve', 'Superior gluteal nerve', 'B'),
  (6, 'anat-import-lower-limb-nerves-6', 'The sciatic nerve arises from which spinal nerve roots?', 'L1–L3', 'L2–S3', 'L4–S3', 'S1–S5', 'C'),
  (7, 'anat-import-lower-limb-nerves-7', 'Which two major nerves are terminal divisions of the sciatic nerve?', 'Femoral and obturator', 'Tibial and common fibular', 'Superior and inferior gluteal', 'Saphenous and sural', 'B'),
  (8, 'anat-import-lower-limb-nerves-8', 'Which nerve supplies the anterior compartment of the leg?', 'Tibial nerve', 'Deep fibular nerve', 'Superficial fibular nerve', 'Sural nerve', 'B'),
  (9, 'anat-import-lower-limb-nerves-9', 'Which nerve supplies the lateral compartment of the leg?', 'Deep fibular nerve', 'Superficial fibular nerve', 'Tibial nerve', 'Femoral nerve', 'B'),
  (10, 'anat-import-lower-limb-nerves-10', 'Which nerve supplies the posterior compartment of the leg?', 'Femoral nerve', 'Tibial nerve', 'Deep fibular nerve', 'Obturator nerve', 'B'),
  (11, 'anat-import-lower-limb-nerves-11', 'Which nerve is responsible for dorsiflexion of the ankle through its motor supply?', 'Tibial nerve', 'Deep fibular nerve', 'Obturator nerve', 'Femoral nerve', 'B'),
  (12, 'anat-import-lower-limb-nerves-12', 'Injury to the common fibular nerve may cause which condition?', 'Claw hand', 'Foot drop', 'Wrist drop', 'Ape hand', 'B'),
  (13, 'anat-import-lower-limb-nerves-13', 'Where is the common fibular nerve particularly vulnerable to injury?', 'Behind the medial malleolus', 'Neck of the fibula', 'Femoral triangle', 'Obturator canal', 'B'),
  (14, 'anat-import-lower-limb-nerves-14', 'Which nerve supplies the gluteus medius and gluteus minimus?', 'Inferior gluteal nerve', 'Superior gluteal nerve', 'Sciatic nerve', 'Obturator nerve', 'B'),
  (15, 'anat-import-lower-limb-nerves-15', 'Which nerve supplies the gluteus maximus?', 'Superior gluteal nerve', 'Inferior gluteal nerve', 'Femoral nerve', 'Obturator nerve', 'B'),
  (16, 'anat-import-lower-limb-nerves-16', 'Injury to the superior gluteal nerve may produce which sign?', 'Babinski sign', 'Trendelenburg sign', 'Tinel sign', 'Phalen sign', 'B'),
  (17, 'anat-import-lower-limb-nerves-17', 'Which nerve supplies the skin over the anterior thigh?', 'Femoral nerve branches', 'Tibial nerve', 'Sural nerve', 'Common fibular nerve', 'A'),
  (18, 'anat-import-lower-limb-nerves-18', 'Which nerve is the terminal sensory branch of the femoral nerve?', 'Sural nerve', 'Saphenous nerve', 'Tibial nerve', 'Obturator nerve', 'B'),
  (19, 'anat-import-lower-limb-nerves-19', 'Which nerve supplies sensation to the medial side of the leg and foot?', 'Sural nerve', 'Saphenous nerve', 'Deep fibular nerve', 'Lateral plantar nerve', 'B'),
  (20, 'anat-import-lower-limb-nerves-20', 'Which nerve supplies the skin of the lateral side of the foot?', 'Saphenous nerve', 'Sural nerve', 'Femoral nerve', 'Obturator nerve', 'B'),
  (21, 'anat-import-lower-limb-nerves-21', 'Which nerve passes through the obturator canal?', 'Femoral nerve', 'Obturator nerve', 'Sciatic nerve', 'Tibial nerve', 'B'),
  (22, 'anat-import-lower-limb-nerves-22', 'Which nerve supplies the quadriceps femoris?', 'Obturator nerve', 'Femoral nerve', 'Sciatic nerve', 'Tibial nerve', 'B'),
  (23, 'anat-import-lower-limb-nerves-23', 'Which nerve supplies the sartorius muscle?', 'Femoral nerve', 'Obturator nerve', 'Tibial nerve', 'Common fibular nerve', 'A'),
  (24, 'anat-import-lower-limb-nerves-24', 'Which nerve supplies the adductor longus?', 'Femoral nerve', 'Obturator nerve', 'Sciatic nerve', 'Superior gluteal nerve', 'B'),
  (25, 'anat-import-lower-limb-nerves-25', 'Which nerve supplies the short head of biceps femoris?', 'Tibial division of sciatic nerve', 'Common fibular division of sciatic nerve', 'Femoral nerve', 'Obturator nerve', 'B'),
  (26, 'anat-import-lower-limb-nerves-26', 'Which division of the sciatic nerve supplies the semitendinosus?', 'Common fibular division', 'Tibial division', 'Femoral division', 'Obturator division', 'B'),
  (27, 'anat-import-lower-limb-nerves-27', 'Which nerve supplies the skin of the first interdigital cleft of the foot?', 'Superficial fibular nerve', 'Deep fibular nerve', 'Sural nerve', 'Saphenous nerve', 'B'),
  (28, 'anat-import-lower-limb-nerves-28', 'Which nerve supplies most of the dorsum of the foot?', 'Superficial fibular nerve', 'Tibial nerve', 'Femoral nerve', 'Obturator nerve', 'A'),
  (29, 'anat-import-lower-limb-nerves-29', 'Which nerve supplies the sole of the foot through its terminal branches?', 'Femoral nerve', 'Tibial nerve', 'Common fibular nerve', 'Superior gluteal nerve', 'B'),
  (30, 'anat-import-lower-limb-nerves-30', 'The tibial nerve divides into which two major terminal branches?', 'Medial and lateral plantar nerves', 'Deep and superficial fibular nerves', 'Femoral and obturator nerves', 'Saphenous and sural nerves', 'A'),
  (31, 'anat-import-lower-limb-nerves-31', 'Which nerve passes behind the medial malleolus?', 'Deep fibular nerve', 'Tibial nerve', 'Saphenous nerve', 'Common fibular nerve', 'B'),
  (32, 'anat-import-lower-limb-nerves-32', 'Which condition results from compression of the tibial nerve in the tarsal tunnel?', 'Carpal tunnel syndrome', 'Tarsal tunnel syndrome', 'Cubital tunnel syndrome', 'Thoracic outlet syndrome', 'B'),
  (33, 'anat-import-lower-limb-nerves-33', 'Which nerve supplies the lateral plantar muscles of the foot?', 'Medial plantar nerve', 'Lateral plantar nerve', 'Deep fibular nerve', 'Saphenous nerve', 'B'),
  (34, 'anat-import-lower-limb-nerves-34', 'Which nerve supplies most intrinsic muscles of the foot?', 'Medial plantar nerve', 'Lateral plantar nerve', 'Femoral nerve', 'Obturator nerve', 'B'),
  (35, 'anat-import-lower-limb-nerves-35', 'Which nerve supplies the first lumbrical of the foot?', 'Lateral plantar nerve', 'Medial plantar nerve', 'Deep fibular nerve', 'Sural nerve', 'B'),
  (36, 'anat-import-lower-limb-nerves-36', 'Which nerve supplies the lateral three lumbricals of the foot?', 'Medial plantar nerve', 'Lateral plantar nerve', 'Saphenous nerve', 'Femoral nerve', 'B'),
  (37, 'anat-import-lower-limb-nerves-37', 'Which nerve is responsible for the sensory supply of the medial sole?', 'Medial plantar nerve', 'Lateral plantar nerve', 'Sural nerve', 'Saphenous nerve', 'A'),
  (38, 'anat-import-lower-limb-nerves-38', 'Which nerve supplies the skin of the lateral sole?', 'Saphenous nerve', 'Lateral plantar nerve', 'Deep fibular nerve', 'Femoral nerve', 'B'),
  (39, 'anat-import-lower-limb-nerves-39', 'Which nerve is commonly compressed in meralgia paraesthetica?', 'Femoral nerve', 'Lateral femoral cutaneous nerve', 'Obturator nerve', 'Sciatic nerve', 'B'),
  (40, 'anat-import-lower-limb-nerves-40', 'Which spinal roots contribute to the femoral nerve?', 'L1–L2', 'L2–L4', 'L4–S1', 'S1–S3', 'B'),
  (41, 'anat-import-lower-limb-nerves-41', 'Which spinal roots contribute to the obturator nerve?', 'L1–L2', 'L2–L4', 'L4–S3', 'S2–S4', 'B'),
  (42, 'anat-import-lower-limb-nerves-42', 'Which nerve is responsible for the motor supply of the diaphragm?', 'Femoral nerve', 'Phrenic nerve', 'Obturator nerve', 'Sciatic nerve', 'B'),
  (43, 'anat-import-lower-limb-nerves-43', 'Which nerve supplies the piriformis muscle?', 'Nerve to piriformis', 'Femoral nerve', 'Obturator nerve', 'Deep fibular nerve', 'A'),
  (44, 'anat-import-lower-limb-nerves-44', 'Which nerve supplies the obturator internus and superior gemellus?', 'Nerve to obturator internus', 'Femoral nerve', 'Superior gluteal nerve', 'Common fibular nerve', 'A'),
  (45, 'anat-import-lower-limb-nerves-45', 'Which nerve supplies the quadratus femoris and inferior gemellus?', 'Nerve to quadratus femoris', 'Femoral nerve', 'Obturator nerve', 'Deep fibular nerve', 'A'),
  (46, 'anat-import-lower-limb-nerves-46', 'Which nerve supplies the skin of the posterior thigh?', 'Posterior femoral cutaneous nerve', 'Saphenous nerve', 'Deep fibular nerve', 'Femoral nerve', 'A'),
  (47, 'anat-import-lower-limb-nerves-47', 'Which nerve is responsible for sensation over the posterior leg and lateral foot?', 'Sural nerve', 'Saphenous nerve', 'Femoral nerve', 'Obturator nerve', 'A'),
  (48, 'anat-import-lower-limb-nerves-48', 'Which nerve supplies the skin over the anterior and lateral leg?', 'Superficial fibular nerve', 'Obturator nerve', 'Femoral nerve', 'Superior gluteal nerve', 'A'),
  (49, 'anat-import-lower-limb-nerves-49', 'Which nerve injury can cause weakness of hip adduction?', 'Obturator nerve', 'Femoral nerve', 'Deep fibular nerve', 'Saphenous nerve', 'A'),
  (50, 'anat-import-lower-limb-nerves-50', 'Which nerve is most commonly affected in a posterior dislocation of the hip?', 'Femoral nerve', 'Sciatic nerve', 'Obturator nerve', 'Saphenous nerve', 'B');

-- Questions (upsert by seed_key)
insert into public.questions
  (seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text)
select q.seed_key, c.id, t.id, 'mcq_text', 'both', 'Intermediate', 'published', q.question_text
from qdata q
cross join (select id from public.courses where code = 'ANA 201'
            order by created_at, id limit 1) c
join public.topics t on t.seed_key = 'anat-import-topic-lower-limb-nerves'
on conflict (seed_key) do update set
  course_id = excluded.course_id,
  topic_id = excluded.topic_id,
  format = excluded.format,
  visibility = excluded.visibility,
  difficulty = excluded.difficulty,
  status = excluded.status,
  question_text = excluded.question_text,
  updated_at = now();

-- Options A-D (upsert by question_id, label)
insert into public.question_options (question_id, label, option_text, sort_order)
select qu.id, v.label, v.option_text, v.sort_order
from qdata q
join public.questions qu on qu.seed_key = q.seed_key
cross join lateral (values
  ('A', q.option_a, 1),
  ('B', q.option_b, 2),
  ('C', q.option_c, 3),
  ('D', q.option_d, 4)
) as v(label, option_text, sort_order)
on conflict (question_id, label) do update set
  option_text = excluded.option_text,
  sort_order = excluded.sort_order;

-- Answer keys (upsert by question_id); explanation states the correct answer
insert into public.question_answer_keys
  (question_id, correct_option_id, correct_label, explanation)
select qu.id, o.id, q.correct_label,
       'Correct answer: ' || o.label || '. ' || o.option_text || '.'
from qdata q
join public.questions qu on qu.seed_key = q.seed_key
join public.question_options o
  on o.question_id = qu.id and o.label = q.correct_label
on conflict (question_id) do update set
  correct_option_id = excluded.correct_option_id,
  correct_label = excluded.correct_label,
  explanation = excluded.explanation,
  updated_at = now();

-- Verification: exactly 50 questions / 200 options / 50 keys for this import
do $$
declare n_q int; n_o int; n_k int;
begin
  select count(*) into n_q from public.questions
   where seed_key like 'anat-import-lower-limb-nerves-%';
  select count(*) into n_o from public.question_options o
   join public.questions qu on qu.id = o.question_id
   where qu.seed_key like 'anat-import-lower-limb-nerves-%';
  select count(*) into n_k from public.question_answer_keys k
   join public.questions qu on qu.id = k.question_id
   where qu.seed_key like 'anat-import-lower-limb-nerves-%';
  if n_q <> 50 or n_o <> 200 or n_k <> 50 then
    raise exception 'Lower Limb Nerves import verification failed: questions=%, options=%, keys=% (expected 50/200/50)', n_q, n_o, n_k;
  end if;
  raise notice 'Lower Limb Nerves import verified: 50 questions, 200 options, 50 answer keys.';
end $$;

commit;
