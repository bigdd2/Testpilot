import { useEffect, useState } from 'react';
import { Plus, Search } from 'lucide-react';
import { supabase } from '../supabase';
import { errMsg, type Any } from '../shared';

export function Admin({ courses, topics, reload, profile }: Any) {
  const [tab, setTab] = useState<'overview'|'questions'|'add'|'courses'>('overview');
  const [counts, setCounts] = useState<Any>({});
  const [questions, setQuestions] = useState<Any[]>([]);
  const [search, setSearch] = useState(''); const [filterCourse, setFilterCourse] = useState('');
  const [msg, setMsg] = useState(''); const [err, setErr] = useState('');
  const emptyForm = { id: '', course_id: '', topic_id: '', new_topic: '', question_text: '', A: '', B: '', C: '', D: '', correct: 'A', explanation: '', difficulty: 'Intermediate', status: 'published' };
  const [form, setForm] = useState<Any>(emptyForm);
  const [courseForm, setCourseForm] = useState({ code: '', title: '', description: '' });

  async function loadCounts() {
    const tables = ['profiles', 'courses', 'topics', 'questions', 'exams', 'practice_sessions', 'exam_attempts'];
    const out: Any = {};
    for (const t of tables) {
      const { count } = await supabase.from(t).select('*', { count: 'exact', head: true });
      out[t] = count || 0;
    }
    setCounts(out);
  }
  async function loadQuestions() {
    let q = supabase.from('questions').select('*').order('created_at', { ascending: false }).limit(200);
    if (filterCourse) q = q.eq('course_id', filterCourse);
    if (search) q = q.ilike('question_text', `%${search}%`);
    const { data, error } = await q;
    if (error) setErr(errMsg(error)); else setQuestions(data || []);
  }
  useEffect(() => { loadCounts(); }, []);
  useEffect(() => { if (tab === 'questions') loadQuestions(); }, [tab, filterCourse]);

  async function editQuestion(q: Any) {
    setErr('');
    const [{ data: opts }, { data: key }] = await Promise.all([
      supabase.from('question_options').select('*').eq('question_id', q.id),
      supabase.from('question_answer_keys').select('*').eq('question_id', q.id).maybeSingle(),
    ]);
    const byLabel: Any = {};
    (opts || []).forEach((o: Any) => { byLabel[o.label] = o.option_text; });
    setForm({
      id: q.id, course_id: q.course_id, topic_id: q.topic_id || '', new_topic: '',
      question_text: q.question_text, A: byLabel.A || '', B: byLabel.B || '', C: byLabel.C || '', D: byLabel.D || '',
      correct: key?.correct_label || 'A', explanation: key?.explanation || '',
      difficulty: q.difficulty, status: q.status,
    });
    setTab('add');
    window.scrollTo({ top: 0 });
  }

  async function saveQuestion(e: any) {
    e.preventDefault(); setErr(''); setMsg('');
    try {
      let topicId = form.topic_id || null;
      if (form.new_topic.trim()) {
        const { data: t, error } = await supabase.from('topics')
          .upsert({ course_id: form.course_id, title: form.new_topic.trim() }, { onConflict: 'course_id,title' })
          .select().single();
        if (error) throw error;
        topicId = t.id;
      }
      const payload = {
        course_id: form.course_id, topic_id: topicId, question_text: form.question_text.trim(),
        difficulty: form.difficulty, status: form.status, visibility: 'both',
      };
      let qid = form.id;
      if (qid) {
        const { data, error } = await supabase.from('questions').update(payload).eq('id', qid).select();
        if (error) throw error;
        if (!data?.length) throw new Error('Update saved nothing. Check your admin permission.');
      } else {
        const { data, error } = await supabase.from('questions').insert(payload).select().single();
        if (error) throw error;
        qid = data.id;
      }
      const optRows = ['A', 'B', 'C', 'D'].map((label, i) => ({
        question_id: qid, label, option_text: form[label].trim(), sort_order: i + 1,
      }));
      const { data: opts, error: e2 } = await supabase.from('question_options')
        .upsert(optRows, { onConflict: 'question_id,label' }).select();
      if (e2) throw e2;
      const correctOpt = (opts || []).find((o: Any) => o.label === form.correct);
      const { error: e3 } = await supabase.from('question_answer_keys').upsert({
        question_id: qid, correct_option_id: correctOpt.id, correct_label: form.correct,
        explanation: form.explanation.trim() || `Correct answer: ${form[form.correct].trim()}.`,
      }, { onConflict: 'question_id' });
      if (e3) throw e3;
      setMsg(form.id ? 'Question updated and saved to database.' : 'Question added and saved to database.');
      setForm(emptyForm); reload(); loadCounts();
    } catch (e: any) { setErr(errMsg(e)); }
  }

  async function deleteQuestion(q: Any) {
    if (!window.confirm('Delete this question permanently?')) return;
    const { error } = await supabase.from('questions').delete().eq('id', q.id);
    if (error) setErr(errMsg(error));
    else { setMsg('Question deleted.'); loadQuestions(); reload(); loadCounts(); }
  }

  async function addCourse(e: any) {
    e.preventDefault(); setErr(''); setMsg('');
    const { error } = await supabase.from('courses').insert({
      code: courseForm.code.trim().toUpperCase(), title: courseForm.title.trim(),
      description: courseForm.description.trim() || null, status: 'published',
    });
    if (error) setErr(errMsg(error));
    else { setMsg('Course added and saved to database.'); setCourseForm({ code: '', title: '', description: '' }); reload(); loadCounts(); }
  }

  const formTopics = topics.filter((t: Any) => t.course_id === form.course_id);
  const courseLabel = (id: string) => { const c = courses.find((x: Any) => x.id === id); return c ? c.code : ''; };

  return <div className="wrap">
    <h1>Admin Dashboard</h1>
    <p className="muted">Signed in as {profile?.email} ({profile?.role}). Changes save automatically to the database.</p>
    {msg && <div className="ok">{msg}</div>}{err && <div className="err">{err}</div>}
    <nav className="nav" style={{ marginBottom: 20 }}>
      {([['overview', 'Overview'], ['questions', 'Question Bank'], ['add', form.id ? 'Edit Question' : 'Add Question'], ['courses', 'Courses']] as const).map(([t, l]) => (
        <button key={t} className={tab === t ? 'active' : ''} onClick={() => { if (t === 'add' && tab !== 'add') setForm(emptyForm); setTab(t); }}>{l}</button>
      ))}
    </nav>

    {tab === 'overview' && <div className="grid2">
      {[['Students / profiles', counts.profiles], ['Courses', counts.courses], ['Topics', counts.topics], ['Questions', counts.questions], ['Exams', counts.exams], ['Practice sessions', counts.practice_sessions], ['CBT attempts', counts.exam_attempts]].map(([l, v]) => (
        <div className="card" key={l as string}><div className="stat">{v ?? '…'}</div><div className="muted small">{l}</div></div>
      ))}
    </div>}

    {tab === 'questions' && <div>
      <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap', marginBottom: 14 }}>
        <input className="input" style={{ maxWidth: 320 }} placeholder="Search questions…" value={search}
          onChange={e => setSearch(e.target.value)} onKeyDown={e => e.key === 'Enter' && loadQuestions()} />
        <select className="input" style={{ maxWidth: 240 }} value={filterCourse} onChange={e => setFilterCourse(e.target.value)}>
          <option value="">All courses</option>{courses.map((c: Any) => <option key={c.id} value={c.id}>{c.code} {c.title}</option>)}
        </select>
        <button className="btn secondary" onClick={loadQuestions}>Search</button>
        <button className="btn" onClick={() => { setForm(emptyForm); setTab('add'); }}><Plus size={15} /> Add question</button>
      </div>
      <div className="card" style={{ overflowX: 'auto' }}>
        <table><thead><tr><th>Course</th><th>Question</th><th>Status</th><th></th></tr></thead>
          <tbody>{questions.map(q => (
            <tr key={q.id}><td>{courseLabel(q.course_id)}</td><td>{q.question_text.slice(0, 110)}{q.question_text.length > 110 ? '…' : ''}</td><td>{q.status}</td>
              <td style={{ whiteSpace: 'nowrap' }}>
                <button className="btn ghost" onClick={() => editQuestion(q)}>Edit</button>{' '}
                <button className="btn danger" onClick={() => deleteQuestion(q)}>Delete</button>
              </td></tr>
          ))}</tbody></table>
        {questions.length === 0 && <p className="muted">No questions found.</p>}
      </div>
    </div>}

    {tab === 'add' && <form className="card" onSubmit={saveQuestion} style={{ maxWidth: 760 }}>
      <h3 style={{ marginTop: 0 }}>{form.id ? 'Edit question' : 'Add question'}</h3>
      <label>Course</label>
      <select className="input" required value={form.course_id} onChange={e => setForm({ ...form, course_id: e.target.value, topic_id: '' })}>
        <option value="">Select course</option>{courses.map((c: Any) => <option key={c.id} value={c.id}>{c.code} {c.title}</option>)}
      </select>
      <label>Topic</label>
      <select className="input" value={form.topic_id} onChange={e => setForm({ ...form, topic_id: e.target.value })}>
        <option value="">No topic / new topic below</option>{formTopics.map((t: Any) => <option key={t.id} value={t.id}>{t.title}</option>)}
      </select>
      <label>Or new topic name</label>
      <input className="input" value={form.new_topic} onChange={e => setForm({ ...form, new_topic: e.target.value })} placeholder="e.g. Upper Limb Bones" />
      <label>Question</label>
      <textarea className="input" required rows={3} value={form.question_text} onChange={e => setForm({ ...form, question_text: e.target.value })} />
      {['A', 'B', 'C', 'D'].map(l => (
        <div key={l}><label>Option {l}</label>
          <input className="input" required value={form[l]} onChange={e => setForm({ ...form, [l]: e.target.value })} /></div>
      ))}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 14 }}>
        <div><label>Correct answer</label>
          <select className="input" value={form.correct} onChange={e => setForm({ ...form, correct: e.target.value })}>
            {['A', 'B', 'C', 'D'].map(l => <option key={l}>{l}</option>)}
          </select></div>
        <div><label>Difficulty</label>
          <select className="input" value={form.difficulty} onChange={e => setForm({ ...form, difficulty: e.target.value })}>
            <option>Beginner</option><option>Intermediate</option><option>Advanced</option>
          </select></div>
        <div><label>Status</label>
          <select className="input" value={form.status} onChange={e => setForm({ ...form, status: e.target.value })}>
            <option value="published">Published</option><option value="draft">Draft</option>
          </select></div>
      </div>
      <label>Explanation</label>
      <textarea className="input" rows={2} value={form.explanation} onChange={e => setForm({ ...form, explanation: e.target.value })} />
      <button className="btn" style={{ marginTop: 18 }}>{form.id ? 'Save changes' : 'Add question'}</button>
    </form>}

    {tab === 'courses' && <div>
      <form className="card" onSubmit={addCourse} style={{ maxWidth: 560, marginBottom: 20 }}>
        <h3 style={{ marginTop: 0 }}>Add course</h3>
        <label>Course code</label><input className="input" required placeholder="e.g. ANA 201" value={courseForm.code} onChange={e => setCourseForm({ ...courseForm, code: e.target.value })} />
        <label>Course title</label><input className="input" required placeholder="e.g. Human Anatomy" value={courseForm.title} onChange={e => setCourseForm({ ...courseForm, title: e.target.value })} />
        <label>Description</label><textarea className="input" rows={2} value={courseForm.description} onChange={e => setCourseForm({ ...courseForm, description: e.target.value })} />
        <button className="btn" style={{ marginTop: 16 }}><Plus size={15} /> Add course</button>
      </form>
      <div className="grid">{courses.map((c: Any) => (
        <div className="card" key={c.id}><span className="chip">{c.code}</span><h3>{c.title}</h3><p className="muted small">{c.description || ''}</p></div>
      ))}</div>
    </div>}
  </div>;
}

