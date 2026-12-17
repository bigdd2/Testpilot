-- Multi-course practice + CBT for TestPilot (testpilot project only)
create or replace function public.start_practice_multi_topics(
  p_course_ids uuid[], p_topic_ids uuid[], p_difficulty text, p_mode text, p_quantity int)
returns table (session_id uuid, question_id uuid, "position" int,
               question_text text, options jsonb, course_id uuid)
language plpgsql security definer set search_path = public as $$
declare v_session uuid; v_count int; v_qty int;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  if p_course_ids is null or cardinality(p_course_ids) = 0 then
    raise exception 'Select at least one course'; end if;
  v_qty := greatest(1, least(coalesce(p_quantity, 10), 40));
  insert into public.practice_sessions (user_id, course_id, mode, difficulty)
  values (auth.uid(), case when cardinality(p_course_ids)=1 then p_course_ids[1] end,
          coalesce(p_mode,'custom'), p_difficulty)
  returning id into v_session;

  insert into public.practice_answers (session_id, question_id, position)
  select v_session, picked.id, row_number() over (order by picked.rnd) - 1
  from (
    select q.id, random() as rnd,
           row_number() over (partition by q.course_id order by random()) as rn
    from public.questions q
    where q.status = 'published' and q.visibility in ('practice','both')
      and q.course_id = any(p_course_ids) and (p_topic_ids is null or cardinality(p_topic_ids)=0 or q.topic_id = any(p_topic_ids))
      and (p_difficulty is null or q.difficulty = p_difficulty)
      and (coalesce(p_mode,'custom') <> 'bookmarked' or exists (
             select 1 from public.bookmarks b
             where b.user_id = auth.uid() and b.question_id = q.id))
      and (coalesce(p_mode,'custom') <> 'incorrect' or exists (
             select 1 from public.practice_answers pa
             join public.practice_sessions ps on ps.id = pa.session_id
             where ps.user_id = auth.uid() and pa.question_id = q.id
               and pa.is_correct = false))
  ) picked
  order by picked.rn, picked.rnd
  limit v_qty;

  select count(*) into v_count from public.practice_answers pa where pa.session_id = v_session;
  if v_count = 0 then
    delete from public.practice_sessions where id = v_session;
    raise exception 'No questions available for the selected courses';
  end if;
  update public.practice_sessions set total_questions = v_count where id = v_session;

  return query
  select v_session, q.id, pa.position, q.question_text,
         (select jsonb_agg(jsonb_build_object('label', o.label, 'text', o.option_text)
                           order by o.sort_order)
          from public.question_options o where o.question_id = q.id),
         q.course_id
  from public.practice_answers pa
  join public.questions q on q.id = pa.question_id
  where pa.session_id = v_session
  order by pa.position;
end;
$$;

create or replace function public.start_exam_multi_topics(
  p_course_ids uuid[], p_topic_ids uuid[], p_quantity int, p_duration_minutes int, p_title text)
returns table (attempt_id uuid, expires_at timestamptz, total_questions int)
language plpgsql security definer set search_path = public as $$
declare v_attempt uuid; v_total int; v_qty int; v_dur int;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  if p_course_ids is null or cardinality(p_course_ids) = 0 then
    raise exception 'Select at least one course'; end if;
  v_qty := greatest(1, least(coalesce(p_quantity, 20), 40));
  v_dur := greatest(1, least(coalesce(p_duration_minutes, 30), 600));

  insert into public.exam_attempts
    (user_id, exam_id, course_id, title, total_questions, max_score, expires_at)
  values (auth.uid(), null,
          case when cardinality(p_course_ids)=1 then p_course_ids[1] end,
          coalesce(nullif(p_title,''), 'Combined CBT Examination'),
          0, 0, now() + make_interval(mins => v_dur))
  returning id into v_attempt;

  insert into public.attempt_answers (attempt_id, question_id, position)
  select v_attempt, picked.id, row_number() over (order by picked.rnd) - 1
  from (
    select q.id, random() as rnd,
           row_number() over (partition by q.course_id order by random()) as rn
    from public.questions q
    where q.status = 'published' and q.visibility in ('exam','both')
      and q.course_id = any(p_course_ids) and (p_topic_ids is null or cardinality(p_topic_ids)=0 or q.topic_id = any(p_topic_ids))
  ) picked
  order by picked.rn, picked.rnd
  limit v_qty;

  select count(*) into v_total from public.attempt_answers aa where aa.attempt_id = v_attempt;
  if v_total = 0 then
    delete from public.exam_attempts where id = v_attempt;
    raise exception 'No questions available for the selected courses';
  end if;
  update public.exam_attempts
  set total_questions = v_total, max_score = v_total
  where id = v_attempt;

  return query select v_attempt,
    (select a.expires_at from public.exam_attempts a where a.id = v_attempt), v_total;
end;
$$;

revoke all on function public.start_practice_multi_topics(uuid[], uuid[], text, text, int) from public;
revoke all on function public.start_exam_multi_topics(uuid[], uuid[], int, int, text) from public;
grant execute on function public.start_practice_multi_topics(uuid[], uuid[], text, text, int) to authenticated;
grant execute on function public.start_exam_multi_topics(uuid[], uuid[], int, int, text) to authenticated;
