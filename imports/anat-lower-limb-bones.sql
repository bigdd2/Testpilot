-- TestPilot question import: Human Anatomy (ANA 201) / Lower Limb / Lower Limb Bones
-- Topic: Lower Limb Bones (slug: lower-limb-bones, sort_order: 16)
-- Questions: 50 MCQs (mcq_text / both / Intermediate / published), options A-D, answer keys.
-- Idempotent: safe to re-run. Topics/questions upsert on seed_key,
-- options upsert on (question_id, label), answer keys upsert on question_id.
-- Source: runtime.messages 857b31d2-f987-4873-96d7-a0d14f667e7b
-- Run against the testpilot Supabase project only (never cardioverse).

begin;

-- Ensure the course exists (no-op if ANA 201 is already present).
insert into public.courses (code, title, status)
select 'ANA 201', 'Human Anatomy', 'published'
where not exists (select 1 from public.courses where code = 'ANA 201');

-- Topic upsert.
insert into public.topics (seed_key, course_id, title, sort_order)
select 'anat-import-topic-lower-limb-bones', c.id, 'Lower Limb Bones', 16
from public.courses c
where c.code = 'ANA 201'
order by c.created_at
limit 1
on conflict (seed_key) do update
set course_id = excluded.course_id,
    title = excluded.title,
    sort_order = excluded.sort_order,
    updated_at = now();

-- Question data (50 rows).
create temp table _qdata (
  num int primary key,
  seed_key text not null unique,
  question_text text not null,
  opt_a text not null,
  opt_b text not null,
  opt_c text not null,
  opt_d text not null,
  correct_label text not null check (correct_label in ('A','B','C','D'))
) on commit drop;

