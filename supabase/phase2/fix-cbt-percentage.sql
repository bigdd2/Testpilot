create or replace function public.submit_attempt(p_attempt_id uuid)
returns public.exam_attempts
language plpgsql security definer set search_path = public as $$
declare v_attempt public.exam_attempts; v_exam public.exams;
begin
  select * into v_attempt from public.exam_attempts
  where id = p_attempt_id and user_id = auth.uid() for update;
  if not found then raise exception 'Attempt not found'; end if;
  if v_attempt.status in ('submitted','expired') then return v_attempt; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'Attempt is not active'; end if;
  select * into v_exam from public.exams where id = v_attempt.exam_id;

  update public.attempt_answers aa
  set is_correct = (aa.selected_label is not null
                    and aa.selected_label = k.correct_label)
  from public.question_answer_keys k
  where k.question_id = aa.question_id and aa.attempt_id = p_attempt_id;

  update public.exam_attempts a set
    correct_count = (select count(*) from public.attempt_answers
                     where attempt_id = p_attempt_id and is_correct),
    incorrect_count = (select count(*) from public.attempt_answers
                       where attempt_id = p_attempt_id
                         and selected_label is not null and not is_correct),
    unanswered_count = (select count(*) from public.attempt_answers
                        where attempt_id = p_attempt_id and selected_label is null),
    score = case when a.exam_id is null then
              (select count(*) from public.attempt_answers
               where attempt_id = p_attempt_id and is_correct)
            else (select coalesce(sum(eq.points),0)
             from public.attempt_answers aa
             join public.exam_questions eq
               on eq.exam_id = a.exam_id and eq.question_id = aa.question_id
             where aa.attempt_id = p_attempt_id and aa.is_correct) end,
    submitted_at = now(),
    time_spent_seconds = greatest(0, extract(epoch from (now() - a.started_at))::int),
    status = case when a.expires_at is not null and now() > a.expires_at
                  then 'expired' else 'submitted' end
  where a.id = p_attempt_id
  returning * into v_attempt;

  update public.exam_attempts set
    percentage = case when max_score > 0 then round(score / max_score * 100, 2) else 0 end
  where id = p_attempt_id returning * into v_attempt;

  update public.exam_attempts set
    passed = percentage >= coalesce(v_exam.pass_percentage, 50)
  where id = p_attempt_id returning * into v_attempt;

  return v_attempt;
end;
$$;
-- Backfill percentages for combined CBT attempts graded with score 0
update public.exam_attempts
set score = correct_count,
    percentage = case when total_questions > 0 then round(correct_count::numeric / total_questions * 100, 2) else 0 end,
    passed = (case when total_questions > 0 then correct_count::numeric / total_questions * 100 else 0 end) >= 50
where status in ('submitted','expired') and exam_id is null;
