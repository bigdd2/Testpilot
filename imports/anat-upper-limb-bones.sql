-- TestPilot import: Human Anatomy (ANA 201) - Upper Limb Bones (50 questions)
-- Idempotent: safe to re-run. Upserts by seed_key / (question_id, label) / question_id.

BEGIN;

WITH course AS (
  SELECT id
  FROM public.courses
  WHERE code = 'ANA 201'
),
topic AS (
  INSERT INTO public.topics (seed_key, course_id, title, sort_order)
  SELECT 'anat-import-topic-upper-limb-bones', course.id, 'Upper Limb Bones', 10
  FROM course
  ON CONFLICT (seed_key) DO UPDATE
    SET title = EXCLUDED.title,
        sort_order = EXCLUDED.sort_order
  RETURNING id
),
qdata (seed_key, num, question_text, opt_a, opt_b, opt_c, opt_d, correct_label) AS (
  VALUES
    ('anat-import-upper-limb-bones-1', 1, 'Which bone forms the anterior part of the shoulder girdle?', 'Scapula', 'Clavicle', 'Humerus', 'Sternum', 'B'),
    ('anat-import-upper-limb-bones-2', 2, 'Which part of the scapula articulates with the head of the humerus?', 'Acromion', 'Coracoid process', 'Glenoid cavity', 'Spine', 'C'),
    ('anat-import-upper-limb-bones-3', 3, 'Which bone is commonly known as the collarbone?', 'Scapula', 'Clavicle', 'Humerus', 'Radius', 'B'),
    ('anat-import-upper-limb-bones-4', 4, 'Which bone is the longest bone in the upper limb?', 'Radius', 'Ulna', 'Humerus', 'Clavicle', 'C'),
    ('anat-import-upper-limb-bones-5', 5, 'The head of the humerus articulates with which structure?', 'Acromion', 'Glenoid cavity', 'Coracoid process', 'Olecranon', 'B'),
    ('anat-import-upper-limb-bones-6', 6, 'Which part of the humerus articulates with the head of the radius?', 'Trochlea', 'Capitulum', 'Greater tubercle', 'Medial epicondyle', 'B'),
    ('anat-import-upper-limb-bones-7', 7, 'Which part of the humerus articulates with the trochlear notch of the ulna?', 'Capitulum', 'Trochlea', 'Deltoid tuberosity', 'Anatomical neck', 'B'),
    ('anat-import-upper-limb-bones-8', 8, 'Which bone is located on the lateral side of the forearm in anatomical position?', 'Ulna', 'Radius', 'Humerus', 'Scaphoid', 'B'),
    ('anat-import-upper-limb-bones-9', 9, 'Which bone is located on the medial side of the forearm in anatomical position?', 'Radius', 'Ulna', 'Humerus', 'Trapezium', 'B'),
    ('anat-import-upper-limb-bones-10', 10, 'Which structure of the ulna forms the point of the elbow?', 'Coronoid process', 'Olecranon process', 'Styloid process', 'Radial notch', 'B'),
    ('anat-import-upper-limb-bones-11', 11, 'How many carpal bones are present in one human wrist?', '5', '6', '7', '8', 'D'),
    ('anat-import-upper-limb-bones-12', 12, 'How many metacarpal bones are present in one hand?', '4', '5', '6', '8', 'B'),
    ('anat-import-upper-limb-bones-13', 13, 'How many phalanges are present in the thumb?', '1', '2', '3', '4', 'B'),
    ('anat-import-upper-limb-bones-14', 14, 'How many phalanges are present in each of the other four fingers?', '1', '2', '3', '4', 'C'),
    ('anat-import-upper-limb-bones-15', 15, 'Which carpal bone is most commonly fractured?', 'Lunate', 'Scaphoid', 'Pisiform', 'Trapezoid', 'B'),
    ('anat-import-upper-limb-bones-16', 16, 'Which carpal bone is located in the proximal row on the lateral side?', 'Pisiform', 'Triquetrum', 'Scaphoid', 'Lunate', 'C'),
    ('anat-import-upper-limb-bones-17', 17, 'Which carpal bone is shaped like a pea?', 'Hamate', 'Pisiform', 'Capitate', 'Trapezium', 'B'),
    ('anat-import-upper-limb-bones-18', 18, 'Which carpal bone articulates with the first metacarpal?', 'Trapezium', 'Trapezoid', 'Capitate', 'Hamate', 'A'),
    ('anat-import-upper-limb-bones-19', 19, 'Which carpal bone is the largest?', 'Scaphoid', 'Capitate', 'Lunate', 'Pisiform', 'B'),
    ('anat-import-upper-limb-bones-20', 20, 'Which structure projects from the posterior surface of the scapula?', 'Coracoid process', 'Spine of scapula', 'Glenoid cavity', 'Subscapular fossa', 'B'),
    ('anat-import-upper-limb-bones-21', 21, 'The acromion process articulates with which bone?', 'Humerus', 'Radius', 'Clavicle', 'Ulna', 'C'),
    ('anat-import-upper-limb-bones-22', 22, 'Which end of the clavicle articulates with the manubrium of the sternum?', 'Acromial end', 'Sternal end', 'Lateral end', 'Posterior end', 'B'),
    ('anat-import-upper-limb-bones-23', 23, 'Which end of the clavicle articulates with the acromion?', 'Sternal end', 'Medial end', 'Acromial end', 'Inferior end', 'C'),
    ('anat-import-upper-limb-bones-24', 24, 'Which feature of the humerus provides attachment for the deltoid muscle?', 'Radial groove', 'Deltoid tuberosity', 'Capitulum', 'Olecranon fossa', 'B'),
    ('anat-import-upper-limb-bones-25', 25, 'Which depression on the posterior humerus receives the olecranon during elbow extension?', 'Coronoid fossa', 'Radial fossa', 'Olecranon fossa', 'Glenoid fossa', 'C'),
    ('anat-import-upper-limb-bones-26', 26, 'Which depression on the anterior humerus receives the coronoid process during elbow flexion?', 'Olecranon fossa', 'Coronoid fossa', 'Radial groove', 'Intertubercular groove', 'B'),
    ('anat-import-upper-limb-bones-27', 27, 'Which structure separates the greater and lesser tubercles of the humerus?', 'Radial groove', 'Intertubercular sulcus', 'Deltoid tuberosity', 'Surgical neck', 'B'),
    ('anat-import-upper-limb-bones-28', 28, 'Which part of the humerus is commonly fractured and associated with injury to the axillary nerve?', 'Medial epicondyle', 'Surgical neck', 'Capitulum', 'Trochlea', 'B'),
    ('anat-import-upper-limb-bones-29', 29, 'Which nerve is particularly vulnerable in a fracture of the midshaft of the humerus?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Axillary nerve', 'C'),
    ('anat-import-upper-limb-bones-30', 30, 'Which part of the radius articulates with the carpal bones?', 'Head', 'Neck', 'Distal end', 'Radial tuberosity', 'C'),
    ('anat-import-upper-limb-bones-31', 31, 'Which structure of the radius articulates with the capitulum of the humerus?', 'Radial head', 'Radial tuberosity', 'Styloid process', 'Ulnar notch', 'A'),
    ('anat-import-upper-limb-bones-32', 32, 'Which process is found at the distal end of the radius?', 'Olecranon process', 'Radial styloid process', 'Coronoid process', 'Coracoid process', 'B'),
    ('anat-import-upper-limb-bones-33', 33, 'Which structure of the ulna articulates with the radius at the proximal radioulnar joint?', 'Trochlear notch', 'Radial notch', 'Olecranon', 'Styloid process', 'B'),
    ('anat-import-upper-limb-bones-34', 34, 'Which bone has a prominent medial epicondyle?', 'Radius', 'Ulna', 'Humerus', 'Scaphoid', 'C'),
    ('anat-import-upper-limb-bones-35', 35, 'Which carpal bone is found in the distal row and articulates with the first metacarpal?', 'Lunate', 'Trapezium', 'Scaphoid', 'Pisiform', 'B'),
    ('anat-import-upper-limb-bones-36', 36, 'Which carpal bone contains a hook-like projection?', 'Hamate', 'Lunate', 'Scaphoid', 'Capitate', 'A'),
    ('anat-import-upper-limb-bones-37', 37, 'Which carpal bone is located centrally in the distal row?', 'Pisiform', 'Capitate', 'Triquetrum', 'Lunate', 'B'),
    ('anat-import-upper-limb-bones-38', 38, 'Which bones form the skeletal framework of the palm?', 'Carpals', 'Metacarpals', 'Phalanges', 'Tarsals', 'B'),
    ('anat-import-upper-limb-bones-39', 39, 'Which part of the scapula forms the roof of the shoulder?', 'Glenoid cavity', 'Acromion', 'Subscapular fossa', 'Inferior angle', 'B'),
    ('anat-import-upper-limb-bones-40', 40, 'Which surface of the scapula contains the subscapular fossa?', 'Posterior surface', 'Anterior surface', 'Lateral border', 'Superior border', 'B'),
    ('anat-import-upper-limb-bones-41', 41, 'Which bone forms the medial border of the forearm in anatomical position?', 'Radius', 'Ulna', 'Humerus', 'Clavicle', 'B'),
    ('anat-import-upper-limb-bones-42', 42, 'Which bone forms the lateral border of the forearm in anatomical position?', 'Ulna', 'Radius', 'Humerus', 'Scapula', 'B'),
    ('anat-import-upper-limb-bones-43', 43, 'Which part of the humerus is associated with the attachment of the common flexor tendon?', 'Lateral epicondyle', 'Medial epicondyle', 'Greater tubercle', 'Capitulum', 'B'),
    ('anat-import-upper-limb-bones-44', 44, 'Which part of the humerus is associated with the common extensor tendon?', 'Medial epicondyle', 'Lateral epicondyle', 'Lesser tubercle', 'Trochlea', 'B'),
    ('anat-import-upper-limb-bones-45', 45, 'Which carpal bone articulates directly with the ulna at the wrist?', 'Scaphoid', 'Lunate', 'None directly', 'Capitate', 'C'),
    ('anat-import-upper-limb-bones-46', 46, 'How many bones are present in the entire skeleton of one hand?', '24', '25', '27', '30', 'C'),
    ('anat-import-upper-limb-bones-47', 47, 'Which structure of the humerus is located between the greater and lesser tubercles?', 'Radial groove', 'Intertubercular groove', 'Olecranon fossa', 'Coronoid fossa', 'B'),
    ('anat-import-upper-limb-bones-48', 48, 'Which bone contains the trochlear notch?', 'Radius', 'Ulna', 'Humerus', 'Scaphoid', 'B'),
    ('anat-import-upper-limb-bones-49', 49, 'Which part of the ulna articulates with the trochlea of the humerus?', 'Radial notch', 'Trochlear notch', 'Styloid process', 'Head of ulna', 'B'),
    ('anat-import-upper-limb-bones-50', 50, 'Which of the following bones belongs to the proximal row of carpal bones?', 'Trapezium', 'Capitate', 'Lunate', 'Hamate', 'C')
),
upserted AS (
  INSERT INTO public.questions (
    seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text
  )
  SELECT
    q.seed_key,
    course.id,
    topic.id,
    'mcq_text',
    'both',
    'Intermediate',
    'published',
    q.question_text
  FROM qdata AS q
  CROSS JOIN course
  CROSS JOIN topic
  ON CONFLICT (seed_key) DO UPDATE
    SET course_id = EXCLUDED.course_id,
        topic_id = EXCLUDED.topic_id,
        question_text = EXCLUDED.question_text,
        format = EXCLUDED.format,
        visibility = EXCLUDED.visibility,
        difficulty = EXCLUDED.difficulty,
        status = EXCLUDED.status,
        updated_at = now()
  RETURNING id, seed_key
),
opts AS (
  INSERT INTO public.question_options (question_id, label, option_text, sort_order)
  SELECT u.id, v.label, v.option_text, v.sort_order
  FROM upserted AS u
  JOIN qdata AS q ON q.seed_key = u.seed_key
  CROSS JOIN LATERAL (
    VALUES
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
INSERT INTO public.question_answer_keys (
  question_id, correct_option_id, correct_label, explanation
)
SELECT
  o.question_id,
  o.id,
  q.correct_label,
  'Correct answer: ' ||
    CASE q.correct_label
      WHEN 'A' THEN q.opt_a
      WHEN 'B' THEN q.opt_b
      WHEN 'C' THEN q.opt_c
      ELSE q.opt_d
    END || '.'
FROM opts AS o
JOIN upserted AS u ON u.id = o.question_id
JOIN qdata AS q ON q.seed_key = u.seed_key
WHERE o.label = q.correct_label
ON CONFLICT (question_id) DO UPDATE
  SET correct_option_id = EXCLUDED.correct_option_id,
      correct_label = EXCLUDED.correct_label,
      explanation = EXCLUDED.explanation,
      updated_at = now();

COMMIT;
