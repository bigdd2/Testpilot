-- TestPilot import: Human Anatomy (ANA 201)
-- Topic: Upper Limb Applied and Clinical Anatomy (upper-limb-applied-clinical, sort_order 15)
-- 50 MCQs. Idempotent: safe to re-run (upserts by seed_key / unique keys).
-- Creates the ANA 201 course only if no course with that code exists yet.

begin;

insert into public.courses (seed_key, code, title, description, difficulty, status)
select
  'anat-import-course-ana-201',
  'ANA 201',
  'Human Anatomy',
  'Human anatomy.',
  'Intermediate',
  'published'
where not exists (select 1 from public.courses where code = 'ANA 201');

with course as (
  select id
  from public.courses
  where code = 'ANA 201'
  order by created_at asc
  limit 1
),
topic as (
  insert into public.topics (seed_key, course_id, title, description, sort_order)
  select
    'anat-import-topic-upper-limb-applied-clinical',
    course.id,
    'Upper Limb Applied and Clinical Anatomy',
    'Applied and clinical anatomy of the upper limb.',
    15
  from course
  on conflict (seed_key) do update set
    course_id = excluded.course_id,
    title = excluded.title,
    description = excluded.description,
    sort_order = excluded.sort_order,
    updated_at = now()
  returning id, course_id
),
qdata (num, seed_key, question_text, option_a, option_b, option_c, option_d, correct_label, explanation) as (
  values
    (1, 'anat-import-upper-limb-applied-clinical-1', 'Which nerve injury commonly produces wrist drop?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Axillary nerve', 'B', 'Correct answer: B. Radial nerve'),
    (2, 'anat-import-upper-limb-applied-clinical-2', 'Which condition is associated with compression of the median nerve at the wrist?', 'Cubital tunnel syndrome', 'Carpal tunnel syndrome', 'Erb palsy', 'Klumpke palsy', 'B', 'Correct answer: B. Carpal tunnel syndrome'),
    (3, 'anat-import-upper-limb-applied-clinical-3', 'Which nerve injury commonly produces winging of the scapula?', 'Axillary nerve', 'Long thoracic nerve', 'Radial nerve', 'Median nerve', 'B', 'Correct answer: B. Long thoracic nerve'),
    (4, 'anat-import-upper-limb-applied-clinical-4', 'Which nerve is commonly injured in a fracture of the surgical neck of the humerus?', 'Radial nerve', 'Axillary nerve', 'Median nerve', 'Ulnar nerve', 'B', 'Correct answer: B. Axillary nerve'),
    (5, 'anat-import-upper-limb-applied-clinical-5', 'What is the most common direction of shoulder dislocation?', 'Superior', 'Inferior', 'Anterior', 'Posterior', 'C', 'Correct answer: C. Anterior'),
    (6, 'anat-import-upper-limb-applied-clinical-6', 'Which nerve is at risk in an anterior dislocation of the shoulder?', 'Axillary nerve', 'Ulnar nerve', 'Median nerve', 'Musculocutaneous nerve', 'A', 'Correct answer: A. Axillary nerve'),
    (7, 'anat-import-upper-limb-applied-clinical-7', 'Which bone is commonly fractured after falling on an outstretched hand?', 'Clavicle', 'Scaphoid', 'Humerus', 'Ulna', 'B', 'Correct answer: B. Scaphoid'),
    (8, 'anat-import-upper-limb-applied-clinical-8', 'Which clinical sign may indicate a scaphoid fracture?', 'Pain in the anatomical snuffbox', 'Pain in the cubital fossa', 'Pain over the medial epicondyle', 'Pain in the axilla', 'A', 'Correct answer: A. Pain in the anatomical snuffbox'),
    (9, 'anat-import-upper-limb-applied-clinical-9', 'What is a major complication of an untreated scaphoid fracture?', 'Osteomyelitis', 'Avascular necrosis', 'Septic arthritis', 'Tendon rupture', 'B', 'Correct answer: B. Avascular necrosis'),
    (10, 'anat-import-upper-limb-applied-clinical-10', 'Which nerve is commonly affected in cubital tunnel syndrome?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Axillary nerve', 'B', 'Correct answer: B. Ulnar nerve'),
    (11, 'anat-import-upper-limb-applied-clinical-11', 'Which deformity may result from an ulnar nerve injury?', 'Wrist drop', 'Claw hand', 'Winged scapula', 'Ape hand', 'B', 'Correct answer: B. Claw hand'),
    (12, 'anat-import-upper-limb-applied-clinical-12', 'Which clinical deformity is associated with severe median nerve injury?', 'Ape hand', 'Wrist drop', 'Winged scapula', 'Clawing of all fingers', 'A', 'Correct answer: A. Ape hand'),
    (13, 'anat-import-upper-limb-applied-clinical-13', 'Which condition results from injury to the upper trunk of the brachial plexus?', 'Klumpke palsy', 'Erb-Duchenne palsy', 'Carpal tunnel syndrome', 'Cubital tunnel syndrome', 'B', 'Correct answer: B. Erb-Duchenne palsy'),
    (14, 'anat-import-upper-limb-applied-clinical-14', 'Which posture is classically associated with Erb-Duchenne palsy?', 'Waiter''s tip', 'Claw hand', 'Ape hand', 'Wrist drop', 'A', 'Correct answer: A. Waiter''s tip'),
    (15, 'anat-import-upper-limb-applied-clinical-15', 'Which condition is associated with injury to the lower trunk of the brachial plexus?', 'Erb palsy', 'Klumpke palsy', 'Radial nerve palsy', 'Axillary nerve palsy', 'B', 'Correct answer: B. Klumpke palsy'),
    (16, 'anat-import-upper-limb-applied-clinical-16', 'Which fracture is particularly associated with radial nerve injury?', 'Midshaft humeral fracture', 'Scaphoid fracture', 'Clavicular fracture', 'Distal phalanx fracture', 'A', 'Correct answer: A. Midshaft humeral fracture'),
    (17, 'anat-import-upper-limb-applied-clinical-17', 'Which nerve may be injured in a supracondylar fracture of the humerus?', 'Median nerve', 'Axillary nerve', 'Long thoracic nerve', 'Thoracodorsal nerve', 'A', 'Correct answer: A. Median nerve'),
    (18, 'anat-import-upper-limb-applied-clinical-18', 'Which artery is at risk in a supracondylar fracture of the humerus?', 'Radial artery', 'Brachial artery', 'Axillary artery', 'Subclavian artery', 'B', 'Correct answer: B. Brachial artery'),
    (19, 'anat-import-upper-limb-applied-clinical-19', 'Which condition may develop following damage to the brachial artery at the elbow?', 'Volkmann ischemic contracture', 'Carpal tunnel syndrome', 'Tennis elbow', 'Trigger finger', 'A', 'Correct answer: A. Volkmann ischemic contracture'),
    (20, 'anat-import-upper-limb-applied-clinical-20', 'Which clinical condition involves inflammation or degeneration of the common extensor tendon at the lateral epicondyle?', 'Golfer''s elbow', 'Tennis elbow', 'Frozen shoulder', 'Carpal tunnel syndrome', 'B', 'Correct answer: B. Tennis elbow'),
    (21, 'anat-import-upper-limb-applied-clinical-21', 'Which condition involves the common flexor tendon at the medial epicondyle?', 'Tennis elbow', 'Golfer''s elbow', 'Frozen shoulder', 'Trigger finger', 'B', 'Correct answer: B. Golfer''s elbow'),
    (22, 'anat-import-upper-limb-applied-clinical-22', 'Which clinical condition is characterized by painful restriction of shoulder movement?', 'Frozen shoulder', 'Carpal tunnel syndrome', 'Wrist drop', 'Claw hand', 'A', 'Correct answer: A. Frozen shoulder'),
    (23, 'anat-import-upper-limb-applied-clinical-23', 'Which muscle injury is commonly associated with rotator cuff tears?', 'Supraspinatus', 'Biceps brachii', 'Brachialis', 'Triceps brachii', 'A', 'Correct answer: A. Supraspinatus'),
    (24, 'anat-import-upper-limb-applied-clinical-24', 'Which clinical test is commonly used to assess supraspinatus function?', 'Empty can test', 'Phalen''s test', 'Tinel''s test at the wrist', 'Finkelstein''s test', 'A', 'Correct answer: A. Empty can test'),
    (25, 'anat-import-upper-limb-applied-clinical-25', 'Which condition results from compression of the median nerve within the carpal tunnel?', 'Wrist drop', 'Carpal tunnel syndrome', 'Erb palsy', 'Thoracic outlet syndrome', 'B', 'Correct answer: B. Carpal tunnel syndrome'),
    (26, 'anat-import-upper-limb-applied-clinical-26', 'Which test is commonly used to reproduce symptoms of carpal tunnel syndrome?', 'Phalen''s test', 'Lachman test', 'McMurray test', 'Trendelenburg test', 'A', 'Correct answer: A. Phalen''s test'),
    (27, 'anat-import-upper-limb-applied-clinical-27', 'Which test involves tapping over a nerve to reproduce tingling?', 'Tinel''s sign', 'Babinski sign', 'Romberg test', 'Allen test', 'A', 'Correct answer: A. Tinel''s sign'),
    (28, 'anat-import-upper-limb-applied-clinical-28', 'Which condition involves inflammation of the first dorsal extensor compartment tendons of the wrist?', 'De Quervain tenosynovitis', 'Carpal tunnel syndrome', 'Golfer''s elbow', 'Frozen shoulder', 'A', 'Correct answer: A. De Quervain tenosynovitis'),
    (29, 'anat-import-upper-limb-applied-clinical-29', 'Which tendons are commonly involved in De Quervain tenosynovitis?', 'Flexor carpi ulnaris and palmaris longus', 'Abductor pollicis longus and extensor pollicis brevis', 'Flexor digitorum profundus and superficialis', 'Extensor digitorum and extensor indicis', 'B', 'Correct answer: B. Abductor pollicis longus and extensor pollicis brevis'),
    (30, 'anat-import-upper-limb-applied-clinical-30', 'Which clinical condition involves stenosing inflammation of a finger flexor tendon sheath?', 'Trigger finger', 'Wrist drop', 'Frozen shoulder', 'Tennis elbow', 'A', 'Correct answer: A. Trigger finger'),
    (31, 'anat-import-upper-limb-applied-clinical-31', 'Which injury can cause loss of sensation over the lateral shoulder?', 'Axillary nerve injury', 'Ulnar nerve injury', 'Median nerve injury', 'Radial nerve injury', 'A', 'Correct answer: A. Axillary nerve injury'),
    (32, 'anat-import-upper-limb-applied-clinical-32', 'Which clinical condition is associated with compression of the brachial plexus or subclavian vessels at the thoracic outlet?', 'Thoracic outlet syndrome', 'Carpal tunnel syndrome', 'Tennis elbow', 'Trigger finger', 'A', 'Correct answer: A. Thoracic outlet syndrome'),
    (33, 'anat-import-upper-limb-applied-clinical-33', 'Which structure may contribute to thoracic outlet syndrome?', 'Cervical rib', 'Scaphoid bone', 'Olecranon process', 'Radial styloid', 'A', 'Correct answer: A. Cervical rib'),
    (34, 'anat-import-upper-limb-applied-clinical-34', 'Which injury commonly causes a fracture of the clavicle?', 'Direct blow or fall onto the shoulder', 'Twisting of the wrist', 'Repetitive finger flexion', 'Elbow hyperextension only', 'A', 'Correct answer: A. Direct blow or fall onto the shoulder'),
    (35, 'anat-import-upper-limb-applied-clinical-35', 'Which part of the clavicle is most commonly fractured?', 'Medial third', 'Middle third', 'Lateral third', 'Entire bone equally', 'B', 'Correct answer: B. Middle third'),
    (36, 'anat-import-upper-limb-applied-clinical-36', 'Which clinical condition involves abnormal movement of the radial head in young children?', 'Nursemaid''s elbow', 'Frozen shoulder', 'Tennis elbow', 'Trigger finger', 'A', 'Correct answer: A. Nursemaid''s elbow'),
    (37, 'anat-import-upper-limb-applied-clinical-37', 'Nursemaid''s elbow commonly results from injury to which structure?', 'Annular ligament', 'Coracoclavicular ligament', 'Glenoid labrum', 'Ulnar collateral ligament', 'A', 'Correct answer: A. Annular ligament'),
    (38, 'anat-import-upper-limb-applied-clinical-38', 'Which clinical condition is characterized by inflammation of the olecranon bursa?', 'Olecranon bursitis', 'Carpal tunnel syndrome', 'De Quervain disease', 'Dupuytren contracture', 'A', 'Correct answer: A. Olecranon bursitis'),
    (39, 'anat-import-upper-limb-applied-clinical-39', 'Which condition causes progressive thickening of the palmar fascia and flexion contracture of the fingers?', 'Dupuytren contracture', 'Wrist drop', 'Erb palsy', 'Tennis elbow', 'A', 'Correct answer: A. Dupuytren contracture'),
    (40, 'anat-import-upper-limb-applied-clinical-40', 'Which fingers are most commonly affected by Dupuytren contracture?', 'Thumb and index finger', 'Ring and little fingers', 'Index and middle fingers', 'All fingers equally', 'B', 'Correct answer: B. Ring and little fingers'),
    (41, 'anat-import-upper-limb-applied-clinical-41', 'Which condition involves ischemic injury to the forearm muscles following compartment syndrome?', 'Volkmann ischemic contracture', 'Frozen shoulder', 'Trigger finger', 'Carpal tunnel syndrome', 'A', 'Correct answer: A. Volkmann ischemic contracture'),
    (42, 'anat-import-upper-limb-applied-clinical-42', 'Which artery is commonly assessed using the Allen test?', 'Radial and ulnar arteries', 'Axillary and brachial arteries', 'Subclavian and carotid arteries', 'Posterior and anterior interosseous arteries', 'A', 'Correct answer: A. Radial and ulnar arteries'),
    (43, 'anat-import-upper-limb-applied-clinical-43', 'What is the main purpose of the Allen test?', 'Assess collateral blood supply to the hand', 'Test shoulder muscle strength', 'Assess elbow stability', 'Test median nerve motor function', 'A', 'Correct answer: A. Assess collateral blood supply to the hand'),
    (44, 'anat-import-upper-limb-applied-clinical-44', 'Which condition may result from infection of the flexor tendon sheath?', 'Infectious tenosynovitis', 'Frozen shoulder', 'Tennis elbow', 'Wrist drop', 'A', 'Correct answer: A. Infectious tenosynovitis'),
    (45, 'anat-import-upper-limb-applied-clinical-45', 'Which anatomical structure may be injured in a deep cut at the wrist on the ulnar side?', 'Ulnar nerve', 'Axillary nerve', 'Suprascapular nerve', 'Musculocutaneous nerve', 'A', 'Correct answer: A. Ulnar nerve'),
    (46, 'anat-import-upper-limb-applied-clinical-46', 'Which condition is associated with rupture of the distal biceps tendon?', 'Weakness of elbow flexion and forearm supination', 'Loss of finger extension only', 'Loss of shoulder abduction only', 'Loss of wrist extension only', 'A', 'Correct answer: A. Weakness of elbow flexion and forearm supination'),
    (47, 'anat-import-upper-limb-applied-clinical-47', 'Which clinical condition results from inflammation of the bicipital tendon sheath?', 'Bicipital tendinitis', 'Tennis elbow', 'Golfer''s elbow', 'Olecranon bursitis', 'A', 'Correct answer: A. Bicipital tendinitis'),
    (48, 'anat-import-upper-limb-applied-clinical-48', 'Which condition involves abnormal narrowing of the space beneath the coracoacromial arch?', 'Shoulder impingement syndrome', 'Carpal tunnel syndrome', 'Cubital tunnel syndrome', 'Dupuytren contracture', 'A', 'Correct answer: A. Shoulder impingement syndrome'),
    (49, 'anat-import-upper-limb-applied-clinical-49', 'Which structure is commonly compressed in shoulder impingement syndrome?', 'Supraspinatus tendon', 'Ulnar nerve', 'Median nerve', 'Brachial artery', 'A', 'Correct answer: A. Supraspinatus tendon'),
    (50, 'anat-import-upper-limb-applied-clinical-50', 'Which clinical condition is characterized by loss of sensation and muscle wasting in the hand following severe median nerve injury?', 'Median nerve palsy', 'Axillary nerve palsy', 'Radial nerve palsy', 'Long thoracic nerve palsy', 'A', 'Correct answer: A. Median nerve palsy')
),
upserted_questions as (
  insert into public.questions (
    seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text
  )
  select
    qdata.seed_key,
    topic.course_id,
    topic.id,
    'mcq_text',
    'both',
    'Intermediate',
    'published',
    qdata.question_text
  from qdata
  cross join topic
  on conflict (seed_key) do update set
    course_id = excluded.course_id,
    topic_id = excluded.topic_id,
    format = excluded.format,
    visibility = excluded.visibility,
    difficulty = excluded.difficulty,
    status = excluded.status,
    question_text = excluded.question_text,
    updated_at = now()
  returning id, seed_key
),
upserted_options as (
  insert into public.question_options (question_id, label, option_text, sort_order)
  select
    upserted_questions.id,
    opts.label,
    opts.option_text,
    opts.sort_order
  from qdata
  join upserted_questions on upserted_questions.seed_key = qdata.seed_key
  cross join lateral (
    values
      ('A', qdata.option_a, 1),
      ('B', qdata.option_b, 2),
      ('C', qdata.option_c, 3),
      ('D', qdata.option_d, 4)
  ) as opts(label, option_text, sort_order)
  on conflict (question_id, label) do update set
    option_text = excluded.option_text,
    sort_order = excluded.sort_order
  returning id, question_id, label
)
insert into public.question_answer_keys (question_id, correct_option_id, correct_label, explanation)
select
  upserted_options.question_id,
  upserted_options.id,
  qdata.correct_label,
  qdata.explanation
from qdata
join upserted_questions on upserted_questions.seed_key = qdata.seed_key
join upserted_options
  on upserted_options.question_id = upserted_questions.id
 and upserted_options.label = qdata.correct_label
on conflict (question_id) do update set
  correct_option_id = excluded.correct_option_id,
  correct_label = excluded.correct_label,
  explanation = excluded.explanation,
  updated_at = now();

commit;

-- Verification (run separately if desired):
-- select count(*) from public.questions
-- where seed_key like 'anat-import-upper-limb-applied-clinical-%';
-- Expected: 50 questions, 200 options, 50 answer keys.
