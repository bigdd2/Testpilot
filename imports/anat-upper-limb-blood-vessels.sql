-- TestPilot import: Upper Limb Blood Vessels (ANA 201)
-- 50 MCQs. Idempotent: safe to re-run (upserts on seed_key / unique keys).
-- Requires an existing course with code 'ANA 201'.

begin;

create temp table qdata (
  seed_key text primary key,
  question text not null,
  option_a text not null,
  option_b text not null,
  option_c text not null,
  option_d text not null,
  correct text not null check (correct in ('A','B','C','D'))
) on commit drop;

insert into qdata (seed_key, question, option_a, option_b, option_c, option_d, correct)
values
  ('anat-import-upper-limb-blood-vessels-1', 'Which artery is the main arterial supply to the upper limb?', 'Femoral artery', 'Subclavian artery', 'Popliteal artery', 'Common carotid artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-2', 'The subclavian artery becomes which artery at the lateral border of the first rib?', 'Brachial artery', 'Axillary artery', 'Radial artery', 'Ulnar artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-3', 'The axillary artery becomes the brachial artery at which landmark?', 'Medial border of the scapula', 'Inferior border of teres major', 'Lateral border of the clavicle', 'Surgical neck of humerus', 'B'),
  ('anat-import-upper-limb-blood-vessels-4', 'The brachial artery usually terminates in which region?', 'Axilla', 'Cubital fossa', 'Carpal tunnel', 'Palm', 'B'),
  ('anat-import-upper-limb-blood-vessels-5', 'Which two arteries are the terminal branches of the brachial artery?', 'Anterior and posterior tibial', 'Radial and ulnar', 'Axillary and subclavian', 'Deep and superficial brachial', 'B'),
  ('anat-import-upper-limb-blood-vessels-6', 'Which artery mainly contributes to the deep palmar arch?', 'Ulnar artery', 'Radial artery', 'Brachial artery', 'Axillary artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-7', 'Which artery mainly contributes to the superficial palmar arch?', 'Radial artery', 'Ulnar artery', 'Brachial artery', 'Subclavian artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-8', 'Which artery is commonly palpated at the wrist to measure the pulse?', 'Ulnar artery', 'Radial artery', 'Axillary artery', 'Brachial artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-9', 'Which artery runs through the anatomical snuffbox?', 'Ulnar artery', 'Radial artery', 'Brachial artery', 'Anterior interosseous artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-10', 'Which artery supplies the posterior compartment of the forearm through its branches?', 'Radial artery', 'Posterior interosseous artery', 'Axillary artery', 'Superficial palmar arch', 'B'),
  ('anat-import-upper-limb-blood-vessels-11', 'Which artery is the largest branch of the axillary artery?', 'Superior thoracic artery', 'Subscapular artery', 'Thoracoacromial artery', 'Lateral thoracic artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-12', 'How many parts is the axillary artery divided into by pectoralis minor?', 'Two', 'Three', 'Four', 'Five', 'B'),
  ('anat-import-upper-limb-blood-vessels-13', 'How many branches arise from the first part of the axillary artery?', 'One', 'Two', 'Three', 'Four', 'A'),
  ('anat-import-upper-limb-blood-vessels-14', 'Which artery arises from the first part of the axillary artery?', 'Superior thoracic artery', 'Subscapular artery', 'Anterior circumflex humeral artery', 'Posterior circumflex humeral artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-15', 'Which artery arises from the second part of the axillary artery?', 'Superior thoracic artery', 'Thoracoacromial artery', 'Subscapular artery', 'Deep brachial artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-16', 'Which artery arises from the third part of the axillary artery?', 'Superior thoracic artery', 'Thoracoacromial artery', 'Subscapular artery', 'Supreme thoracic artery', 'C'),
  ('anat-import-upper-limb-blood-vessels-17', 'Which artery accompanies the radial nerve in the radial groove?', 'Profunda brachii artery', 'Ulnar artery', 'Radial artery', 'Superior thoracic artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-18', 'Which artery is also called the deep artery of the arm?', 'Radial artery', 'Profunda brachii artery', 'Ulnar artery', 'Axillary artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-19', 'Which vein is commonly used for venepuncture in the cubital fossa?', 'Basilic vein', 'Cephalic vein', 'Median cubital vein', 'Axillary vein', 'C'),
  ('anat-import-upper-limb-blood-vessels-20', 'Which vein runs along the lateral side of the upper limb?', 'Basilic vein', 'Cephalic vein', 'Brachial vein', 'Axillary vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-21', 'Which vein runs along the medial side of the upper limb?', 'Cephalic vein', 'Basilic vein', 'Radial vein', 'Median cubital vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-22', 'The cephalic vein usually drains into which vein?', 'Basilic vein', 'Axillary vein', 'Radial vein', 'Ulnar vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-23', 'Which vein is formed by the union of the basilic and brachial veins?', 'Cephalic vein', 'Axillary vein', 'Subclavian vein', 'Median cubital vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-24', 'Which vein continues from the axillary vein at the lateral border of the first rib?', 'Brachial vein', 'Subclavian vein', 'Cephalic vein', 'Basilic vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-25', 'Which vein receives blood from the upper limb and joins the internal jugular vein?', 'External jugular vein', 'Subclavian vein', 'Basilic vein', 'Cephalic vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-26', 'Which artery gives rise to the anterior and posterior interosseous arteries?', 'Radial artery', 'Common interosseous artery', 'Brachial artery', 'Axillary artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-27', 'The common interosseous artery is usually a branch of which artery?', 'Radial artery', 'Ulnar artery', 'Axillary artery', 'Brachial artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-28', 'Which artery supplies the thumb through its major branch?', 'Princeps pollicis artery', 'Ulnar artery', 'Posterior interosseous artery', 'Deep brachial artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-29', 'Which artery contributes to the arterial supply of the index finger?', 'Radial artery', 'Ulnar artery', 'Axillary artery', 'Subclavian artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-30', 'Which artery passes through the carpal tunnel?', 'Radial artery', 'Ulnar artery', 'Neither radial nor ulnar artery', 'Brachial artery', 'C'),
  ('anat-import-upper-limb-blood-vessels-31', 'Which artery accompanies the median nerve in the forearm?', 'Anterior interosseous artery', 'Radial artery', 'Deep brachial artery', 'Superior thoracic artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-32', 'Which artery supplies the scapular region through its branches?', 'Subscapular artery', 'Radial artery', 'Ulnar artery', 'Brachial artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-33', 'Which artery gives rise to the circumflex scapular artery?', 'Radial artery', 'Subscapular artery', 'Brachial artery', 'Ulnar artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-34', 'Which artery passes with the axillary nerve through the quadrangular space?', 'Anterior circumflex humeral artery', 'Posterior circumflex humeral artery', 'Deep brachial artery', 'Superior thoracic artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-35', 'Which artery participates in the arterial anastomosis around the shoulder joint?', 'Circumflex humeral artery', 'Radial artery', 'Ulnar artery', 'Anterior interosseous artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-36', 'Which artery is usually found medial to the biceps tendon in the cubital fossa?', 'Radial artery', 'Brachial artery', 'Ulnar artery', 'Axillary artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-37', 'Which vein is a superficial vein of the upper limb?', 'Brachial vein', 'Radial vein', 'Cephalic vein', 'Axillary vein', 'C'),
  ('anat-import-upper-limb-blood-vessels-38', 'Which veins accompany the radial artery?', 'Superficial veins', 'Radial venae comitantes', 'Cephalic veins', 'Basilic veins', 'B'),
  ('anat-import-upper-limb-blood-vessels-39', 'Which veins accompany the ulnar artery?', 'Ulnar venae comitantes', 'Cephalic veins', 'Basilic veins', 'Median cubital veins', 'A'),
  ('anat-import-upper-limb-blood-vessels-40', 'Which artery is located on the medial side of the forearm?', 'Radial artery', 'Ulnar artery', 'Axillary artery', 'Profunda brachii artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-41', 'Which artery is located on the lateral side of the forearm?', 'Ulnar artery', 'Radial artery', 'Brachial artery', 'Subscapular artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-42', 'Which artery is the main continuation of the axillary artery?', 'Radial artery', 'Brachial artery', 'Ulnar artery', 'Interosseous artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-43', 'Which artery gives rise to the radial recurrent artery?', 'Radial artery', 'Ulnar artery', 'Axillary artery', 'Subclavian artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-44', 'Which artery gives rise to the anterior and posterior ulnar recurrent arteries?', 'Radial artery', 'Ulnar artery', 'Brachial artery', 'Axillary artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-45', 'Which arterial structure forms an important connection between the radial and ulnar circulations in the palm?', 'Palmar arterial arch', 'Radial groove', 'Carpal tunnel', 'Cubital fossa', 'A'),
  ('anat-import-upper-limb-blood-vessels-46', 'Which artery supplies the lateral part of the hand through the deep palmar arch?', 'Radial artery', 'Ulnar artery', 'Brachial artery', 'Axillary artery', 'A'),
  ('anat-import-upper-limb-blood-vessels-47', 'Which artery supplies the medial part of the hand through the superficial palmar arch?', 'Radial artery', 'Ulnar artery', 'Axillary artery', 'Subclavian artery', 'B'),
  ('anat-import-upper-limb-blood-vessels-48', 'Which superficial vein begins from the lateral side of the dorsal venous network of the hand?', 'Basilic vein', 'Cephalic vein', 'Axillary vein', 'Brachial vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-49', 'Which superficial vein begins from the medial side of the dorsal venous network of the hand?', 'Cephalic vein', 'Basilic vein', 'Radial vein', 'Axillary vein', 'B'),
  ('anat-import-upper-limb-blood-vessels-50', 'Which artery is commonly used to assess the pulse at the wrist?', 'Ulnar artery', 'Radial artery', 'Axillary artery', 'Brachial artery', 'B');

