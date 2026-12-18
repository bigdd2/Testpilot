import { useState } from 'react';
import { Bookmark, Play } from 'lucide-react';
import { supabase } from '../supabase';
import { CourseTopicPicker, ReviewList, errMsg, optionsOf, pct, type Any } from '../shared';

export function Practice({ courses, topics, qCounts, tCounts, courseName, userId }: Any) {
  const [selCourses, setSelCourses] = useState<string[]>([]);
  const [selTopics, setSelTopics] = useState<string[]>([]);
  const [qty, setQty] = useState(20); const [difficulty, setDifficulty] = useState('');
  const [err, setErr] = useState(''); const [busy, setBusy] = useState(false);
  const [qs, setQs] = useState<Any[] | null>(null); const [sessionId, setSessionId] = useState('');
  const [idx, setIdx] = useState(0); const [answers, setAnswers] = useState<Record<string, string>>({});
  const [result, setResult] = useState<Any[] | null>(null);
  const [bookmarked, setBookmarked] = useState<Record<string, boolean>>({});

  async function start() {
    if (!selCourses.length) { setErr('Tick at least one course.'); return; }
    setBusy(true); setErr('');
    const allTopicIds = topics.filter((t: Any) => selCourses.includes(t.course_id)).map((t: Any) => t.id);
    const useTopics = selTopics.length && selTopics.length < allTopicIds.length;
    const { data, error } = useTopics
      ? await supabase.rpc('start_practice_multi_topics', { p_course_ids: selCourses, p_topic_ids: selTopics, p_difficulty: difficulty || null, p_mode: 'custom', p_quantity: Math.min(qty, 40) })
      : await supabase.rpc('start_practice_multi', { p_course_ids: selCourses, p_difficulty: difficulty || null, p_mode: 'custom', p_quantity: Math.min(qty, 40) });
    setBusy(false);
    if (error) { setErr(errMsg(error)); return; }
    if (!data?.length) { setErr('No questions available for that selection.'); return; }
    setQs(data); setSessionId(data[0].session_id); setIdx(0); setAnswers({}); setResult(null);
  }

  async function finish() {
    if (!qs) return;
    const blank = qs.filter(q => !answers[q.question_id]).length;
    if (blank && !window.confirm(`${blank} question(s) are blank. Finish practice now? Answers will be revealed.`)) return;
    setBusy(true);
    const out: Any[] = [];
    for (const q of qs) {
      const sel = answers[q.question_id];
      if (!sel) { out.push({ ...q, selected_label: null, correct_label: null, is_correct: false, explanation: null }); continue; }
      const { data, error } = await supabase.rpc('check_practice_answer', { p_session_id: sessionId, p_question_id: q.question_id, p_selected_label: sel });
      const r = Array.isArray(data) ? data[0] : data;
      out.push({ ...q, selected_label: sel, correct_label: r?.correct_label, is_correct: Boolean(r?.is_correct), explanation: r?.explanation });
      if (error) console.error(error);
    }
    setBusy(false); setResult(out);
  }

  async function toggleBookmark(qid: string) {
    if (bookmarked[qid]) { await supabase.from('bookmarks').delete().eq('user_id', userId).eq('question_id', qid); }
    else { await supabase.from('bookmarks').insert({ user_id: userId, question_id: qid }); }
    setBookmarked({ ...bookmarked, [qid]: !bookmarked[qid] });
  }

  if (result) {
    const correct = result.filter(r => r.is_correct).length;
    return <div className="wrap">
      <h1>Practice Results</h1>
      <div className="card" style={{ marginBottom: 20, textAlign: 'center' }}>
        <div className="stat">{correct}/{result.length}</div>
        <p className="muted">{pct(correct, result.length)}% correct</p>
        <button className="btn" onClick={() => { setResult(null); setQs(null); }}>New practice</button>
      </div>
      <h3>Answer Review</h3>
      <ReviewList items={result} courseName={courseName} />
    </div>;
  }

  if (qs) {
    const q = qs[idx];
    const answered = Object.keys(answers).length;
    return <div className="wrap" style={{ maxWidth: 820 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', flexWrap: 'wrap', gap: 8 }}>
        <strong>Practice</strong><span className="muted small">Question {idx + 1} of {qs.length} · {answered} answered</span>
      </div>
      <div className="progress" style={{ margin: '12px 0 20px' }}><div style={{ width: pct(idx + 1, qs.length) + '%' }} /></div>
      <div className="card">
        <p className="small muted">{courseName(q.course_id)}</p>
        <h3>{q.question_text}</h3>
        {optionsOf(q).map(o => (
          <button key={o.label} className={'option' + (answers[q.question_id] === o.label ? ' selected' : '')}
            onClick={() => setAnswers({ ...answers, [q.question_id]: o.label })}>
            <strong>{o.label}.</strong> {o.text}
          </button>
        ))}
        <button className="btn ghost" onClick={() => toggleBookmark(q.question_id)}>
          <Bookmark size={15} fill={bookmarked[q.question_id] ? '#172B4D' : 'none'} /> {bookmarked[q.question_id] ? 'Bookmarked' : 'Bookmark'}
        </button>
      </div>
      <div style={{ display: 'flex', gap: 10, marginTop: 16, flexWrap: 'wrap' }}>
        <button type="button" className="btn ghost" disabled={idx === 0} onClick={() => { setIdx(i => Math.max(i - 1, 0)); window.scrollTo({ top: 0, behavior: 'smooth' }); }}>Previous</button>
        {idx < qs.length - 1
          ? <button className="btn" onClick={() => { setIdx(i => i + 1); window.scrollTo({ top: 0, behavior: 'smooth' }); }}>Next</button>
          : <button className="btn green" disabled={busy} onClick={finish}>{busy ? 'Checking…' : 'Finish practice'}</button>}
        {idx < qs.length - 1 && <button className="btn secondary" disabled={busy} onClick={finish}>Finish now</button>}
      </div>
      <p className="small muted">Answers and corrections are shown only after you finish.</p>
    </div>;
  }

  return <div className="wrap" style={{ maxWidth: 860 }}>
    <h1>Practice Centre</h1>
    <p className="muted">Tick one or more courses, open <strong>Topics</strong> under a course to pick topics, then start.</p>
    {err && <div className="err">{err}</div>}
    <div className="card">
      <CourseTopicPicker courses={courses} topics={topics} qCounts={qCounts} tCounts={tCounts}
        selCourses={selCourses} setSelCourses={setSelCourses} selTopics={selTopics} setSelTopics={setSelTopics} />
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
        <div><label>Number of questions (max 40)</label>
          <select className="input" value={qty} onChange={e => setQty(Number(e.target.value))}>
            {[5, 10, 15, 20, 25, 30, 35, 40].map(n => <option key={n} value={n}>{n}</option>)}
          </select></div>
        <div><label>Difficulty</label>
          <select className="input" value={difficulty} onChange={e => setDifficulty(e.target.value)}>
            <option value="">Any difficulty</option><option>Beginner</option><option>Intermediate</option><option>Advanced</option>
          </select></div>
      </div>
      <button className="btn" style={{ marginTop: 18 }} disabled={busy || !selCourses.length} onClick={start}>
        <Play size={16} /> {busy ? 'Starting…' : 'Start practice'}
      </button>
    </div>
  </div>;
}

