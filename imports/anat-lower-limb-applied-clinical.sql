-- TestPilot Anatomy import: Lower Limb Applied and Clinical Anatomy (50 questions)
-- Course: ANA 201 | Topic slug: lower-limb-applied-clinical | Topic sort_order: 21 | Idempotent: safe to re-run.
-- Source message_id: 13f7e0fe-4c57-479b-997e-1e8b20e4a531

BEGIN;

WITH course AS (
  SELECT id FROM public.courses WHERE code = 'ANA 201' LIMIT 1
),
topic AS (
  INSERT INTO public.topics (seed_key, course_id, title, sort_order)
  SELECT 'anat-import-topic-lower-limb-applied-clinical', id, 'Lower Limb Applied and Clinical Anatomy', 21
  FROM course
  ON CONFLICT (seed_key) DO UPDATE
    SET course_id = EXCLUDED.course_id,
        title = EXCLUDED.title,
        sort_order = EXCLUDED.sort_order,
        updated_at = now()
  RETURNING id, course_id
),
qdata (seed_key, num, question_text, opt_a, opt_b, opt_c, opt_d, correct_label) AS (
  VALUES
    ('anat-import-lower-limb-applied-clinical-1', 1, 'Which nerve injury commonly causes foot drop?', 'Femoral nerve', 'Common fibular nerve', 'Obturator nerve', 'Superior gluteal nerve', 'B'),
    ('anat-import-lower-limb-applied-clinical-2', 2, 'Which nerve is commonly injured at the neck of the fibula?', 'Tibial nerve', 'Common fibular nerve', 'Femoral nerve', 'Obturator nerve', 'B'),
    ('anat-import-lower-limb-applied-clinical-3', 3, 'Which clinical sign is associated with superior gluteal nerve injury?', 'Wrist drop', 'Trendelenburg sign', 'Phalen sign', 'Tinel sign', 'B'),
    ('anat-import-lower-limb-applied-clinical-4', 4, 'Which nerve is commonly injured during posterior dislocation of the hip?', 'Femoral nerve', 'Sciatic nerve', 'Obturator nerve', 'Saphenous nerve', 'B'),
    ('anat-import-lower-limb-applied-clinical-5', 5, 'Which clinical condition involves compression of the sciatic nerve?', 'Sciatica', 'Carpal tunnel syndrome', 'Tennis elbow', 'Frozen shoulder', 'A'),
    ('anat-import-lower-limb-applied-clinical-6', 6, 'Which nerve is compressed in meralgia paraesthetica?', 'Femoral nerve', 'Lateral femoral cutaneous nerve', 'Obturator nerve', 'Tibial nerve', 'B'),
    ('anat-import-lower-limb-applied-clinical-7', 7, 'Which clinical condition involves inflammation of the plantar fascia?', 'Plantar fasciitis', 'Achilles tendinitis', 'Tarsal tunnel syndrome', 'Hallux valgus', 'A'),
    ('anat-import-lower-limb-applied-clinical-8', 8, 'Which clinical condition is commonly characterized by pain at the heel, especially with the first steps in the morning?', 'Plantar fasciitis', 'Foot drop', 'Hallux rigidus', 'Pes cavus', 'A'),
    ('anat-import-lower-limb-applied-clinical-9', 9, 'Which condition involves inflammation of the calcaneal tendon?', 'Achilles tendinitis', 'Tennis elbow', 'Carpal tunnel syndrome', 'Dupuytren contracture', 'A'),
    ('anat-import-lower-limb-applied-clinical-10', 10, 'Which tendon is commonly ruptured during sudden forceful plantarflexion?', 'Patellar tendon', 'Achilles tendon', 'Tibialis anterior tendon', 'Fibularis brevis tendon', 'B'),
    ('anat-import-lower-limb-applied-clinical-11', 11, 'Which clinical condition is characterized by lateral deviation of the great toe?', 'Hallux valgus', 'Hallux rigidus', 'Pes cavus', 'Hammer toe', 'A'),
    ('anat-import-lower-limb-applied-clinical-12', 12, 'Which condition involves stiffness and restricted movement of the first metatarsophalangeal joint?', 'Hallux rigidus', 'Hallux valgus', 'Plantar fasciitis', 'Foot drop', 'A'),
    ('anat-import-lower-limb-applied-clinical-13', 13, 'Which deformity is characterized by excessive flattening of the medial longitudinal arch?', 'Pes cavus', 'Pes planus', 'Hallux valgus', 'Hammer toe', 'B'),
    ('anat-import-lower-limb-applied-clinical-14', 14, 'Which condition is characterized by an abnormally high medial longitudinal arch?', 'Pes planus', 'Pes cavus', 'Hallux rigidus', 'Plantar fasciitis', 'B'),
    ('anat-import-lower-limb-applied-clinical-15', 15, 'Which condition involves abnormal flexion of the proximal interphalangeal joint of a toe?', 'Hammer toe', 'Hallux valgus', 'Pes planus', 'Foot drop', 'A'),
    ('anat-import-lower-limb-applied-clinical-16', 16, 'Which fracture commonly occurs in the neck of the femur in elderly individuals?', 'Femoral neck fracture', 'Tibial plateau fracture', 'Patellar fracture', 'Fibular shaft fracture', 'A'),
    ('anat-import-lower-limb-applied-clinical-17', 17, 'Which complication is particularly associated with intracapsular femoral neck fractures?', 'Avascular necrosis of the femoral head', 'Carpal tunnel syndrome', 'Wrist drop', 'Cubital tunnel syndrome', 'A'),
    ('anat-import-lower-limb-applied-clinical-18', 18, 'Which artery is particularly important for the blood supply of the femoral head in adults?', 'Medial circumflex femoral artery', 'Anterior tibial artery', 'Dorsalis pedis artery', 'Fibular artery', 'A'),
    ('anat-import-lower-limb-applied-clinical-19', 19, 'Which condition involves inflammation of the bursa over the greater trochanter?', 'Trochanteric bursitis', 'Olecranon bursitis', 'Prepatellar bursitis', 'Subacromial bursitis', 'A'),
    ('anat-import-lower-limb-applied-clinical-20', 20, 'Which condition is characterized by anterior knee pain due to irritation of the patellar tendon?', 'Patellar tendinopathy', 'Carpal tunnel syndrome', 'Sciatica', 'Plantar fasciitis', 'A'),
    ('anat-import-lower-limb-applied-clinical-21', 21, 'Which condition is commonly known as jumper''s knee?', 'Patellar tendinopathy', 'Achilles rupture', 'Plantar fasciitis', 'Meniscal tear', 'A'),
    ('anat-import-lower-limb-applied-clinical-22', 22, 'Which ligament is commonly injured in a non-contact twisting injury of the knee?', 'Anterior cruciate ligament', 'Deltoid ligament', 'Spring ligament', 'Iliofemoral ligament', 'A'),
    ('anat-import-lower-limb-applied-clinical-23', 23, 'Which test is commonly used to assess anterior cruciate ligament injury?', 'Lachman test', 'Phalen test', 'Tinel test', 'Allen test', 'A'),
    ('anat-import-lower-limb-applied-clinical-24', 24, 'Which test is commonly used to assess posterior cruciate ligament injury?', 'Posterior drawer test', 'McMurray test', 'Finkelstein test', 'Trendelenburg test', 'A'),
    ('anat-import-lower-limb-applied-clinical-25', 25, 'Which test is commonly used to assess meniscal injury?', 'McMurray test', 'Lachman test', 'Tinel test', 'Phalen test', 'A'),
    ('anat-import-lower-limb-applied-clinical-26', 26, 'Which structure is commonly torn during a twisting injury of the knee?', 'Medial meniscus', 'Patellar ligament', 'Achilles tendon', 'Plantar aponeurosis', 'A'),
    ('anat-import-lower-limb-applied-clinical-27', 27, 'Which condition involves inflammation of the prepatellar bursa?', 'Prepatellar bursitis', 'Trochanteric bursitis', 'Olecranon bursitis', 'Subacromial bursitis', 'A'),
    ('anat-import-lower-limb-applied-clinical-28', 28, 'Which condition is characterized by a painful swelling behind the knee caused by fluid accumulation?', 'Baker''s cyst', 'Ganglion cyst of the wrist', 'Plantar fasciitis', 'Hallux valgus', 'A'),
    ('anat-import-lower-limb-applied-clinical-29', 29, 'Which nerve injury causes weakness of knee extension?', 'Femoral nerve', 'Obturator nerve', 'Tibial nerve', 'Common fibular nerve', 'A'),
    ('anat-import-lower-limb-applied-clinical-30', 30, 'Which nerve injury causes weakness of thigh adduction?', 'Femoral nerve', 'Obturator nerve', 'Tibial nerve', 'Deep fibular nerve', 'B'),
    ('anat-import-lower-limb-applied-clinical-31', 31, 'Which clinical condition involves compression of the tibial nerve within the tarsal tunnel?', 'Tarsal tunnel syndrome', 'Carpal tunnel syndrome', 'Cubital tunnel syndrome', 'Thoracic outlet syndrome', 'A'),
    ('anat-import-lower-limb-applied-clinical-32', 32, 'Which clinical condition is associated with abnormal lateral displacement of the patella?', 'Patellar instability', 'Plantar fasciitis', 'Sciatica', 'Achilles tendinitis', 'A'),
    ('anat-import-lower-limb-applied-clinical-33', 33, 'Which clinical condition involves degeneration of articular cartilage in the knee?', 'Osteoarthritis', 'Tendinitis', 'Bursitis', 'Neuralgia', 'A'),
    ('anat-import-lower-limb-applied-clinical-34', 34, 'Which condition involves inflammation of the joints due to deposition of urate crystals?', 'Gout', 'Osteoporosis', 'Plantar fasciitis', 'Sciatica', 'A'),
    ('anat-import-lower-limb-applied-clinical-35', 35, 'Which joint is commonly affected by gout in the lower limb?', 'First metatarsophalangeal joint', 'Hip joint only', 'Knee joint only', 'Ankle joint only', 'A'),
    ('anat-import-lower-limb-applied-clinical-36', 36, 'Which clinical condition involves abnormal widening of superficial veins in the lower limb?', 'Varicose veins', 'Deep vein thrombosis', 'Arterial stenosis', 'Lymphoedema', 'A'),
    ('anat-import-lower-limb-applied-clinical-37', 37, 'Which vein is commonly affected by varicosities in the lower limb?', 'Great saphenous vein', 'Femoral artery', 'Popliteal artery', 'Anterior tibial artery', 'A'),
    ('anat-import-lower-limb-applied-clinical-38', 38, 'Which condition involves formation of a blood clot in a deep vein?', 'Deep vein thrombosis', 'Varicose veins', 'Plantar fasciitis', 'Hallux valgus', 'A'),
    ('anat-import-lower-limb-applied-clinical-39', 39, 'Which serious complication can result from deep vein thrombosis?', 'Pulmonary embolism', 'Carpal tunnel syndrome', 'Wrist drop', 'Frozen shoulder', 'A'),
    ('anat-import-lower-limb-applied-clinical-40', 40, 'Which clinical condition involves narrowing of the arteries supplying the lower limbs?', 'Peripheral arterial disease', 'Varicose veins', 'Plantar fasciitis', 'Achilles tendinitis', 'A'),
    ('anat-import-lower-limb-applied-clinical-41', 41, 'Which symptom is commonly associated with peripheral arterial disease?', 'Intermittent claudication', 'Wrist drop', 'Shoulder stiffness', 'Finger numbness', 'A'),
    ('anat-import-lower-limb-applied-clinical-42', 42, 'Which condition involves increased pressure within a closed muscular compartment?', 'Compartment syndrome', 'Plantar fasciitis', 'Hallux valgus', 'Trochanteric bursitis', 'A'),
    ('anat-import-lower-limb-applied-clinical-43', 43, 'Which is a serious complication of acute compartment syndrome?', 'Muscle and nerve ischemia', 'Increased bone growth', 'Joint hypermobility', 'Increased venous return', 'A'),
    ('anat-import-lower-limb-applied-clinical-44', 44, 'Which fracture is commonly associated with a fall directly onto the knee?', 'Patellar fracture', 'Scaphoid fracture', 'Clavicular fracture', 'Humeral fracture', 'A'),
    ('anat-import-lower-limb-applied-clinical-45', 45, 'Which condition is characterized by pain and inflammation around the iliotibial band near the lateral femoral epicondyle?', 'Iliotibial band syndrome', 'Tarsal tunnel syndrome', 'Plantar fasciitis', 'Hallux rigidus', 'A'),
    ('anat-import-lower-limb-applied-clinical-46', 46, 'Which condition may occur following a fracture of the tibial shaft with significant soft tissue injury?', 'Acute compartment syndrome', 'Carpal tunnel syndrome', 'Erb palsy', 'Frozen shoulder', 'A'),
    ('anat-import-lower-limb-applied-clinical-47', 47, 'Which clinical condition is characterized by abnormal inward collapse of the medial longitudinal arch during weight-bearing?', 'Flexible flatfoot', 'Pes cavus', 'Hallux rigidus', 'Hammer toe', 'A'),
    ('anat-import-lower-limb-applied-clinical-48', 48, 'Which test is commonly used to assess the integrity of the Achilles tendon?', 'Thompson test', 'Lachman test', 'McMurray test', 'Phalen test', 'A'),
    ('anat-import-lower-limb-applied-clinical-49', 49, 'Which clinical condition is characterized by pain and tenderness along the medial border of the tibia during exercise?', 'Medial tibial stress syndrome', 'Carpal tunnel syndrome', 'Frozen shoulder', 'Tennis elbow', 'A'),
    ('anat-import-lower-limb-applied-clinical-50', 50, 'Which condition involves reduced bone density and increased fracture risk?', 'Osteoporosis', 'Osteoarthritis', 'Tendinitis', 'Bursitis', 'A')
),
upserted AS (
  INSERT INTO public.questions (seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text)
  SELECT q.seed_key, t.course_id, t.id, 'mcq_text', 'both', 'Intermediate', 'published', q.question_text
  FROM qdata q
  CROSS JOIN topic t
  ON CONFLICT (seed_key) DO UPDATE
    SET course_id = EXCLUDED.course_id,
        topic_id = EXCLUDED.topic_id,
        format = EXCLUDED.format,
        visibility = EXCLUDED.visibility,
        difficulty = EXCLUDED.difficulty,
        status = EXCLUDED.status,
        question_text = EXCLUDED.question_text,
        updated_at = now()
  RETURNING id, seed_key
),
opts AS (
  INSERT INTO public.question_options (question_id, label, option_text, sort_order)
  SELECT u.id, v.label, v.option_text, v.sort_order
  FROM upserted u
  JOIN qdata q ON q.seed_key = u.seed_key
  CROSS JOIN LATERAL (VALUES
    ('A', q.opt_a, 0),
    ('B', q.opt_b, 1),
    ('C', q.opt_c, 2),
    ('D', q.opt_d, 3)
  ) AS v (label, option_text, sort_order)
  ON CONFLICT (question_id, label) DO UPDATE
    SET option_text = EXCLUDED.option_text,
        sort_order = EXCLUDED.sort_order
  RETURNING question_id, label, id
)
INSERT INTO public.question_answer_keys (question_id, correct_option_id, correct_label, explanation)
SELECT
  u.id,
  o.id,
  q.correct_label,
  'Correct answer: ' || (CASE q.correct_label
    WHEN 'A' THEN q.opt_a
    WHEN 'B' THEN q.opt_b
    WHEN 'C' THEN q.opt_c
    WHEN 'D' THEN q.opt_d
  END) || '.'
FROM qdata q
JOIN upserted u ON u.seed_key = q.seed_key
JOIN opts o ON o.question_id = u.id AND o.label = q.correct_label
ON CONFLICT (question_id) DO UPDATE
  SET correct_option_id = EXCLUDED.correct_option_id,
      correct_label = EXCLUDED.correct_label,
      explanation = EXCLUDED.explanation,
      updated_at = now();

COMMIT;