insert into _qdata (num, seed_key, question_text, opt_a, opt_b, opt_c, opt_d, correct_label) values
  (1, 'anat-import-lower-limb-bones-1', 'Which is the longest bone in the human body?', 'Tibia', 'Femur', 'Fibula', 'Humerus', 'B'),
  (2, 'anat-import-lower-limb-bones-2', 'Which bone forms the main weight-bearing bone of the thigh?', 'Fibula', 'Tibia', 'Femur', 'Patella', 'C'),
  (3, 'anat-import-lower-limb-bones-3', 'Which bone is commonly known as the kneecap?', 'Tibia', 'Fibula', 'Patella', 'Talus', 'C'),
  (4, 'anat-import-lower-limb-bones-4', 'Which bone is located on the medial side of the leg?', 'Fibula', 'Tibia', 'Femur', 'Talus', 'B'),
  (5, 'anat-import-lower-limb-bones-5', 'Which bone is located on the lateral side of the leg?', 'Tibia', 'Fibula', 'Femur', 'Calcaneus', 'B'),
  (6, 'anat-import-lower-limb-bones-6', 'Which part of the femur articulates with the acetabulum?', 'Greater trochanter', 'Femoral head', 'Lesser trochanter', 'Medial condyle', 'B'),
  (7, 'anat-import-lower-limb-bones-7', 'Which structure of the hip bone forms the socket for the head of the femur?', 'Obturator foramen', 'Acetabulum', 'Iliac crest', 'Ischial tuberosity', 'B'),
  (8, 'anat-import-lower-limb-bones-8', 'Which three bones fuse to form the hip bone?', 'Ilium, ischium and pubis', 'Femur, tibia and fibula', 'Sacrum, coccyx and ilium', 'Pubis, sacrum and femur', 'A'),
  (9, 'anat-import-lower-limb-bones-9', 'Which part of the hip bone forms the superior portion?', 'Ischium', 'Pubis', 'Ilium', 'Sacrum', 'C'),
  (10, 'anat-import-lower-limb-bones-10', 'Which part of the hip bone bears weight when sitting?', 'Iliac crest', 'Ischial tuberosity', 'Pubic tubercle', 'Acetabulum', 'B'),
  (11, 'anat-import-lower-limb-bones-11', 'Which opening is formed by the pubis and ischium?', 'Obturator foramen', 'Greater sciatic foramen', 'Acetabulum', 'Vertebral foramen', 'A'),
  (12, 'anat-import-lower-limb-bones-12', 'Which bony landmark is located at the superior border of the ilium?', 'Ischial spine', 'Iliac crest', 'Pubic symphysis', 'Greater trochanter', 'B'),
  (13, 'anat-import-lower-limb-bones-13', 'Which part of the femur projects laterally near its proximal end?', 'Lesser trochanter', 'Greater trochanter', 'Medial condyle', 'Intercondylar fossa', 'B'),
  (14, 'anat-import-lower-limb-bones-14', 'Which muscle attachment site is found on the lesser trochanter?', 'Iliopsoas', 'Gluteus maximus', 'Vastus lateralis', 'Gastrocnemius', 'A'),
  (15, 'anat-import-lower-limb-bones-15', 'Which structure connects the two femoral condyles posteriorly?', 'Linea aspera', 'Intercondylar fossa', 'Greater trochanter', 'Pectineal line', 'B'),
  (16, 'anat-import-lower-limb-bones-16', 'Which feature is prominent on the posterior shaft of the femur?', 'Deltoid tuberosity', 'Linea aspera', 'Radial groove', 'Soleal line only', 'B'),
  (17, 'anat-import-lower-limb-bones-17', 'Which bone articulates with the femur at the knee joint?', 'Fibula only', 'Tibia and patella', 'Talus and calcaneus', 'Navicular and cuboid', 'B'),
  (18, 'anat-import-lower-limb-bones-18', 'Which part of the tibia forms the medial malleolus?', 'Proximal end', 'Distal end', 'Shaft', 'Tibial tuberosity', 'B'),
  (19, 'anat-import-lower-limb-bones-19', 'Which part of the fibula forms the lateral malleolus?', 'Head', 'Neck', 'Distal end', 'Shaft', 'C'),
  (20, 'anat-import-lower-limb-bones-20', 'Which bone does not directly participate in the knee joint?', 'Femur', 'Tibia', 'Patella', 'Fibula', 'D'),
  (21, 'anat-import-lower-limb-bones-21', 'Which bone is the largest tarsal bone?', 'Talus', 'Calcaneus', 'Navicular', 'Cuboid', 'B'),
  (22, 'anat-import-lower-limb-bones-22', 'Which bone forms the heel?', 'Talus', 'Calcaneus', 'Cuboid', 'Navicular', 'B'),
  (23, 'anat-import-lower-limb-bones-23', 'Which tarsal bone articulates with the tibia and fibula at the ankle joint?', 'Calcaneus', 'Talus', 'Cuboid', 'Navicular', 'B'),
  (24, 'anat-import-lower-limb-bones-24', 'How many tarsal bones are present in one foot?', 'Five', 'Six', 'Seven', 'Eight', 'C'),
  (25, 'anat-import-lower-limb-bones-25', 'How many metatarsal bones are present in one foot?', 'Four', 'Five', 'Six', 'Seven', 'B'),
  (26, 'anat-import-lower-limb-bones-26', 'How many phalanges are present in the big toe?', 'One', 'Two', 'Three', 'Four', 'B'),
  (27, 'anat-import-lower-limb-bones-27', 'How many phalanges are present in each of the other toes?', 'One', 'Two', 'Three', 'Four', 'C'),
  (28, 'anat-import-lower-limb-bones-28', 'Which tarsal bone is located anterior to the talus?', 'Navicular', 'Calcaneus', 'Cuboid', 'Lateral cuneiform', 'A'),
  (29, 'anat-import-lower-limb-bones-29', 'Which tarsal bone articulates with the fourth and fifth metatarsals?', 'Talus', 'Cuboid', 'Navicular', 'Medial cuneiform', 'B'),
  (30, 'anat-import-lower-limb-bones-30', 'How many cuneiform bones are present in each foot?', 'One', 'Two', 'Three', 'Four', 'C'),
  (31, 'anat-import-lower-limb-bones-31', 'Which bone is located between the talus and the first three metatarsals?', 'Cuboid', 'Cuneiforms', 'Calcaneus', 'Fibula', 'B'),
  (32, 'anat-import-lower-limb-bones-32', 'Which bone forms the medial malleolus?', 'Fibula', 'Tibia', 'Talus', 'Calcaneus', 'B'),
  (33, 'anat-import-lower-limb-bones-33', 'Which bone forms the lateral malleolus?', 'Tibia', 'Fibula', 'Talus', 'Femur', 'B'),
  (34, 'anat-import-lower-limb-bones-34', 'Which bony landmark is found on the anterior proximal tibia?', 'Tibial tuberosity', 'Medial malleolus', 'Lateral malleolus', 'Intercondylar fossa', 'A'),
  (35, 'anat-import-lower-limb-bones-35', 'Which ligament attaches to the tibial tuberosity through the patellar ligament?', 'Anterior cruciate ligament', 'Patellar ligament', 'Medial collateral ligament', 'Posterior cruciate ligament', 'B'),
  (36, 'anat-import-lower-limb-bones-36', 'Which part of the fibula articulates with the lateral condyle of the tibia?', 'Head of fibula', 'Lateral malleolus', 'Fibular shaft', 'Styloid process', 'A'),
  (37, 'anat-import-lower-limb-bones-37', 'Which bone forms the anterior part of the pelvis?', 'Sacrum', 'Pubis', 'Ischium', 'Femur', 'B'),
  (38, 'anat-import-lower-limb-bones-38', 'Which joint connects the left and right pubic bones?', 'Sacroiliac joint', 'Pubic symphysis', 'Hip joint', 'Lumbosacral joint', 'B'),
  (39, 'anat-import-lower-limb-bones-39', 'Which part of the hip bone forms the posterior inferior region?', 'Ilium', 'Ischium', 'Pubis', 'Acetabulum', 'B'),
  (40, 'anat-import-lower-limb-bones-40', 'Which bony projection is located between the greater and lesser sciatic notches?', 'Ischial spine', 'Iliac crest', 'Pubic tubercle', 'Greater trochanter', 'A'),
  (41, 'anat-import-lower-limb-bones-41', 'Which part of the femur is most commonly involved in intracapsular hip fractures?', 'Femoral neck', 'Greater trochanter', 'Shaft', 'Medial condyle', 'A'),
  (42, 'anat-import-lower-limb-bones-42', 'Which bone is commonly fractured in a direct blow to the anterior knee?', 'Fibula', 'Patella', 'Talus', 'Calcaneus', 'B'),
  (43, 'anat-import-lower-limb-bones-43', 'Which tarsal bone is most commonly involved in a fracture following a fall from height onto the feet?', 'Calcaneus', 'Cuboid', 'Navicular', 'Medial cuneiform', 'A'),
  (44, 'anat-import-lower-limb-bones-44', 'Which bone forms the main medial longitudinal arch of the foot?', 'Talus and calcaneus', 'Cuboid only', 'Fibula and tibia', 'Patella and femur', 'A'),
  (45, 'anat-import-lower-limb-bones-45', 'Which bone is located anterior to the calcaneus?', 'Cuboid', 'Femur', 'Tibia', 'Patella', 'A'),
  (46, 'anat-import-lower-limb-bones-46', 'Which bone articulates with the navicular posteriorly?', 'Talus', 'Fibula', 'Femur', 'Patella', 'A'),
  (47, 'anat-import-lower-limb-bones-47', 'Which bone is the largest sesamoid bone in the human body?', 'Pisiform', 'Patella', 'Talus', 'Navicular', 'B'),
  (48, 'anat-import-lower-limb-bones-48', 'Which part of the femur is involved in the formation of the knee joint?', 'Head', 'Neck', 'Condyles', 'Greater trochanter', 'C'),
  (49, 'anat-import-lower-limb-bones-49', 'Which structure separates the medial and lateral condyles of the tibia?', 'Intercondylar eminence', 'Tibial tuberosity', 'Soleal line', 'Medial malleolus', 'A'),
  (50, 'anat-import-lower-limb-bones-50', 'Which bone is commonly described as a long bone that does not directly bear significant body weight?', 'Tibia', 'Fibula', 'Femur', 'Talus', 'B');

