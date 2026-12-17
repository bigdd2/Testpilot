-- TestPilot import: Human Anatomy (ANA 201) - Lower Limb Muscles
-- Source topic: Lower Limb Muscles (slug: lower-limb-muscles, sort_order: 17)
-- Idempotent: safe to re-run; rows are upserted by stable seed_key / natural keys.
-- 50 questions, each with options A-D and one answer key.

begin;

do $$
begin
  if not exists (select 1 from public.courses where code = 'ANA 201') then
    raise exception 'Course ANA 201 not found; create the course before importing Lower Limb Muscles';
  end if;
end $$;

with course as (
  select c.id
  from public.courses c
  where c.code = 'ANA 201'
  order by c.created_at, c.id
  limit 1
),
qdata(seed_key, question_text, option_a, option_b, option_c, option_d, correct_label) as (
  values
    ('anat-import-lower-limb-muscles-1', 'Which is the largest muscle in the human body by volume?', 'Gluteus medius', 'Gluteus maximus', 'Sartorius', 'Rectus femoris', 'B'),
    ('anat-import-lower-limb-muscles-2', 'Which muscle is the principal extensor of the hip?', 'Iliopsoas', 'Gluteus maximus', 'Sartorius', 'Rectus femoris', 'B'),
    ('anat-import-lower-limb-muscles-3', 'Which muscle is primarily responsible for flexion of the hip?', 'Gluteus maximus', 'Iliopsoas', 'Biceps femoris', 'Gluteus medius', 'B'),
    ('anat-import-lower-limb-muscles-4', 'Which muscle is the longest muscle in the human body?', 'Sartorius', 'Gracilis', 'Rectus femoris', 'Semitendinosus', 'A'),
    ('anat-import-lower-limb-muscles-5', 'Which muscle is primarily responsible for abduction of the hip?', 'Adductor longus', 'Gluteus medius', 'Gracilis', 'Pectineus', 'B'),
    ('anat-import-lower-limb-muscles-6', 'Which muscle helps prevent pelvic drop during walking?', 'Gluteus maximus', 'Gluteus medius', 'Biceps femoris', 'Adductor magnus', 'B'),
    ('anat-import-lower-limb-muscles-7', 'Which muscle is located in the anterior compartment of the thigh?', 'Biceps femoris', 'Rectus femoris', 'Semitendinosus', 'Semimembranosus', 'B'),
    ('anat-import-lower-limb-muscles-8', 'Which group of muscles forms the quadriceps femoris?', 'Rectus femoris, vastus lateralis, vastus medialis and vastus intermedius', 'Biceps femoris, semitendinosus and semimembranosus', 'Sartorius, gracilis and pectineus', 'Adductor longus, brevis and magnus', 'A'),
    ('anat-import-lower-limb-muscles-9', 'What is the primary action of the quadriceps femoris?', 'Knee flexion', 'Knee extension', 'Hip adduction', 'Ankle plantarflexion', 'B'),
    ('anat-import-lower-limb-muscles-10', 'Which nerve supplies the quadriceps femoris?', 'Obturator nerve', 'Femoral nerve', 'Sciatic nerve', 'Tibial nerve', 'B'),
    ('anat-import-lower-limb-muscles-11', 'Which muscle is a member of the hamstring group?', 'Vastus medialis', 'Biceps femoris', 'Rectus femoris', 'Sartorius', 'B'),
    ('anat-import-lower-limb-muscles-12', 'Which group of muscles is primarily responsible for knee flexion?', 'Quadriceps', 'Hamstrings', 'Gluteal muscles', 'Adductors', 'B'),
    ('anat-import-lower-limb-muscles-13', 'Which muscle is located on the medial side of the thigh?', 'Vastus lateralis', 'Adductor longus', 'Biceps femoris', 'Tibialis anterior', 'B'),
    ('anat-import-lower-limb-muscles-14', 'Which muscle is responsible for adduction of the thigh?', 'Gluteus medius', 'Adductor magnus', 'Gluteus minimus', 'Tensor fasciae latae', 'B'),
    ('anat-import-lower-limb-muscles-15', 'Which nerve supplies most muscles of the medial compartment of the thigh?', 'Femoral nerve', 'Obturator nerve', 'Tibial nerve', 'Common fibular nerve', 'B'),
    ('anat-import-lower-limb-muscles-16', 'Which muscle is responsible for dorsiflexion of the ankle?', 'Gastrocnemius', 'Tibialis anterior', 'Soleus', 'Plantaris', 'B'),
    ('anat-import-lower-limb-muscles-17', 'Which muscle is primarily responsible for plantarflexion of the ankle?', 'Tibialis anterior', 'Gastrocnemius', 'Extensor hallucis longus', 'Fibularis tertius', 'B'),
    ('anat-import-lower-limb-muscles-18', 'Which two muscles form the main bulk of the calf?', 'Tibialis anterior and posterior', 'Gastrocnemius and soleus', 'Fibularis longus and brevis', 'Extensor digitorum and hallucis', 'B'),
    ('anat-import-lower-limb-muscles-19', 'Which tendon is formed by the gastrocnemius and soleus muscles?', 'Patellar tendon', 'Calcaneal tendon', 'Iliotibial tract', 'Tibialis anterior tendon', 'B'),
    ('anat-import-lower-limb-muscles-20', 'Which muscle is important for maintaining posture during standing?', 'Soleus', 'Sartorius', 'Gracilis', 'Extensor hallucis longus', 'A'),
    ('anat-import-lower-limb-muscles-21', 'Which muscle everts the foot?', 'Tibialis posterior', 'Fibularis longus', 'Tibialis anterior', 'Flexor hallucis longus', 'B'),
    ('anat-import-lower-limb-muscles-22', 'Which muscle inverts the foot?', 'Fibularis brevis', 'Tibialis posterior', 'Fibularis longus', 'Extensor digitorum longus', 'B'),
    ('anat-import-lower-limb-muscles-23', 'Which muscle extends the great toe?', 'Flexor hallucis longus', 'Extensor hallucis longus', 'Tibialis posterior', 'Soleus', 'B'),
    ('anat-import-lower-limb-muscles-24', 'Which muscle flexes the great toe?', 'Extensor hallucis longus', 'Flexor hallucis longus', 'Tibialis anterior', 'Fibularis tertius', 'B'),
    ('anat-import-lower-limb-muscles-25', 'Which muscle extends the lateral four toes?', 'Flexor digitorum longus', 'Extensor digitorum longus', 'Flexor hallucis longus', 'Tibialis posterior', 'B'),
    ('anat-import-lower-limb-muscles-26', 'Which muscle flexes the lateral four toes?', 'Extensor digitorum longus', 'Flexor digitorum longus', 'Fibularis longus', 'Tibialis anterior', 'B'),
    ('anat-import-lower-limb-muscles-27', 'Which muscle is supplied by the deep fibular nerve?', 'Tibialis anterior', 'Gastrocnemius', 'Soleus', 'Tibialis posterior', 'A'),
    ('anat-import-lower-limb-muscles-28', 'Which muscle is supplied by the superficial fibular nerve?', 'Tibialis anterior', 'Fibularis longus', 'Tibialis posterior', 'Flexor hallucis longus', 'B'),
    ('anat-import-lower-limb-muscles-29', 'Which muscle is supplied by the tibial nerve?', 'Tibialis anterior', 'Gastrocnemius', 'Extensor hallucis longus', 'Fibularis tertius', 'B'),
    ('anat-import-lower-limb-muscles-30', 'Which muscle is responsible for flexion of the knee and extension of the hip?', 'Semitendinosus', 'Rectus femoris', 'Vastus lateralis', 'Tibialis anterior', 'A'),
    ('anat-import-lower-limb-muscles-31', 'Which muscle is the primary flexor of the hip?', 'Iliopsoas', 'Gluteus maximus', 'Biceps femoris', 'Gluteus medius', 'A'),
    ('anat-import-lower-limb-muscles-32', 'Which muscle is commonly used as a landmark for intramuscular injections in the buttock?', 'Gluteus medius', 'Adductor longus', 'Sartorius', 'Biceps femoris', 'A'),
    ('anat-import-lower-limb-muscles-33', 'Which muscle forms the lateral boundary of the femoral triangle?', 'Adductor longus', 'Sartorius', 'Gracilis', 'Pectineus', 'B'),
    ('anat-import-lower-limb-muscles-34', 'Which muscle forms the medial boundary of the femoral triangle?', 'Sartorius', 'Adductor longus', 'Rectus femoris', 'Vastus medialis', 'B'),
    ('anat-import-lower-limb-muscles-35', 'Which muscle is the floor of the femoral triangle laterally?', 'Iliopsoas', 'Sartorius', 'Gracilis', 'Biceps femoris', 'A'),
    ('anat-import-lower-limb-muscles-36', 'Which muscle is located in the posterior compartment of the thigh?', 'Rectus femoris', 'Biceps femoris', 'Vastus medialis', 'Sartorius', 'B'),
    ('anat-import-lower-limb-muscles-37', 'Which muscle is a medial rotator of the thigh?', 'Gluteus maximus', 'Gluteus medius, anterior fibres', 'Biceps femoris', 'Piriformis', 'B'),
    ('anat-import-lower-limb-muscles-38', 'Which muscle is an important lateral rotator of the hip?', 'Piriformis', 'Gluteus minimus', 'Tensor fasciae latae', 'Vastus medialis', 'A'),
    ('anat-import-lower-limb-muscles-39', 'Which muscle is responsible for tensioning the iliotibial tract?', 'Tensor fasciae latae', 'Gracilis', 'Soleus', 'Semimembranosus', 'A'),
    ('anat-import-lower-limb-muscles-40', 'Which muscle crosses both the hip and knee joints?', 'Rectus femoris', 'Vastus intermedius', 'Soleus', 'Popliteus', 'A'),
    ('anat-import-lower-limb-muscles-41', 'Which muscle unlocks the knee joint at the beginning of flexion?', 'Popliteus', 'Gastrocnemius', 'Rectus femoris', 'Vastus lateralis', 'A'),
    ('anat-import-lower-limb-muscles-42', 'Which muscle is located in the deep posterior compartment of the leg?', 'Tibialis posterior', 'Tibialis anterior', 'Fibularis longus', 'Extensor digitorum longus', 'A'),
    ('anat-import-lower-limb-muscles-43', 'Which muscle supports the medial longitudinal arch of the foot?', 'Tibialis posterior', 'Fibularis brevis', 'Extensor digitorum longus', 'Gastrocnemius', 'A'),
    ('anat-import-lower-limb-muscles-44', 'Which muscle supports the transverse arch of the foot?', 'Fibularis longus', 'Soleus', 'Tibialis anterior only', 'Gastrocnemius', 'A'),
    ('anat-import-lower-limb-muscles-45', 'Which muscle is the primary abductor of the little toe?', 'Abductor digiti minimi', 'Flexor digitorum brevis', 'Lumbrical', 'Adductor hallucis', 'A'),
    ('anat-import-lower-limb-muscles-46', 'Which muscle flexes the proximal phalanges of the lateral four toes?', 'Flexor digitorum brevis', 'Extensor digitorum brevis', 'Lumbricals', 'Dorsal interossei', 'A'),
    ('anat-import-lower-limb-muscles-47', 'Which intrinsic foot muscles abduct the toes?', 'Plantar interossei', 'Dorsal interossei', 'Lumbricals', 'Flexor digitorum brevis', 'B'),
    ('anat-import-lower-limb-muscles-48', 'Which intrinsic foot muscles adduct the toes?', 'Dorsal interossei', 'Plantar interossei', 'Extensor digitorum brevis', 'Abductor hallucis', 'B'),
    ('anat-import-lower-limb-muscles-49', 'Which muscle is responsible for flexion of the knee and lateral rotation of the flexed leg?', 'Biceps femoris', 'Semitendinosus', 'Semimembranosus', 'Gracilis', 'A'),
    ('anat-import-lower-limb-muscles-50', 'Which muscle is primarily responsible for extension of the great toe?', 'Flexor hallucis longus', 'Extensor hallucis longus', 'Tibialis posterior', 'Soleus', 'B')
),
topic as (
  -- Topic (upsert by seed_key)
  insert into public.topics (seed_key, course_id, title, sort_order)
  select
    'anat-import-topic-lower-limb-muscles',
    course.id,
    'Lower Limb Muscles',
    17
  from course
  on conflict (seed_key) do update set
    course_id = excluded.course_id,
    title = excluded.title,
    sort_order = excluded.sort_order,
    updated_at = now()
  returning id, course_id
),
upserted_questions as (
  -- Questions (upsert by seed_key)
  insert into public.questions (
    seed_key, course_id, topic_id, format, visibility, difficulty, status, question_text
  )
  select
    q.seed_key,
    topic.course_id,
    topic.id,
    'mcq_text',
    'both',
    'Intermediate',
    'published',
    q.question_text
  from qdata q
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
  -- Options A-D (upsert by question_id + label)
  insert into public.question_options (question_id, label, option_text, sort_order)
  select
    qu.id,
    opt.label,
    opt.option_text,
    opt.sort_order
  from qdata q
  join upserted_questions qu on qu.seed_key = q.seed_key
  cross join lateral (
    values
      ('A', q.option_a, 1),
      ('B', q.option_b, 2),
      ('C', q.option_c, 3),
      ('D', q.option_d, 4)
  ) as opt(label, option_text, sort_order)
  on conflict (question_id, label) do update set
    option_text = excluded.option_text,
    sort_order = excluded.sort_order
  returning id, question_id, label, option_text
),
upserted_keys as (
  -- Answer keys (upsert by question_id)
  insert into public.question_answer_keys (
    question_id, correct_option_id, correct_label, explanation
  )
  select
    qu.id,
    opt.id,
    q.correct_label,
    'Correct answer: ' || q.correct_label || '. ' || opt.option_text
  from qdata q
  join upserted_questions qu on qu.seed_key = q.seed_key
  join upserted_options opt
    on opt.question_id = qu.id
   and opt.label = q.correct_label
  on conflict (question_id) do update set
    correct_option_id = excluded.correct_option_id,
    correct_label = excluded.correct_label,
    explanation = excluded.explanation,
    updated_at = now()
  returning question_id
)
select count(*) as answer_keys_upserted from upserted_keys;

commit;
