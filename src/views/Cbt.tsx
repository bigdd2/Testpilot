import { useEffect, useRef, useState } from 'react';
import { Clock, Flag, Timer } from 'lucide-react';
import { supabase } from '../supabase';
import { CourseTopicPicker, ReviewList, errMsg, optionsOf, pct, type Any } from '../shared';

export function Cbt({ courses, topics, qCounts, tCounts, courseName }: Any) {
  const [selCourses, setSelCourses] = useState<string[]>([]);
  const [selTopics, setSelTopics] = useState<string[]>([]);
  const [qty, setQty] = useState(20); const [duration, setDuration] = useState(30);
  const [err, setErr] = useState(''); const [busy, setBusy] = useState(false);
  const [attemptId, setAttemptId] = useState(''); const [qs, setQs] = useState<Any[] | null>(null);
  const [idx, setIdx] = useState(0); const [answers, setAnswers] = useState<Record<string, string>>({});
  const [marked, setMarked] = useState<Record<string, boolean>>({});
  const [secondsLeft, setSecondsLeft] = useState(0); const [result, setResult] = useState<Any | null>(null);
  const [review, setReview] = useState<Any[]>([]); const [cbtStats, setCbtStats] = useState({ avg: 0, best: 0, done: 0 });
  const submittedRef = useRef(false);

  async function start() {
    if (!selCourses.length) { setErr('Tick at least one course.'); return; }
    setBusy(true); setErr('');
    const codes = courses.filter((c: Any) => selCourses.includes(c.id)).map((c: Any) => c.code).join(' + ');
    const allTopicIds = topics.filter((t: Any) => selCourses.includes(t.course_id)).map((t: Any) => t.id);
    const useTopics = selTopics.length && selTopics.length < allTopicIds.length;
    const { data, error } = useTopics
      ? await supabase.rpc('start_exam_multi_topics', { p_course_ids: selCourses, p_topic_ids: selTopics, p_quantity: Math.min(qty, 40), p_duration_minutes: duration, p_title: `${codes} CBT` })
      : await supabase.rpc('start_exam_multi', { p_course_ids: selCourses, p_quantity: Math.min(qty, 40), p_duration_minutes: duration, p_title: `${codes} CBT` });
    if (error || !data?.length) { setBusy(false); setErr(error ? errMsg(error) : 'No questions available for that selection.'); return; }
    const att = data[0];
    const { data: questions, error: e2 } = await supabase.rpc('get_attempt_questions', { p_attempt_id: att.attempt_id });
    setBusy(false);
    if (e2) { setErr(errMsg(e2)); return; }
    submittedRef.current = false;
    setAttemptId(att.attempt_id); setQs(questions || []); setIdx(0); setAnswers({}); setMarked({}); setResult(null);
    setSecondsLeft(Math.max(0, Math.floor((new Date(att.expires_at).getTime() - Date.now()) / 1000)));
  }

  async function save(qid: string, label: string | null, mark: boolean) {
    await supabase.rpc('save_attempt_answer', { p_attempt_id: attemptId, p_question_id: qid, p_selected_label: label, p_marked_for_review: mark });
  }

  async function submit(auto = false) {
    if (submittedRef.current || !attemptId) return;
    if (!auto && !window.confirm('Submit this CBT exam now? You cannot change answers after submitting.')) return;
    submittedRef.current = true; setBusy(true);
    const { data, error } = await supabase.rpc('submit_attempt', { p_attempt_id: attemptId });
    if (error) { setBusy(false); submittedRef.current = false; setErr(errMsg(error)); return; }
    const att = Array.isArray(data) ? data[0] : data;
    const { data: rev } = await supabase.rpc('get_attempt_review', { p_attempt_id: attemptId });
    const { data: auth } = await supabase.auth.getUser();
    if (auth?.user) {
      const { data: all } = await supabase.from('exam_attempts').select('percentage').eq('user_id', auth.user.id).in('status', ['submitted', 'expired']);
      const rows = all || [];
      setCbtStats({ done: rows.length, avg: rows.length ? Math.round(rows.reduce((sum: number, x: Any) => sum + Number(x.percentage || 0), 0) / rows.length) : Number(att?.percentage || 0), best: rows.length ? Math.max(...rows.map((x: Any) => Number(x.percentage || 0))) : Number(att?.percentage || 0) });
    }
    setBusy(false); setResult(att); setReview(rev || []);
  }

  useEffect(() => {
    if (!qs || result) return;
    const t = setInterval(() => setSecondsLeft(s => {
      if (s <= 1) { clearInterval(t); submit(true); return 0; }
      return s - 1;
    }), 1000);
    return () => clearInterval(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [qs, result, attemptId]);

  if (result) return <div className="wrap">
    <h1>CBT Results</h1>
    <div className="card" style={{ marginBottom: 20, textAlign: 'center' }}>
      <div className="stat" style={{ fontSize: 48 }}>{result.percentage}%</div>
      <p className="muted">Your performance · {result.correct_count}/{result.total_questions} correct · {result.passed ? 'Passed' : 'Not passed'} · {result.unanswered_count} unanswered</p>
      <div className="grid2" style={{ margin: '16px 0', textAlign: 'center' }}>
        <div className="card"><div className="stat">{cbtStats.avg}%</div><div className="muted small">Average CBT score ({cbtStats.done} exam{cbtStats.done === 1 ? '' : 's'})</div></div>
        <div className="card"><div className="stat">{cbtStats.best}%</div><div className="muted small">Best CBT score</div></div>
      </div>
      <button className="btn" onClick={() => { setResult(null); setQs(null); }}>New CBT exam</button>
    </div>
    <h3>Answer Review</h3>
    <ReviewList items={review} courseName={courseName} />
  </div>;

  if (qs) {
    const q = qs[idx];
    const mm = String(Math.floor(secondsLeft / 60)).padStart(2, '0'), ss = String(secondsLeft % 60).padStart(2, '0');
    return <div className="wrap" style={{ maxWidth: 900 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
        <strong>CBT Examination</strong>
        <span className="chip" style={secondsLeft < 120 ? { background: '#fef3f2', color: '#b42318' } : {}}><Clock size={13} /> {mm}:{ss}</span>
        <span className="muted small">{Object.keys(answers).length}/{qs.length} answered</span>
      </div>
      <div className="progress" style={{ margin: '12px 0 16px' }}><div style={{ width: pct(Object.keys(answers).length, qs.length) + '%' }} /></div>
      {err && <div className="err">{err}</div>}
      <div className="card">
        <p className="small muted">Question {idx + 1} of {qs.length}</p>
        <h3>{q.question_text}</h3>
        {optionsOf(q).map(o => (
          <button key={o.label} className={'option' + (answers[q.question_id] === o.label ? ' selected' : '')}
            onClick={() => { setAnswers({ ...answers, [q.question_id]: o.label }); save(q.question_id, o.label, Boolean(marked[q.question_id])); }}>
            <strong>{o.label}.</strong> {o.text}
          </button>
        ))}
        <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
          <button className="btn ghost" onClick={() => {
            const a = { ...answers }; delete a[q.question_id]; setAnswers(a); save(q.question_id, null, Boolean(marked[q.question_id]));
          }}>Clear answer</button>
          <button className="btn ghost" onClick={() => {
            const m = !marked[q.question_id]; setMarked({ ...marked, [q.question_id]: m }); save(q.question_id, answers[q.question_id] || null, m);
          }}><Flag size={15} /> {marked[q.question_id] ? 'Marked for review' : 'Mark for review'}</button>
        </div>
      </div>
      <div style={{ display: 'flex', gap: 10, margin: '16px 0', flexWrap: 'wrap' }}>
        <button type="button" className="btn ghost" disabled={idx === 0} onClick={() => { setIdx(i => Math.max(i - 1, 0)); window.scrollTo({ top: 0, behavior: 'smooth' }); }}>Previous</button>
        {idx >= qs.length - 1
          ? <button type="button" className="btn" disabled={busy} onClick={() => submit(false)}>Finish &amp; Submit</button>
          : <button type="button" className="btn" onClick={() => { setIdx(i => Math.min(i + 1, qs.length - 1)); window.scrollTo({ top: 0, behavior: 'smooth' }); }}>Next</button>}
        <button className="btn green" style={{ marginLeft: 'auto' }} disabled={busy} onClick={() => submit(false)}>{busy ? 'Submitting…' : 'Submit exam'}</button>
      </div>
      <div className="qgrid">
        {qs.map((x, i) => (
          <button key={x.question_id} className={(answers[x.question_id] ? 'answered ' : '') + (marked[x.question_id] ? 'marked ' : '') + (i === idx ? 'current' : '')}
            onClick={() => setIdx(i)}>{i + 1}</button>
        ))}
      </div>
      <p className="small muted">Answers are revealed only after submission.</p>
    </div>;
  }

  return <div className="wrap" style={{ maxWidth: 860 }}>
    <h1>CBT Examination Setup</h1>
    <p className="muted">Tick courses, pick topics inside each course, choose question number (max 40) and duration.</p>
    {err && <div className="err">{err}</div>}
    <div className="card">
      <CourseTopicPicker courses={courses} topics={topics} qCounts={qCounts} tCounts={tCounts}
        selCourses={selCourses} setSelCourses={setSelCourses} selTopics={selTopics} setSelTopics={setSelTopics} />
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
        <div><label>Number of questions (max 40)</label>
          <select className="input" value={qty} onChange={e => setQty(Number(e.target.value))}>
            {[10, 15, 20, 25, 30, 35, 40].map(n => <option key={n} value={n}>{n}</option>)}
          </select></div>
        <div><label>Duration (minutes)</label>
          <select className="input" value={duration} onChange={e => setDuration(Number(e.target.value))}>
            {[10, 15, 20, 30, 45, 60, 90, 120].map(n => <option key={n} value={n}>{n} minutes</option>)}
          </select></div>
      </div>
      <button className="btn" style={{ marginTop: 18 }} disabled={busy || !selCourses.length} onClick={start}>
        <Timer size={16} /> {busy ? 'Starting…' : 'Start CBT exam'}
      </button>
    </div>
  </div>;
}

