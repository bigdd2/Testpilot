import { useEffect, useState } from 'react';
import { BookOpen, Search, Timer } from 'lucide-react';
import { supabase } from '../supabase';
import { Avatar, type Any } from '../shared';

export function Dashboard({ profile, courses, qCounts, go, userId }: Any) {
  const [stats, setStats] = useState({ practice: 0, cbt: 0, avg: 0, best: 0, answered: 0 });
  const [recent, setRecent] = useState<Any[]>([]);
  useEffect(() => {
    (async () => {
      const [p, a] = await Promise.all([
        supabase.from('practice_sessions').select('*').eq('user_id', userId).order('started_at', { ascending: false }),
        supabase.from('exam_attempts').select('*').eq('user_id', userId).in('status', ['submitted', 'expired']).order('submitted_at', { ascending: false }),
      ]);
      const ps = p.data || [], as = a.data || [];
      setStats({
        practice: ps.length, cbt: as.length,
        avg: as.length ? Math.round(as.reduce((s: number, x: Any) => s + Number(x.percentage || 0), 0) / as.length) : 0,
        best: as.length ? Math.max(...as.map((x: Any) => Number(x.percentage || 0))) : 0,
        answered: ps.reduce((s: number, x: Any) => s + (x.total_questions || 0), 0) + as.reduce((s: number, x: Any) => s + (x.total_questions || 0), 0),
      });
      setRecent(as.slice(0, 5));
    })();
  }, [userId]);
  const totalQ = Object.values(qCounts as Record<string, number>).reduce((a, b) => a + b, 0);
  return <div className="wrap">
    <h1 style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
      <Avatar src={profile?.avatar_url} name={profile?.full_name} size={44} onClick={() => go('profile')} />
      Welcome{profile?.full_name ? `, ${profile.full_name.split(' ')[0]}` : ''}
    </h1>
    <p className="muted">Prepare Smarter. Practise Harder.</p>
    <div className="grid2" style={{ margin: '20px 0' }}>
      {[['Courses', courses.length], ['Questions available', totalQ], ['Practice sessions', stats.practice], ['CBT exams done', stats.cbt], ['Average CBT score', stats.avg + '%'], ['Best CBT score', stats.best + '%'], ['Questions answered', stats.answered]].map(([l, v]) => (
        <div className="card" key={l as string}><div className="stat">{v}</div><div className="muted small">{l}</div></div>
      ))}
    </div>
    <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', marginBottom: 24 }}>
      <button className="btn" onClick={() => go('practice')}><BookOpen size={16} /> Start practice</button>
      <button className="btn secondary" onClick={() => go('cbt')}><Timer size={16} /> Take CBT exam</button>
      <button className="btn ghost" onClick={() => go('courses')}>Browse courses</button>
    </div>
    <h3>Recent CBT results</h3>
    {recent.length === 0 ? <p className="muted">No CBT exam completed yet.</p> : (
      <div className="card"><table><thead><tr><th>Exam</th><th>Score</th><th>Date</th></tr></thead>
        <tbody>{recent.map(r => <tr key={r.id}><td>{r.title || 'CBT Exam'}</td><td>{r.correct_count}/{r.total_questions} ({r.percentage}%)</td><td>{r.submitted_at ? new Date(r.submitted_at).toLocaleDateString() : ''}</td></tr>)}</tbody></table></div>
    )}
  </div>;
}

export function Courses({ courses, qCounts, open }: Any) {
  const [q, setQ] = useState('');
  const list = courses.filter((c: Any) => (c.code + ' ' + c.title).toLowerCase().includes(q.toLowerCase()));
  return <div className="wrap">
    <h1>Course Library</h1>
    <div style={{ position: 'relative', maxWidth: 420, marginBottom: 20 }}>
      <Search size={16} style={{ position: 'absolute', left: 12, top: 13, color: '#667085' }} />
      <input className="input" style={{ paddingLeft: 36 }} placeholder="Search courses…" value={q} onChange={e => setQ(e.target.value)} />
    </div>
    <div className="grid">
      {list.map((c: Any) => (
        <div className="card" key={c.id}>
          <span className="chip">{c.code}</span>
          <h3>{c.title}</h3>
          <p className="muted small">{c.description || 'Multiple-choice practice and CBT questions.'}</p>
          {(qCounts[c.id] || 0) > 0
            ? <p className="small"><strong>{qCounts[c.id]}</strong> questions</p>
            : <p className="small"><span className="chip soon">Coming soon</span></p>}
          <button className="btn secondary" onClick={() => open(c)}>View topics</button>
        </div>
      ))}
    </div>
    {list.length === 0 && <p className="muted">No course matches your search.</p>}
  </div>;
}

export function CourseDetail({ course, topics, tCounts, go }: Any) {
  return <div className="wrap">
    <button className="btn ghost" onClick={() => go('courses')}>← Courses</button>
    <h1>{course.code} — {course.title}</h1>
    <p className="muted">{course.description || ''}</p>
    <div style={{ display: 'flex', gap: 12, margin: '16px 0 24px' }}>
      <button className="btn" onClick={() => go('practice')}>Practice</button>
      <button className="btn secondary" onClick={() => go('cbt')}>CBT Exam</button>
    </div>
    <h3>Topics</h3>
    <div className="grid">
      {topics.map((t: Any) => <div className="card" key={t.id}><strong>{t.title}</strong><p className="muted small">{tCounts[t.id] || 0} questions</p></div>)}
    </div>
    {topics.length === 0 && <p className="muted">No topics yet.</p>}
  </div>;
}

/** Course + small collapsed topic picker shared by Practice and CBT. */