-- Topic (sort_order 13)
insert into public.topics (seed_key, course_id, title, sort_order)
select 'anat-import-topic-upper-limb-blood-vessels', c.id, 'Upper Limb Blood Vessels', 13
from (
  select id from public.courses
  where code = 'ANA 201'
  order by created_at, id
  limit 1
) c
on conflict (seed_key) do update
set course_id = excluded.course_id,
    title = excluded.title,
    sort_order = excluded.sort_order,
    updated_at = now();

-- Questions
insert into public.questions (
  seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text
)
select
  q.seed_key,
  t.course_id,
  t.id,
  'mcq_text',
  'both',
  'Intermediate',
  'published',
  q.question
from qdata q
join public.topics t
  on t.seed_key = 'anat-import-topic-upper-limb-blood-vessels'
on conflict (seed_key) do update
set course_id = excluded.course_id,
    topic_id = excluded.topic_id,
    format = excluded.format,
    visibility = excluded.visibility,
    difficulty = excluded.difficulty,
    status = excluded.status,
    question_text = excluded.question_text,
    updated_at = now();

-- Options A-D
insert into public.question_options (question_id, label, option_text, sort_order)
select qu.id, v.label, v.option_text, v.sort_order
from qdata q
join public.questions qu on qu.seed_key = q.seed_key
cross join lateral (
  values
    ('A', q.option_a, 1),
    ('B', q.option_b, 2),
    ('C', q.option_c, 3),
    ('D', q.option_d, 4)
) as v(label, option_text, sort_order)
on conflict (question_id, label) do update
set option_text = excluded.option_text,
    sort_order = excluded.sort_order;

-- Answer keys (explanation = correct answer text)
insert into public.question_answer_keys (
  question_id, correct_option_id, correct_label, explanation
)
select
  qu.id,
  opt.id,
  q.correct,
  'Correct answer: ' || q.correct || '. ' ||
    case q.correct
      when 'A' then q.option_a
      when 'B' then q.option_b
      when 'C' then q.option_c
      when 'D' then q.option_d
    end
from qdata q
join public.questions qu on qu.seed_key = q.seed_key
join public.question_options opt
  on opt.question_id = qu.id and opt.label = q.correct
on conflict (question_id) do update
set correct_option_id = excluded.correct_option_id,
    correct_label = excluded.correct_label,
    explanation = excluded.explanation,
    updated_at = now();

commit;
