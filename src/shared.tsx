import { useState } from 'react';
import { ChevronDown, ChevronRight } from 'lucide-react';

export type Any = Record<string, any>;
export const errMsg = (e: any) => e?.message || String(e || 'Something went wrong');
export const pct = (a: number, b: number) => b ? Math.round((a / b) * 100) : 0;

export function optionsOf(q: Any): { label: string; text: string }[] {
  const o = q.options;
  if (Array.isArray(o)) return o.map((x: any) => ({ label: x.label, text: x.option_text ?? x.text ?? '' })).sort((a,b)=>a.label.localeCompare(b.label));
  if (o && typeof o === 'object') return Object.entries(o).map(([label, text]) => ({ label, text: String((text as any)?.option_text ?? text) })).sort((a,b)=>a.label.localeCompare(b.label));
  return [];
}

export function CourseTopicPicker({ courses, topics, qCounts, tCounts, selCourses, setSelCourses, selTopics, setSelTopics }: Any) {
  const [open, setOpen] = useState<Record<string, boolean>>({});
  const [search, setSearch] = useState('');
  const list = courses.filter((c: Any) => (c.code + ' ' + c.title).toLowerCase().includes(search.toLowerCase()));

  function toggleCourse(c: Any) {
    const ct = topics.filter((t: Any) => t.course_id === c.id).map((t: Any) => t.id);
    if (selCourses.includes(c.id)) {
      setSelCourses(selCourses.filter((x: string) => x !== c.id));
      setSelTopics(selTopics.filter((x: string) => !ct.includes(x)));
    } else {
      setSelCourses([...selCourses, c.id]);
      setSelTopics([...new Set([...selTopics, ...ct])]);
    }
  }
  function toggleTopic(id: string) {
    setSelTopics(selTopics.includes(id) ? selTopics.filter((x: string) => x !== id) : [...selTopics, id]);
  }
  return <div>
    <input className="input" placeholder="Search courses…" value={search} onChange={e => setSearch(e.target.value)} style={{ marginBottom: 12 }} />
    <div style={{ maxHeight: 420, overflowY: 'auto', paddingRight: 4 }}>
      {list.map((c: Any) => {
        const ct = topics.filter((t: Any) => t.course_id === c.id);
        const selCount = ct.filter((t: Any) => selTopics.includes(t.id)).length;
        const checked = selCourses.includes(c.id);
        const empty = !(qCounts[c.id] > 0);
        return <div className="course-row" key={c.id}>
          <input type="checkbox" checked={checked} disabled={empty} onChange={() => toggleCourse(c)} style={{ marginTop: 3, width: 17, height: 17 }} />
          <div style={{ flex: 1 }}>
            <div onClick={() => { if (!empty) toggleCourse(c); }} style={{ cursor: empty ? 'default' : 'pointer', opacity: empty ? .75 : 1 }}>
              <strong>{c.code}</strong> {c.title} {empty
                ? <span className="chip soon">Coming soon</span>
                : <span className="muted small">· {qCounts[c.id] || 0} questions</span>}
            </div>
            {checked && ct.length > 0 && <>
              <button type="button" className="topic-toggle" style={{ marginTop: 6 }} onClick={() => setOpen({ ...open, [c.id]: !open[c.id] })}>
                {open[c.id] ? <ChevronDown size={13} /> : <ChevronRight size={13} />} Topics ({selCount} selected)
              </button>
              {open[c.id] && <div className="topic-list">
                <div style={{ display: 'flex', gap: 6 }}>
                  <button type="button" className="topic-toggle" onClick={() => setSelTopics([...new Set([...selTopics, ...ct.map((t: Any) => t.id)])])}>Select all</button>
                  <button type="button" className="topic-toggle" onClick={() => setSelTopics(selTopics.filter((x: string) => !ct.map((t: Any) => t.id).includes(x)))}>Clear</button>
                </div>
                {ct.map((t: Any) => (
                  <label className="topic-row" key={t.id} style={{ margin: 0, fontWeight: 400 }}>
                    <input type="checkbox" checked={selTopics.includes(t.id)} onChange={() => toggleTopic(t.id)} />
                    <span style={{ flex: 1 }}>{t.title}</span><span className="muted">{tCounts[t.id] || 0}</span>
                  </label>
                ))}
              </div>}
            </>}
          </div>
        </div>;
      })}
    </div>
  </div>;
}

export function ReviewList({ items, courseName }: Any) {
  return <div>
    {items.map((q: Any, i: number) => (
      <div className="card" key={q.question_id + i} style={{ marginBottom: 14 }}>
        <p className="small muted" style={{ margin: '0 0 6px' }}>Question {i + 1}{q.course_id ? ` · ${courseName(q.course_id)}` : ''} · {q.selected_label ? (q.is_correct ? 'Correct' : 'Incorrect') : 'Not answered'}</p>
        <p style={{ fontWeight: 600 }}>{q.question_text}</p>
        {optionsOf(q).map(o => (
          <div key={o.label} className={'option' + (o.label === q.correct_label ? ' correct' : o.label === q.selected_label ? ' wrong' : '')} style={{ cursor: 'default' }}>
            <strong>{o.label}.</strong> {o.text}
            {o.label === q.correct_label && <span className="chip" style={{ marginLeft: 'auto' }}>Correct answer</span>}
            {o.label === q.selected_label && o.label !== q.correct_label && <span className="chip" style={{ marginLeft: 'auto' }}>Your answer</span>}
          </div>
        ))}
        {q.explanation && <p className="small" style={{ background: '#F4F6F9', padding: 12, borderRadius: 10 }}>{q.explanation}</p>}
      </div>
    ))}
  </div>;
}


export function Avatar({ src, name, size = 40, onClick }: Any) {
  const initial = (name || 'S').trim().charAt(0).toUpperCase() || 'S';
  const inner = src
    ? <img src={src} alt="" width={size} height={size}
        style={{ width: size, height: size, borderRadius: '50%', objectFit: 'cover', flex: 'none', background: '#EAF2FF', display: 'block' }} />
    : <span aria-hidden="true" style={{
        width: size, height: size, borderRadius: '50%', flex: 'none',
        background: '#EAF2FF', color: '#377DCE', fontWeight: 800,
        fontSize: Math.round(size * 0.42), display: 'inline-flex',
        alignItems: 'center', justifyContent: 'center',
      }}>{initial}</span>;
  if (!onClick) return inner;
  return <button type="button" onClick={onClick} aria-label="Open my profile" title="My Profile"
    style={{ border: 0, background: 'none', padding: 0, cursor: 'pointer', flex: 'none', lineHeight: 0 }}>{inner}</button>;
}
