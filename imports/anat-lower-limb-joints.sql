-- TestPilot import: Human Anatomy (ANA 201) -- Lower Limb Joints
-- Topic slug: lower-limb-joints | sort_order: 20 | 50 MCQs
-- Idempotent: safe to re-run. Upserts by seed_key / unique keys; does not delete data.

begin;

-- Ensure the ANA 201 course exists (reuses an existing course with this code).
insert into public.courses (code, title, difficulty, status)
select 'ANA 201', 'Human Anatomy', 'Intermediate', 'published'
where not exists (
  select 1 from public.courses where code = 'ANA 201'
);

with course as (
  select id
  from public.courses
  where code = 'ANA 201'
  order by created_at, id
  limit 1
),
topic as (
  insert into public.topics (seed_key, course_id, title, sort_order)
  select 'anat-import-topic-lower-limb-joints', course.id, 'Lower Limb Joints', 20
  from course
  on conflict (seed_key) do update
  set course_id = excluded.course_id,
      title = excluded.title,
      sort_order = excluded.sort_order,
      updated_at = now()
  returning id, course_id
),
qdata(num, question_text, option_a, option_b, option_c, option_d, correct_label) as (
  values
    (1, 'Which type of joint is the hip joint?', 'Hinge', 'Ball-and-socket', 'Pivot', 'Saddle', 'B'),
    (2, 'Which bones form the hip joint?', 'Femur and tibia', 'Femur and hip bone', 'Tibia and fibula', 'Femur and patella', 'B'),
    (3, 'Which part of the hip bone articulates with the head of the femur?', 'Iliac crest', 'Acetabulum', 'Obturator foramen', 'Ischial tuberosity', 'B'),
    (4, 'Which structure deepens the acetabulum?', 'Acetabular labrum', 'Meniscus', 'Articular disc', 'Patellar ligament', 'A'),
    (5, 'Which ligament is the strongest ligament of the hip joint?', 'Pubofemoral ligament', 'Iliofemoral ligament', 'Ischiofemoral ligament', 'Ligament of the head of femur', 'B'),
    (6, 'Which ligament helps prevent hyperextension of the hip joint?', 'Iliofemoral ligament', 'Anterior cruciate ligament', 'Patellar ligament', 'Fibular collateral ligament', 'A'),
    (7, 'Which ligament attaches the femoral head to the acetabulum?', 'Iliofemoral ligament', 'Ligament of the head of femur', 'Pubofemoral ligament', 'Ischiofemoral ligament', 'B'),
    (8, 'Which type of joint is the knee joint?', 'Ball-and-socket', 'Modified hinge', 'Pivot', 'Saddle', 'B'),
    (9, 'Which bones form the knee joint?', 'Femur, tibia and patella', 'Femur, fibula and talus', 'Tibia, fibula and calcaneus', 'Femur and fibula only', 'A'),
    (10, 'Which structures act as shock absorbers in the knee joint?', 'Ligaments', 'Menisci', 'Tendons', 'Bursa', 'B'),
    (11, 'How many menisci are present in the knee joint?', 'One', 'Two', 'Three', 'Four', 'B'),
    (12, 'Which meniscus is more frequently injured?', 'Medial meniscus', 'Lateral meniscus', 'Both equally', 'Neither', 'A'),
    (13, 'Which ligament prevents anterior displacement of the tibia relative to the femur?', 'Posterior cruciate ligament', 'Anterior cruciate ligament', 'Fibular collateral ligament', 'Patellar ligament', 'B'),
    (14, 'Which ligament prevents posterior displacement of the tibia relative to the femur?', 'Anterior cruciate ligament', 'Posterior cruciate ligament', 'Medial collateral ligament', 'Patellar ligament', 'B'),
    (15, 'Which ligament connects the medial femoral epicondyle to the medial tibia?', 'Fibular collateral ligament', 'Tibial collateral ligament', 'Anterior cruciate ligament', 'Posterior cruciate ligament', 'B'),
    (16, 'Which ligament connects the lateral femoral epicondyle to the head of the fibula?', 'Tibial collateral ligament', 'Fibular collateral ligament', 'Patellar ligament', 'Oblique popliteal ligament', 'B'),
    (17, 'Which ligament is attached to the apex of the patella?', 'Patellar ligament', 'Anterior cruciate ligament', 'Posterior cruciate ligament', 'Fibular collateral ligament', 'A'),
    (18, 'Which joint is formed between the patella and femur?', 'Tibiofemoral joint', 'Patellofemoral joint', 'Proximal tibiofibular joint', 'Talocrural joint', 'B'),
    (19, 'Which type of joint is the proximal tibiofibular joint?', 'Plane synovial', 'Hinge', 'Pivot', 'Ball-and-socket', 'A'),
    (20, 'Which type of joint is the distal tibiofibular joint?', 'Fibrous syndesmosis', 'Ball-and-socket', 'Hinge', 'Saddle', 'A'),
    (21, 'Which bones form the ankle joint?', 'Tibia, fibula and talus', 'Tibia, fibula and calcaneus', 'Femur, tibia and talus', 'Talus, calcaneus and navicular', 'A'),
    (22, 'What type of joint is the ankle joint?', 'Pivot', 'Hinge', 'Saddle', 'Ball-and-socket', 'B'),
    (23, 'Which movements occur at the ankle joint?', 'Flexion and extension only', 'Dorsiflexion and plantarflexion', 'Abduction and adduction only', 'Pronation and supination', 'B'),
    (24, 'Which bone forms the main articulating surface of the ankle joint?', 'Talus', 'Calcaneus', 'Navicular', 'Cuboid', 'A'),
    (25, 'Which ligament complex stabilizes the lateral side of the ankle?', 'Deltoid ligament', 'Lateral collateral ligament complex', 'Iliofemoral ligament', 'Patellar ligament', 'B'),
    (26, 'Which ligament is commonly injured in an inversion ankle sprain?', 'Anterior talofibular ligament', 'Deltoid ligament', 'Spring ligament', 'Posterior cruciate ligament', 'A'),
    (27, 'Which ligament stabilizes the medial side of the ankle?', 'Deltoid ligament', 'Anterior talofibular ligament', 'Calcaneofibular ligament', 'Posterior talofibular ligament', 'A'),
    (28, 'Which joint connects the talus and calcaneus?', 'Talocalcaneal joint', 'Talonavicular joint', 'Calcaneocuboid joint', 'Tarsometatarsal joint', 'A'),
    (29, 'Which type of joint is the subtalar joint?', 'Plane synovial', 'Hinge', 'Saddle', 'Pivot', 'A'),
    (30, 'Which movement occurs at the subtalar joint?', 'Flexion and extension', 'Inversion and eversion', 'Opposition', 'Pronation of the forearm', 'B'),
    (31, 'Which bones form the transverse tarsal joint?', 'Talonavicular and calcaneocuboid joints', 'Hip and knee bones', 'Tibia and fibula', 'Femur and patella', 'A'),
    (32, 'Which joint connects the tarsal bones to the metatarsal bones?', 'Tarsometatarsal joint', 'Metatarsophalangeal joint', 'Interphalangeal joint', 'Talocrural joint', 'A'),
    (33, 'Which type of joint is the first metatarsophalangeal joint?', 'Hinge', 'Condyloid', 'Pivot', 'Saddle', 'B'),
    (34, 'Which joint permits flexion and extension of the toes?', 'Interphalangeal joint', 'Sacroiliac joint', 'Hip joint', 'Subtalar joint', 'A'),
    (35, 'Which joint connects the left and right pubic bones?', 'Hip joint', 'Pubic symphysis', 'Sacroiliac joint', 'Lumbosacral joint', 'B'),
    (36, 'What type of joint is the pubic symphysis?', 'Fibrous', 'Secondary cartilaginous', 'Ball-and-socket', 'Pivot', 'B'),
    (37, 'Which type of joint is the sacroiliac joint?', 'Plane synovial with strong supporting ligaments', 'Hinge', 'Ball-and-socket', 'Saddle', 'A'),
    (38, 'Which ligament supports the medial longitudinal arch of the foot?', 'Plantar calcaneonavicular ligament', 'Anterior cruciate ligament', 'Patellar ligament', 'Iliofemoral ligament', 'A'),
    (39, 'Which ligament is commonly called the spring ligament?', 'Plantar calcaneonavicular ligament', 'Deltoid ligament', 'Anterior talofibular ligament', 'Fibular collateral ligament', 'A'),
    (40, 'Which joint permits movement between the talus and navicular?', 'Talonavicular joint', 'Knee joint', 'Hip joint', 'Distal tibiofibular joint', 'A'),
    (41, 'Which ligament connects the calcaneus to the cuboid and helps support the foot?', 'Long plantar ligament', 'Iliofemoral ligament', 'Patellar ligament', 'Anterior cruciate ligament', 'A'),
    (42, 'Which structure connects the femur to the tibia within the knee joint?', 'Cruciate ligaments', 'Annular ligament', 'Coracoclavicular ligament', 'Glenohumeral ligament', 'A'),
    (43, 'Which movement is limited by the collateral ligaments of the knee?', 'Excessive side-to-side movement', 'Normal flexion', 'Normal extension', 'Normal rotation of the hip', 'A'),
    (44, 'Which joint allows the femoral head to rotate within the acetabulum?', 'Hip joint', 'Knee joint', 'Ankle joint', 'Subtalar joint', 'A'),
    (45, 'Which ligament is located within the hip joint capsule?', 'Ligament of the head of femur', 'Anterior cruciate ligament', 'Patellar ligament', 'Fibular collateral ligament', 'A'),
    (46, 'Which ligament is attached to the anterior part of the hip joint capsule?', 'Iliofemoral ligament', 'Ischiofemoral ligament', 'Posterior cruciate ligament', 'Deltoid ligament', 'A'),
    (47, 'Which joint connects the femur to the tibia?', 'Tibiofemoral joint', 'Talocrural joint', 'Subtalar joint', 'Talonavicular joint', 'A'),
    (48, 'Which ligament is commonly injured during forced hyperextension of the knee?', 'Anterior cruciate ligament', 'Spring ligament', 'Deltoid ligament', 'Plantar ligament', 'A'),
    (49, 'Which joint is responsible for movement between the metatarsals and proximal phalanges?', 'Metatarsophalangeal joint', 'Interphalangeal joint', 'Tarsometatarsal joint', 'Talocrural joint', 'A'),
    (50, 'Which structure helps maintain the longitudinal arches of the foot?', 'Plantar aponeurosis', 'Patellar ligament', 'Anterior cruciate ligament', 'Fibular collateral ligament', 'A')
),
upserted_questions as (
  insert into public.questions (
    seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text
  )
  select
    'anat-import-lower-limb-joints-' || q.num,
    topic.course_id,
    topic.id,
    'mcq_text',
    'both',
    'Intermediate',
    'published',
    q.question_text
  from qdata q
  cross join topic
  on conflict (seed_key) do update
  set course_id = excluded.course_id,
      topic_id = excluded.topic_id,
      format = excluded.format,
      visibility = excluded.visibility,
      difficulty = excluded.difficulty,
      status = excluded.status,
      question_text = excluded.question_text,
      updated_at = now()
  returning id, seed_key
),
question_map as (
  select q.*, uq.id as question_id
  from qdata q
  join upserted_questions uq
    on uq.seed_key = 'anat-import-lower-limb-joints-' || q.num
),
upserted_options as (
  insert into public.question_options (question_id, label, option_text, sort_order)
  select qm.question_id, o.label, o.option_text, o.sort_order
  from question_map qm
  cross join lateral (
    values
      ('A', qm.option_a, 1),
      ('B', qm.option_b, 2),
      ('C', qm.option_c, 3),
      ('D', qm.option_d, 4)
  ) as o(label, option_text, sort_order)
  on conflict (question_id, label) do update
  set option_text = excluded.option_text,
      sort_order = excluded.sort_order
  returning id, question_id, label
)
insert into public.question_answer_keys (
  question_id, correct_option_id, correct_label, explanation
)
select
  qm.question_id,
  uo.id,
  qm.correct_label,
  'Correct answer: ' || qm.correct_label || '. ' ||
    case qm.correct_label
      when 'A' then qm.option_a
      when 'B' then qm.option_b
      when 'C' then qm.option_c
      when 'D' then qm.option_d
    end || '.'
from question_map qm
join upserted_options uo
  on uo.question_id = qm.question_id
 and uo.label = qm.correct_label
on conflict (question_id) do update
set correct_option_id = excluded.correct_option_id,
    correct_label = excluded.correct_label,
    explanation = excluded.explanation,
    updated_at = now();

commit;
