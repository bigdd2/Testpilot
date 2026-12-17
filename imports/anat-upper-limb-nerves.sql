-- TestPilot question import: Human Anatomy (ANA 201) - Upper Limb Nerves
-- 50 MCQs. Idempotent: safe to re-run (upserts on seed_key / unique keys).
-- Source message_id: 3f85e2ca-85db-4501-a5c6-2c427cdce428

begin;

do $$
begin
  if not exists (select 1 from public.courses where code = 'ANA 201') then
    raise exception 'Course ANA 201 not found; import aborted';
  end if;
end $$;

with course as (
  select id from public.courses where code = 'ANA 201' limit 1
),
topic as (
  insert into public.topics (seed_key, course_id, title, sort_order)
  select 'anat-import-topic-upper-limb-nerves', id, 'Upper Limb Nerves', 12
  from course
  on conflict (seed_key) do update
    set course_id = excluded.course_id,
        title = excluded.title,
        sort_order = excluded.sort_order,
        updated_at = now()
  returning id, course_id
),
qdata (seed_key, question_text, option_a, option_b, option_c, option_d, correct_label) as (
  values
    ('anat-import-upper-limb-nerves-1', 'Which nerve supplies most muscles in the anterior compartment of the arm?', 'Radial nerve', 'Musculocutaneous nerve', 'Ulnar nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-2', 'Which nerve supplies the deltoid muscle?', 'Radial nerve', 'Median nerve', 'Axillary nerve', 'Ulnar nerve', 'C'),
    ('anat-import-upper-limb-nerves-3', 'Which nerve is responsible for the motor supply of most posterior compartment muscles of the arm and forearm?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-4', 'Which nerve supplies most of the intrinsic muscles of the hand?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Axillary nerve', 'C'),
    ('anat-import-upper-limb-nerves-5', 'The brachial plexus is formed by the anterior rami of which spinal nerves?', 'C1–C4', 'C5–T1', 'T2–T6', 'C2–C6', 'B'),
    ('anat-import-upper-limb-nerves-6', 'How many roots form the brachial plexus?', 'Three', 'Four', 'Five', 'Six', 'C'),
    ('anat-import-upper-limb-nerves-7', 'Which nerve is formed by the lateral and medial cords of the brachial plexus?', 'Radial nerve', 'Median nerve', 'Axillary nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-8', 'Which nerve arises from the posterior cord of the brachial plexus?', 'Ulnar nerve', 'Median nerve', 'Radial nerve', 'Musculocutaneous nerve', 'C'),
    ('anat-import-upper-limb-nerves-9', 'Which nerve arises from the medial cord of the brachial plexus?', 'Ulnar nerve', 'Axillary nerve', 'Radial nerve', 'Musculocutaneous nerve', 'A'),
    ('anat-import-upper-limb-nerves-10', 'Which nerve arises from the lateral cord of the brachial plexus?', 'Ulnar nerve', 'Musculocutaneous nerve', 'Radial nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-11', 'Which nerve passes through the quadrangular space?', 'Radial nerve', 'Axillary nerve', 'Median nerve', 'Ulnar nerve', 'B'),
    ('anat-import-upper-limb-nerves-12', 'Which artery accompanies the axillary nerve through the quadrangular space?', 'Brachial artery', 'Posterior circumflex humeral artery', 'Radial artery', 'Ulnar artery', 'B'),
    ('anat-import-upper-limb-nerves-13', 'Injury to the axillary nerve commonly causes weakness of which movement?', 'Elbow extension', 'Shoulder abduction', 'Wrist flexion', 'Finger extension', 'B'),
    ('anat-import-upper-limb-nerves-14', 'Which nerve is commonly injured in a fracture of the midshaft of the humerus?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-15', 'Injury to the radial nerve may result in which condition?', 'Claw hand', 'Wrist drop', 'Ape hand', 'Winged scapula', 'B'),
    ('anat-import-upper-limb-nerves-16', 'Which nerve passes behind the medial epicondyle of the humerus?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Axillary nerve', 'C'),
    ('anat-import-upper-limb-nerves-17', 'Which condition may result from injury to the ulnar nerve?', 'Wrist drop', 'Clawing of the fourth and fifth fingers', 'Winged scapula', 'Loss of shoulder abduction', 'B'),
    ('anat-import-upper-limb-nerves-18', 'Which nerve passes through the carpal tunnel?', 'Ulnar nerve', 'Radial nerve', 'Median nerve', 'Axillary nerve', 'C'),
    ('anat-import-upper-limb-nerves-19', 'Compression of the median nerve at the wrist causes which condition?', 'Cubital tunnel syndrome', 'Carpal tunnel syndrome', 'Saturday night palsy', 'Thoracic outlet syndrome', 'B'),
    ('anat-import-upper-limb-nerves-20', 'Which nerve supplies the thenar muscles responsible for thumb opposition?', 'Deep branch of ulnar nerve', 'Recurrent branch of median nerve', 'Radial nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-21', 'Which nerve supplies the palmar interossei muscles?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-22', 'Which nerve supplies the dorsal interossei muscles?', 'Ulnar nerve', 'Median nerve', 'Axillary nerve', 'Radial nerve', 'A'),
    ('anat-import-upper-limb-nerves-23', 'Which nerve supplies the flexor carpi ulnaris?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Axillary nerve', 'C'),
    ('anat-import-upper-limb-nerves-24', 'Which nerve supplies the pronator teres?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Axillary nerve', 'A'),
    ('anat-import-upper-limb-nerves-25', 'Which nerve supplies the brachioradialis?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-26', 'Which nerve supplies the skin of the lateral forearm?', 'Medial antebrachial cutaneous nerve', 'Lateral antebrachial cutaneous nerve', 'Posterior antebrachial cutaneous nerve', 'Ulnar nerve', 'B'),
    ('anat-import-upper-limb-nerves-27', 'The lateral antebrachial cutaneous nerve is the continuation of which nerve?', 'Median nerve', 'Musculocutaneous nerve', 'Radial nerve', 'Ulnar nerve', 'B'),
    ('anat-import-upper-limb-nerves-28', 'Which nerve supplies the skin over the medial forearm?', 'Lateral antebrachial cutaneous nerve', 'Medial antebrachial cutaneous nerve', 'Axillary nerve', 'Radial nerve', 'B'),
    ('anat-import-upper-limb-nerves-29', 'Which nerve supplies the skin over the posterior aspect of the arm?', 'Posterior cutaneous nerve of the arm', 'Median nerve', 'Ulnar nerve', 'Musculocutaneous nerve', 'A'),
    ('anat-import-upper-limb-nerves-30', 'Which nerve supplies the skin over the lateral shoulder?', 'Ulnar nerve', 'Superior lateral cutaneous nerve of the arm', 'Median nerve', 'Medial antebrachial cutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-31', 'Which nerve is particularly vulnerable in a supracondylar fracture of the humerus?', 'Median nerve', 'Axillary nerve', 'Long thoracic nerve', 'Thoracodorsal nerve', 'A'),
    ('anat-import-upper-limb-nerves-32', 'Which nerve is responsible for the sensory supply of the little finger?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-33', 'Which nerve supplies the palmar surface of the lateral three and a half digits?', 'Ulnar nerve', 'Median nerve', 'Radial nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-34', 'Which nerve supplies the dorsal skin of the lateral part of the hand?', 'Superficial branch of radial nerve', 'Median nerve', 'Ulnar nerve', 'Axillary nerve', 'A'),
    ('anat-import-upper-limb-nerves-35', 'Which nerve passes through the radial groove of the humerus?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-36', 'Which nerve supplies the long thoracic muscle''s target, the serratus anterior?', 'Thoracodorsal nerve', 'Long thoracic nerve', 'Axillary nerve', 'Suprascapular nerve', 'B'),
    ('anat-import-upper-limb-nerves-37', 'Damage to the long thoracic nerve produces which condition?', 'Ape hand', 'Winged scapula', 'Wrist drop', 'Claw hand', 'B'),
    ('anat-import-upper-limb-nerves-38', 'Which nerve supplies the latissimus dorsi?', 'Thoracodorsal nerve', 'Axillary nerve', 'Suprascapular nerve', 'Long thoracic nerve', 'A'),
    ('anat-import-upper-limb-nerves-39', 'Which nerve supplies the supraspinatus and infraspinatus muscles?', 'Axillary nerve', 'Suprascapular nerve', 'Radial nerve', 'Median nerve', 'B'),
    ('anat-import-upper-limb-nerves-40', 'Which roots contribute to the suprascapular nerve?', 'C3–C4', 'C5–C6', 'C7–C8', 'T1–T2', 'B'),
    ('anat-import-upper-limb-nerves-41', 'Which part of the brachial plexus is injured in Erb-Duchenne palsy?', 'Lower trunk', 'Upper trunk', 'Medial cord', 'Posterior cord', 'B'),
    ('anat-import-upper-limb-nerves-42', 'Erb-Duchenne palsy commonly involves which spinal roots?', 'C5–C6', 'C7–C8', 'C8–T1', 'T1–T2', 'A'),
    ('anat-import-upper-limb-nerves-43', 'Which condition is associated with injury to the lower trunk of the brachial plexus?', 'Erb palsy', 'Klumpke palsy', 'Wrist drop', 'Carpal tunnel syndrome', 'B'),
    ('anat-import-upper-limb-nerves-44', 'Klumpke palsy primarily involves which spinal roots?', 'C5–C6', 'C6–C7', 'C8–T1', 'C3–C4', 'C'),
    ('anat-import-upper-limb-nerves-45', 'Which nerve provides motor supply to the anterior compartment of the forearm in most cases?', 'Radial nerve', 'Median nerve', 'Axillary nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-46', 'Which nerve supplies the posterior compartment of the forearm?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Axillary nerve', 'C'),
    ('anat-import-upper-limb-nerves-47', 'Which nerve supplies the first and second lumbricals?', 'Ulnar nerve', 'Median nerve', 'Radial nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-48', 'Which nerve supplies the third and fourth lumbricals?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Musculocutaneous nerve', 'B'),
    ('anat-import-upper-limb-nerves-49', 'Which nerve is responsible for sensation over the palmar surface of the medial one and a half digits?', 'Median nerve', 'Ulnar nerve', 'Radial nerve', 'Axillary nerve', 'B'),
    ('anat-import-upper-limb-nerves-50', 'Which nerve is formed by the posterior cord and supplies the triceps brachii?', 'Median nerve', 'Radial nerve', 'Ulnar nerve', 'Musculocutaneous nerve', 'B')
),
upserted_questions as (
  insert into public.questions
    (seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text)
  select q.seed_key, t.course_id, t.id, 'mcq_text', 'both', 'Intermediate', 'published', q.question_text
  from qdata q
  cross join topic t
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
option_data as (
  select
    uq.id as question_id,
    v.label,
    v.option_text,
    v.sort_order,
    q.correct_label,
    case q.correct_label
      when 'A' then q.option_a
      when 'B' then q.option_b
      when 'C' then q.option_c
      when 'D' then q.option_d
    end as correct_text
  from upserted_questions uq
  join qdata q on q.seed_key = uq.seed_key
  cross join lateral (
    values
      ('A', q.option_a, 0),
      ('B', q.option_b, 1),
      ('C', q.option_c, 2),
      ('D', q.option_d, 3)
  ) as v (label, option_text, sort_order)
),
upserted_options as (
  insert into public.question_options (question_id, label, option_text, sort_order)
  select question_id, label, option_text, sort_order
  from option_data
  on conflict (question_id, label) do update
    set option_text = excluded.option_text,
        sort_order = excluded.sort_order
  returning id, question_id, label
)
insert into public.question_answer_keys
  (question_id, correct_option_id, correct_label, explanation)
select
  uo.question_id,
  uo.id,
  uo.label,
  'Correct answer: ' || od.correct_text || '.'
from upserted_options uo
join option_data od
  on od.question_id = uo.question_id
 and od.label = uo.label
where uo.label = od.correct_label
on conflict (question_id) do update
  set correct_option_id = excluded.correct_option_id,
      correct_label = excluded.correct_label,
      explanation = excluded.explanation,
      updated_at = now();

commit;
