-- TestPilot Anatomy import: Upper Limb Muscles (50 questions)
-- Course: ANA 201 | Topic sort_order: 11 | Idempotent: safe to re-run.
-- Source message_id: 05982aa6-5164-4b34-a646-7aa8bed45bdb

BEGIN;

WITH course AS (
  SELECT id FROM public.courses WHERE code = 'ANA 201' LIMIT 1
),
topic AS (
  INSERT INTO public.topics (seed_key, course_id, title, sort_order)
  SELECT 'anat-import-topic-upper-limb-muscles', id, 'Upper Limb Muscles', 11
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
    ('anat-import-upper-limb-muscles-1', 1, 'Which muscle is primarily responsible for abduction of the arm from approximately 15 to 90 degrees?', 'Supraspinatus', 'Deltoid', 'Latissimus dorsi', 'Pectoralis major', 'B'),
    ('anat-import-upper-limb-muscles-2', 2, 'Which muscle initiates the first 15 degrees of arm abduction?', 'Deltoid', 'Supraspinatus', 'Infraspinatus', 'Teres major', 'B'),
    ('anat-import-upper-limb-muscles-3', 3, 'Which muscle is the most powerful flexor of the elbow?', 'Triceps brachii', 'Brachialis', 'Anconeus', 'Extensor carpi radialis', 'B'),
    ('anat-import-upper-limb-muscles-4', 4, 'Which muscle is primarily responsible for extension of the elbow?', 'Biceps brachii', 'Brachialis', 'Triceps brachii', 'Pronator teres', 'C'),
    ('anat-import-upper-limb-muscles-5', 5, 'Which muscle is the main supinator of the forearm when the elbow is flexed?', 'Pronator teres', 'Biceps brachii', 'Flexor carpi ulnaris', 'Palmaris longus', 'B'),
    ('anat-import-upper-limb-muscles-6', 6, 'Which muscle is located in the anterior compartment of the arm?', 'Triceps brachii', 'Biceps brachii', 'Anconeus', 'Extensor carpi ulnaris', 'B'),
    ('anat-import-upper-limb-muscles-7', 7, 'Which nerve supplies the biceps brachii?', 'Radial nerve', 'Median nerve', 'Musculocutaneous nerve', 'Ulnar nerve', 'C'),
    ('anat-import-upper-limb-muscles-8', 8, 'Which muscle forms the bulk of the posterior compartment of the arm?', 'Biceps brachii', 'Brachialis', 'Triceps brachii', 'Coracobrachialis', 'C'),
    ('anat-import-upper-limb-muscles-9', 9, 'Which muscle inserts into the radial tuberosity?', 'Brachialis', 'Biceps brachii', 'Triceps brachii', 'Pronator quadratus', 'B'),
    ('anat-import-upper-limb-muscles-10', 10, 'Which muscle is responsible for flexion and adduction of the arm at the shoulder?', 'Coracobrachialis', 'Infraspinatus', 'Teres minor', 'Supraspinatus', 'A'),
    ('anat-import-upper-limb-muscles-11', 11, 'Which group of muscles forms the rotator cuff?', 'Deltoid, biceps, triceps and teres major', 'Supraspinatus, infraspinatus, teres minor and subscapularis', 'Pectoralis major, minor, deltoid and latissimus dorsi', 'Biceps, brachialis, coracobrachialis and triceps', 'B'),
    ('anat-import-upper-limb-muscles-12', 12, 'Which rotator cuff muscle medially rotates the arm?', 'Infraspinatus', 'Teres minor', 'Subscapularis', 'Supraspinatus', 'C'),
    ('anat-import-upper-limb-muscles-13', 13, 'Which rotator cuff muscle laterally rotates the arm?', 'Subscapularis', 'Infraspinatus', 'Pectoralis major', 'Latissimus dorsi', 'B'),
    ('anat-import-upper-limb-muscles-14', 14, 'Which muscle is primarily responsible for protraction of the scapula?', 'Rhomboid major', 'Serratus anterior', 'Trapezius', 'Levator scapulae', 'B'),
    ('anat-import-upper-limb-muscles-15', 15, 'Which muscle is commonly known as the boxing muscle?', 'Trapezius', 'Serratus anterior', 'Rhomboid minor', 'Teres major', 'B'),
    ('anat-import-upper-limb-muscles-16', 16, 'Which nerve supplies the serratus anterior?', 'Axillary nerve', 'Long thoracic nerve', 'Radial nerve', 'Suprascapular nerve', 'B'),
    ('anat-import-upper-limb-muscles-17', 17, 'Which muscle elevates the scapula?', 'Pectoralis major', 'Levator scapulae', 'Serratus anterior', 'Latissimus dorsi', 'B'),
    ('anat-import-upper-limb-muscles-18', 18, 'Which muscle is the largest muscle of the posterior trunk and helps extend and adduct the arm?', 'Teres minor', 'Latissimus dorsi', 'Supraspinatus', 'Rhomboid minor', 'B'),
    ('anat-import-upper-limb-muscles-19', 19, 'Which muscle is primarily responsible for flexion of the shoulder joint?', 'Posterior deltoid', 'Anterior deltoid', 'Infraspinatus', 'Teres minor', 'B'),
    ('anat-import-upper-limb-muscles-20', 20, 'Which muscle produces powerful adduction and medial rotation of the arm?', 'Pectoralis major', 'Supraspinatus', 'Teres minor', 'Infraspinatus', 'A'),
    ('anat-import-upper-limb-muscles-21', 21, 'Which muscle is located deep to pectoralis major?', 'Deltoid', 'Pectoralis minor', 'Biceps brachii', 'Coracobrachialis', 'B'),
    ('anat-import-upper-limb-muscles-22', 22, 'Which muscle attaches to the coracoid process and helps stabilize the scapula?', 'Pectoralis minor', 'Triceps brachii', 'Brachialis', 'Teres major', 'A'),
    ('anat-import-upper-limb-muscles-23', 23, 'Which muscle is responsible for flexion of the wrist and adduction of the hand?', 'Flexor carpi radialis', 'Flexor carpi ulnaris', 'Extensor carpi radialis longus', 'Extensor carpi ulnaris', 'B'),
    ('anat-import-upper-limb-muscles-24', 24, 'Which muscle flexes and abducts the wrist?', 'Flexor carpi radialis', 'Flexor carpi ulnaris', 'Extensor carpi ulnaris', 'Palmaris longus', 'A'),
    ('anat-import-upper-limb-muscles-25', 25, 'Which muscle extends the wrist and abducts the hand?', 'Flexor carpi ulnaris', 'Extensor carpi radialis longus', 'Pronator teres', 'Flexor digitorum superficialis', 'B'),
    ('anat-import-upper-limb-muscles-26', 26, 'Which muscle is responsible for pronation of the forearm?', 'Supinator', 'Pronator teres', 'Biceps brachii', 'Brachialis', 'B'),
    ('anat-import-upper-limb-muscles-27', 27, 'Which muscle assists in pronation of the forearm?', 'Pronator quadratus', 'Supinator', 'Biceps brachii', 'Triceps brachii', 'A'),
    ('anat-import-upper-limb-muscles-28', 28, 'Which muscle is responsible for supination of the forearm when the elbow is extended?', 'Pronator teres', 'Supinator', 'Flexor carpi ulnaris', 'Palmaris longus', 'B'),
    ('anat-import-upper-limb-muscles-29', 29, 'Which muscle flexes the distal interphalangeal joints of the fingers?', 'Flexor digitorum superficialis', 'Flexor digitorum profundus', 'Extensor digitorum', 'Lumbricals', 'B'),
    ('anat-import-upper-limb-muscles-30', 30, 'Which muscle flexes the proximal interphalangeal joints of the fingers?', 'Flexor digitorum superficialis', 'Flexor digitorum profundus', 'Extensor indicis', 'Abductor digiti minimi', 'A'),
    ('anat-import-upper-limb-muscles-31', 31, 'Which muscle extends the fingers at the metacarpophalangeal joints?', 'Flexor digitorum profundus', 'Extensor digitorum', 'Lumbricals', 'Palmar interossei', 'B'),
    ('anat-import-upper-limb-muscles-32', 32, 'Which intrinsic hand muscles abduct the fingers?', 'Palmar interossei', 'Dorsal interossei', 'Lumbricals', 'Thenar muscles', 'B'),
    ('anat-import-upper-limb-muscles-33', 33, 'Which intrinsic hand muscles adduct the fingers?', 'Dorsal interossei', 'Palmar interossei', 'Lumbricals', 'Thenar muscles', 'B'),
    ('anat-import-upper-limb-muscles-34', 34, 'Which muscles are responsible for opposition of the thumb?', 'Hypothenar muscles', 'Thenar muscles', 'Lumbricals', 'Interossei', 'B'),
    ('anat-import-upper-limb-muscles-35', 35, 'Which muscle is primarily responsible for opposition of the thumb?', 'Adductor pollicis', 'Opponens pollicis', 'Flexor pollicis longus', 'Extensor pollicis longus', 'B'),
    ('anat-import-upper-limb-muscles-36', 36, 'Which muscle abducts the thumb?', 'Abductor pollicis brevis', 'Adductor pollicis', 'Flexor pollicis longus', 'Opponens pollicis', 'A'),
    ('anat-import-upper-limb-muscles-37', 37, 'Which muscle adducts the thumb?', 'Abductor pollicis brevis', 'Adductor pollicis', 'Opponens pollicis', 'Extensor pollicis brevis', 'B'),
    ('anat-import-upper-limb-muscles-38', 38, 'Which muscle forms the thenar eminence?', 'Muscles of the little finger', 'Muscles of the thumb', 'Dorsal interossei', 'Lumbricals', 'B'),
    ('anat-import-upper-limb-muscles-39', 39, 'Which muscle forms the hypothenar eminence?', 'Muscles of the thumb', 'Muscles of the little finger', 'Flexor digitorum profundus', 'Extensor digitorum', 'B'),
    ('anat-import-upper-limb-muscles-40', 40, 'Which muscle flexes the thumb at the interphalangeal joint?', 'Flexor pollicis longus', 'Extensor pollicis longus', 'Abductor pollicis longus', 'Opponens pollicis', 'A'),
    ('anat-import-upper-limb-muscles-41', 41, 'Which muscle extends the thumb at the interphalangeal joint?', 'Flexor pollicis brevis', 'Extensor pollicis longus', 'Adductor pollicis', 'Opponens pollicis', 'B'),
    ('anat-import-upper-limb-muscles-42', 42, 'Which muscle is located in the posterior compartment of the forearm?', 'Flexor digitorum superficialis', 'Extensor digitorum', 'Pronator teres', 'Flexor carpi radialis', 'B'),
    ('anat-import-upper-limb-muscles-43', 43, 'Which muscle is supplied by the axillary nerve?', 'Deltoid', 'Biceps brachii', 'Brachialis', 'Pronator teres', 'A'),
    ('anat-import-upper-limb-muscles-44', 44, 'Which muscle is supplied by the radial nerve?', 'Biceps brachii', 'Triceps brachii', 'Coracobrachialis', 'Pronator quadratus', 'B'),
    ('anat-import-upper-limb-muscles-45', 45, 'Which muscle assists in flexion of the elbow and supination of the forearm?', 'Biceps brachii', 'Triceps brachii', 'Extensor digitorum', 'Anconeus', 'A'),
    ('anat-import-upper-limb-muscles-46', 46, 'Which muscle is the principal muscle responsible for flexion of the elbow regardless of forearm position?', 'Brachialis', 'Triceps brachii', 'Supinator', 'Extensor carpi radialis', 'A'),
    ('anat-import-upper-limb-muscles-47', 47, 'Which muscle attaches to the olecranon process of the ulna?', 'Biceps brachii', 'Triceps brachii', 'Brachialis', 'Coracobrachialis', 'B'),
    ('anat-import-upper-limb-muscles-48', 48, 'Which muscle is responsible for retraction of the scapula?', 'Serratus anterior', 'Rhomboid major', 'Pectoralis minor', 'Subclavius', 'B'),
    ('anat-import-upper-limb-muscles-49', 49, 'Which muscle helps rotate the scapula upward during overhead arm movement?', 'Upper and lower fibres of trapezius', 'Biceps brachii', 'Brachialis', 'Pronator teres', 'A'),
    ('anat-import-upper-limb-muscles-50', 50, 'Which muscle is commonly used as a landmark for identifying the quadrangular space of the shoulder?', 'Teres minor', 'Pectoralis major', 'Biceps brachii', 'Pronator teres', 'A')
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
