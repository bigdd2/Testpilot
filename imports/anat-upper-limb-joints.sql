-- TestPilot Anatomy import: Upper Limb Joints (50 questions)
-- Course: ANA 201 | Topic slug: upper-limb-joints | Topic sort_order: 14 | Idempotent: safe to re-run.
-- Source message_id: e5161f8d-028d-490f-aa00-d9f42a3900ab

BEGIN;

WITH course AS (
  SELECT id FROM public.courses WHERE code = 'ANA 201' LIMIT 1
),
topic AS (
  INSERT INTO public.topics (seed_key, course_id, title, sort_order)
  SELECT 'anat-import-topic-upper-limb-joints', id, 'Upper Limb Joints', 14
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
    ('anat-import-upper-limb-joints-1', 1, 'Which type of joint is the shoulder joint?', 'Hinge', 'Ball-and-socket', 'Pivot', 'Saddle', 'B'),
    ('anat-import-upper-limb-joints-2', 2, 'Which bones form the shoulder joint?', 'Scapula and clavicle', 'Humerus and scapula', 'Humerus and radius', 'Clavicle and sternum', 'B'),
    ('anat-import-upper-limb-joints-3', 3, 'Which structure deepens the glenoid cavity?', 'Articular disc', 'Glenoid labrum', 'Joint capsule', 'Coracoacromial ligament', 'B'),
    ('anat-import-upper-limb-joints-4', 4, 'Which type of joint is the elbow joint?', 'Ball-and-socket', 'Hinge', 'Saddle', 'Pivot', 'B'),
    ('anat-import-upper-limb-joints-5', 5, 'Which bones participate in the elbow joint?', 'Humerus, radius and ulna', 'Radius and ulna only', 'Humerus and scapula', 'Radius and carpals', 'A'),
    ('anat-import-upper-limb-joints-6', 6, 'Which ligament stabilizes the medial side of the elbow joint?', 'Radial collateral ligament', 'Ulnar collateral ligament', 'Annular ligament', 'Coracohumeral ligament', 'B'),
    ('anat-import-upper-limb-joints-7', 7, 'Which ligament surrounds the head of the radius?', 'Annular ligament', 'Ulnar collateral ligament', 'Coracoclavicular ligament', 'Transverse humeral ligament', 'A'),
    ('anat-import-upper-limb-joints-8', 8, 'Which type of joint is the proximal radioulnar joint?', 'Hinge', 'Pivot', 'Saddle', 'Plane', 'B'),
    ('anat-import-upper-limb-joints-9', 9, 'Which movement occurs at the proximal radioulnar joint?', 'Flexion', 'Extension', 'Pronation and supination', 'Abduction', 'C'),
    ('anat-import-upper-limb-joints-10', 10, 'Which type of joint is the wrist joint?', 'Hinge', 'Condyloid', 'Pivot', 'Saddle', 'B'),
    ('anat-import-upper-limb-joints-11', 11, 'Which bones directly articulate with the radius at the wrist joint?', 'Scaphoid and lunate', 'Pisiform and hamate', 'Capitate and trapezium', 'Trapezoid and hamate', 'A'),
    ('anat-import-upper-limb-joints-12', 12, 'Which bone does not directly articulate with the distal radius at the wrist joint?', 'Scaphoid', 'Lunate', 'Triquetrum', 'Both B and C', 'C'),
    ('anat-import-upper-limb-joints-13', 13, 'Which type of joint is the first carpometacarpal joint?', 'Hinge', 'Saddle', 'Pivot', 'Ball-and-socket', 'B'),
    ('anat-import-upper-limb-joints-14', 14, 'Which movement is especially important at the first carpometacarpal joint?', 'Opposition', 'Supination', 'Elbow extension', 'Wrist circumduction', 'A'),
    ('anat-import-upper-limb-joints-15', 15, 'Which carpal bone articulates with the first metacarpal?', 'Capitate', 'Trapezium', 'Hamate', 'Lunate', 'B'),
    ('anat-import-upper-limb-joints-16', 16, 'Which type of joint is found between most carpal bones?', 'Hinge', 'Plane synovial', 'Pivot', 'Saddle', 'B'),
    ('anat-import-upper-limb-joints-17', 17, 'Which joints connect the metacarpals to the proximal phalanges?', 'Interphalangeal joints', 'Metacarpophalangeal joints', 'Radiocarpal joints', 'Carpometacarpal joints', 'B'),
    ('anat-import-upper-limb-joints-18', 18, 'What type of joints are the metacarpophalangeal joints?', 'Hinge', 'Condyloid', 'Pivot', 'Plane', 'B'),
    ('anat-import-upper-limb-joints-19', 19, 'Which type of joints are the interphalangeal joints of the fingers?', 'Hinge', 'Saddle', 'Pivot', 'Ball-and-socket', 'A'),
    ('anat-import-upper-limb-joints-20', 20, 'Which ligament helps stabilize the metacarpophalangeal joints?', 'Annular ligament', 'Collateral ligaments', 'Coracoclavicular ligament', 'Transverse humeral ligament', 'B'),
    ('anat-import-upper-limb-joints-21', 21, 'Which joint connects the clavicle to the sternum?', 'Acromioclavicular joint', 'Sternoclavicular joint', 'Glenohumeral joint', 'Scapulothoracic joint', 'B'),
    ('anat-import-upper-limb-joints-22', 22, 'What type of joint is the sternoclavicular joint?', 'Saddle', 'Hinge', 'Pivot', 'Ball-and-socket', 'A'),
    ('anat-import-upper-limb-joints-23', 23, 'Which structure separates the articular surfaces of the sternoclavicular joint?', 'Glenoid labrum', 'Articular disc', 'Annular ligament', 'Meniscus', 'B'),
    ('anat-import-upper-limb-joints-24', 24, 'Which bones form the acromioclavicular joint?', 'Clavicle and sternum', 'Acromion and clavicle', 'Scapula and humerus', 'Humerus and radius', 'B'),
    ('anat-import-upper-limb-joints-25', 25, 'What type of joint is the acromioclavicular joint?', 'Plane synovial', 'Hinge', 'Pivot', 'Saddle', 'A'),
    ('anat-import-upper-limb-joints-26', 26, 'Which ligament provides important support to the acromioclavicular joint?', 'Coracoclavicular ligament', 'Annular ligament', 'Ulnar collateral ligament', 'Radial collateral ligament', 'A'),
    ('anat-import-upper-limb-joints-27', 27, 'Which ligament connects the coracoid process to the clavicle?', 'Coracohumeral ligament', 'Coracoclavicular ligament', 'Transverse humeral ligament', 'Glenohumeral ligament', 'B'),
    ('anat-import-upper-limb-joints-28', 28, 'Which ligament helps prevent superior displacement of the humeral head?', 'Coracoacromial ligament', 'Annular ligament', 'Ulnar collateral ligament', 'Radial collateral ligament', 'A'),
    ('anat-import-upper-limb-joints-29', 29, 'Which structure forms a protective arch above the shoulder joint?', 'Coracoacromial arch', 'Glenoid labrum', 'Annular ligament', 'Acromioclavicular disc', 'A'),
    ('anat-import-upper-limb-joints-30', 30, 'Which movement is permitted by the shoulder joint?', 'Flexion only', 'Extension only', 'Circumduction', 'No rotation', 'C'),
    ('anat-import-upper-limb-joints-31', 31, 'Which movement decreases the angle between the arm and forearm?', 'Extension', 'Flexion', 'Abduction', 'Supination', 'B'),
    ('anat-import-upper-limb-joints-32', 32, 'Which movement increases the angle at the elbow?', 'Flexion', 'Extension', 'Pronation', 'Opposition', 'B'),
    ('anat-import-upper-limb-joints-33', 33, 'Which joint permits the rotation of the radius around the ulna?', 'Radiocarpal joint', 'Proximal radioulnar joint', 'Glenohumeral joint', 'Acromioclavicular joint', 'B'),
    ('anat-import-upper-limb-joints-34', 34, 'Which ligament connects the distal radius and ulna?', 'Distal radioulnar ligaments', 'Coracoclavicular ligament', 'Annular ligament', 'Glenohumeral ligament', 'A'),
    ('anat-import-upper-limb-joints-35', 35, 'Which joint is responsible for the articulation between the humeral trochlea and the ulna?', 'Humeroulnar joint', 'Humeroradial joint', 'Radiocarpal joint', 'Proximal radioulnar joint', 'A'),
    ('anat-import-upper-limb-joints-36', 36, 'Which joint is formed between the capitulum of the humerus and the head of the radius?', 'Humeroulnar joint', 'Humeroradial joint', 'Radiocarpal joint', 'Distal radioulnar joint', 'B'),
    ('anat-import-upper-limb-joints-37', 37, 'Which movement occurs when the palm faces anteriorly in anatomical position?', 'Pronation', 'Supination', 'Flexion', 'Adduction', 'B'),
    ('anat-import-upper-limb-joints-38', 38, 'Which movement causes the palm to face posteriorly from anatomical position?', 'Supination', 'Pronation', 'Extension', 'Abduction', 'B'),
    ('anat-import-upper-limb-joints-39', 39, 'Which joint is most commonly dislocated in the upper limb?', 'Elbow joint', 'Shoulder joint', 'Wrist joint', 'Sternoclavicular joint', 'B'),
    ('anat-import-upper-limb-joints-40', 40, 'Which part of the shoulder joint capsule is relatively weak?', 'Superior part', 'Inferior part', 'Anterior superior part', 'Posterior superior part', 'B'),
    ('anat-import-upper-limb-joints-41', 41, 'Which rotator cuff muscle helps stabilize the shoulder joint?', 'Supraspinatus', 'Biceps brachii', 'Brachialis', 'Triceps brachii', 'A'),
    ('anat-import-upper-limb-joints-42', 42, 'Which tendon passes through the intertubercular groove of the humerus?', 'Long head of biceps brachii', 'Short head of biceps brachii', 'Triceps brachii', 'Brachialis', 'A'),
    ('anat-import-upper-limb-joints-43', 43, 'Which joint connects the radius to the proximal carpal row?', 'Elbow joint', 'Radiocarpal joint', 'Carpometacarpal joint', 'Interphalangeal joint', 'B'),
    ('anat-import-upper-limb-joints-44', 44, 'Which joint allows the thumb to oppose the other fingers?', 'First carpometacarpal joint', 'Radiocarpal joint', 'Elbow joint', 'Distal radioulnar joint', 'A'),
    ('anat-import-upper-limb-joints-45', 45, 'Which structure reinforces the anterior aspect of the shoulder joint capsule?', 'Glenohumeral ligaments', 'Annular ligament', 'Ulnar collateral ligament', 'Radial collateral ligament', 'A'),
    ('anat-import-upper-limb-joints-46', 46, 'Which joint permits flexion and extension of the fingers?', 'Interphalangeal joint', 'Acromioclavicular joint', 'Sternoclavicular joint', 'Proximal radioulnar joint', 'A'),
    ('anat-import-upper-limb-joints-47', 47, 'Which joint is involved in the movement of the little finger at its base?', 'Fifth carpometacarpal joint', 'First carpometacarpal joint', 'Sternoclavicular joint', 'Glenohumeral joint', 'A'),
    ('anat-import-upper-limb-joints-48', 48, 'Which structure helps stabilize the distal radioulnar joint?', 'Articular disc of the triangular fibrocartilage complex', 'Glenoid labrum', 'Coracoacromial ligament', 'Annular ligament only', 'A'),
    ('anat-import-upper-limb-joints-49', 49, 'What type of joint is the intercarpal joint?', 'Plane synovial', 'Hinge', 'Pivot', 'Saddle', 'A'),
    ('anat-import-upper-limb-joints-50', 50, 'Which movement combines flexion, extension, abduction and adduction?', 'Circumduction', 'Pronation', 'Supination', 'Opposition', 'A')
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
