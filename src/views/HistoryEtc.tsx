import { useEffect, useState } from 'react';
import { supabase } from '../supabase';
import type { Any } from '../shared';

export function History({ userId, courseName }: Any) {
  const [practice, setPractice] = useState<Any[]>([]); const [cbt, setCbt] = useState<Any[]>([]);
  useEffect(() => {
    supabase.from('practice_sessions').select('*').eq('user_id', userId).order('started_at', { ascending: false }).limit(50)
      .then(({ data }) => setPractice(data || []));
    supabase.from('exam_attempts').select('*').eq('user_id', userId).order('started_at', { ascending: false }).limit(50)
      .then(({ data }) => setCbt(data || []));
  }, [userId]);
  const avg = cbt.filter(a => a.status !== 'in_progress');
  return <div className="wrap">
    <h1>History &amp; Analytics</h1>
    <div className="grid2" style={{ marginBottom: 24 }}>
      <div className="card"><div className="stat">{practice.length}</div><div className="muted small">Practice sessions</div></div>
      <div className="card"><div className="stat">{avg.length}</div><div className="muted small">CBT exams completed</div></div>
      <div className="card"><div className="stat">{avg.length ? Math.round(avg.reduce((s, a) => s + Number(a.percentage || 0), 0) / avg.length) : 0}%</div><div className="muted small">Average CBT score</div></div>
      <div className="card"><div className="stat">{avg.length ? Math.max(...avg.map(a => Number(a.percentage || 0))) : 0}%</div><div className="muted small">Best CBT score</div></div>
    </div>
    <h3>CBT Attempts</h3>
    <div className="card" style={{ marginBottom: 24, overflowX: 'auto' }}>
      {cbt.length === 0 ? <p className="muted">No CBT attempts yet.</p> :
        <table><thead><tr><th>Exam</th><th>Status</th><th>Score</th><th>Date</th></tr></thead>
          <tbody>{cbt.map(a => <tr key={a.id}><td>{a.title || courseName(a.course_id) || 'CBT Exam'}</td><td>{a.status}</td><td>{a.correct_count}/{a.total_questions} ({a.percentage}%)</td><td>{new Date(a.started_at).toLocaleString()}</td></tr>)}</tbody></table>}
    </div>
    <h3>Practice Sessions</h3>
    <div className="card" style={{ overflowX: 'auto' }}>
      {practice.length === 0 ? <p className="muted">No practice sessions yet.</p> :
        <table><thead><tr><th>Course</th><th>Questions</th><th>Correct</th><th>Date</th></tr></thead>
          <tbody>{practice.map(p => <tr key={p.id}><td>{courseName(p.course_id) || 'Mixed courses'}</td><td>{p.total_questions}</td><td>{p.correct_count}</td><td>{new Date(p.started_at).toLocaleString()}</td></tr>)}</tbody></table>}
    </div>
  </div>;
}

export function Leaderboard({ userId }: Any) {
  const [rows, setRows] = useState<Any[]>([]);
  useEffect(() => {
    supabase.from('leaderboard').select('*').order('points', { ascending: false }).limit(50)
      .then(({ data }) => setRows(data || []));
  }, []);
  return <div className="wrap" style={{ maxWidth: 820 }}>
    <h1>Leaderboard</h1>
    <div className="card" style={{ overflowX: 'auto' }}>
      <table><thead><tr><th>#</th><th>Student</th><th>Tests</th><th>Average</th><th>Points</th></tr></thead>
        <tbody>{rows.map((r, i) => (
          <tr key={r.user_id} style={r.user_id === userId ? { background: '#EAF2FF', fontWeight: 600 } : {}}>
            <td>{i + 1}</td><td>{r.display_name}{r.user_id === userId ? ' (you)' : ''}</td>
            <td>{r.tests_completed}</td><td>{r.average_percentage}%</td><td>{r.points}</td>
          </tr>))}</tbody></table>
      {rows.length === 0 && <p className="muted">No results yet.</p>}
    </div>
  </div>;
}

export function Bookmarks({ userId, courseName }: Any) {
  const [rows, setRows] = useState<Any[]>([]);
  async function load() {
    const { data } = await supabase.from('bookmarks').select('question_id, created_at').eq('user_id', userId).order('created_at', { ascending: false });
    if (!data?.length) { setRows([]); return; }
    const { data: qs } = await supabase.from('questions').select('id, question_text, course_id, topic_id')
      .in('id', data.map((d: Any) => d.question_id));
    setRows(qs || []);
  }
  useEffect(() => { load(); }, [userId]);
  return <div className="wrap" style={{ maxWidth: 860 }}>
    <h1>Bookmarked Questions</h1>
    {rows.length === 0 && <p className="muted">No bookmarks yet. Bookmark questions during practice to revise them here.</p>}
    {rows.map(q => (
      <div className="card" key={q.id} style={{ marginBottom: 12 }}>
        <p className="small muted">{courseName(q.course_id)}</p>
        <p style={{ fontWeight: 600 }}>{q.question_text}</p>
        <button className="btn ghost" onClick={async () => { await supabase.from('bookmarks').delete().eq('user_id', userId).eq('question_id', q.id); load(); }}>Remove bookmark</button>
      </div>
    ))}
  </div>;
}