-- Questions upsert.
insert into public.questions
  (seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text)
select d.seed_key, c.id, t.id, 'mcq_text', 'both', 'Intermediate', 'published', d.question_text
from _qdata d
cross join lateral (
  select id from public.courses where code = 'ANA 201' order by created_at limit 1
) c
join public.topics t on t.seed_key = 'anat-import-topic-lower-limb-bones'
on conflict (seed_key) do update
set course_id = excluded.course_id,
    topic_id = excluded.topic_id,
    format = excluded.format,
    visibility = excluded.visibility,
    difficulty = excluded.difficulty,
    status = excluded.status,
    question_text = excluded.question_text,
    updated_at = now();

-- Options A-D upsert.
insert into public.question_options (question_id, label, option_text, sort_order)
select q.id, v.label, v.option_text, v.sort_order
from _qdata d
join public.questions q on q.seed_key = d.seed_key
cross join lateral (values
  ('A', d.opt_a, 1),
  ('B', d.opt_b, 2),
  ('C', d.opt_c, 3),
  ('D', d.opt_d, 4)
) as v(label, option_text, sort_order)
on conflict (question_id, label) do update
set option_text = excluded.option_text,
    sort_order = excluded.sort_order;

-- Answer keys upsert (explanation: "Correct answer: <label>. <option text>.").
insert into public.question_answer_keys (question_id, correct_option_id, correct_label, explanation)
select q.id, o.id, d.correct_label,
       'Correct answer: ' || d.correct_label || '. ' || o.option_text || '.'
from _qdata d
join public.questions q on q.seed_key = d.seed_key
join public.question_options o
  on o.question_id = q.id and o.label = d.correct_label
on conflict (question_id) do update
set correct_option_id = excluded.correct_option_id,
    correct_label = excluded.correct_label,
    explanation = excluded.explanation,
    updated_at = now();

-- Verification: fail the transaction if counts are not exactly 50 / 200 / 50.
do $$
declare
  n_q int; n_o int; n_k int;
begin
  select count(*) into n_q from public.questions
   where seed_key like 'anat-import-lower-limb-bones-%';
  select count(*) into n_o from public.question_options o
   join public.questions q on q.id = o.question_id
   where q.seed_key like 'anat-import-lower-limb-bones-%';
  select count(*) into n_k from public.question_answer_keys k
   join public.questions q on q.id = k.question_id
   where q.seed_key like 'anat-import-lower-limb-bones-%';
  if n_q <> 50 or n_o <> 200 or n_k <> 50 then
    raise exception 'Lower Limb Bones import verification failed: questions=%, options=%, keys=% (expected 50/200/50)', n_q, n_o, n_k;
  end if;
  raise notice 'Lower Limb Bones import verified: 50 questions, 200 options, 50 answer keys.';
end $$;

commit;
