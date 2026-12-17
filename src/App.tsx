import { useEffect, useMemo, useRef, useState } from 'react';
import type { Session } from '@supabase/supabase-js';
import { BookOpen, Bookmark, ChevronDown, ChevronRight, Clock, Flag, GraduationCap, LayoutDashboard, Library, LogOut, Play, Plus, Search, Shield, Timer, Trophy, BarChart3, Menu, X } from 'lucide-react';
import { supabase, supabaseConfigured } from './supabase';

type Any = Record<string, any>;
type View = 'landing'|'login'|'register'|'verify'|'forgot'|'dashboard'|'courses'|'course'|'practice'|'cbt'|'history'|'leaderboard'|'bookmarks'|'admin';

const errMsg = (e: any) => e?.message || String(e || 'Something went wrong');
const pct = (a: number, b: number) => b ? Math.round((a / b) * 100) : 0;

function optionsOf(q: Any): { label: string; text: string }[] {
  const o = q.options;
  if (Array.isArray(o)) return o.map((x: any) => ({ label: x.label, text: x.option_text ?? x.text ?? '' })).sort((a,b)=>a.label.localeCompare(b.label));
  if (o && typeof o === 'object') return Object.entries(o).map(([label, text]) => ({ label, text: String((text as any)?.option_text ?? text) })).sort((a,b)=>a.label.localeCompare(b.label));
  return [];
}

export default function App() {
  const [view, setView] = useState<View>('landing');
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<Any | null>(null);
  const [loading, setLoading] = useState(true);
  const [courses, setCourses] = useState<Any[]>([]);
  const [topics, setTopics] = useState<Any[]>([]);
  const [qCounts, setQCounts] = useState<Record<string, number>>({});
  const [tCounts, setTCounts] = useState<Record<string, number>>({});
  const [selectedCourse, setSelectedCourse] = useState<Any | null>(null);
  const [toast, setToast] = useState(''); const [menuOpen, setMenuOpen] = useState(false);

  const isAdmin = profile && ['admin', 'super_admin'].includes(profile.role);
  const confirmed = Boolean(session?.user?.email_confirmed_at);
  const courseName = (id: string) => { const c = courses.find(x => x.id === id); return c ? `${c.code} ${c.title}` : ''; };

  async function loadProfile(userId: string) {
    const { data } = await supabase.from('profiles').select('*').eq('id', userId).single();
    setProfile(data || null);
    // Apply pending registration details once
    try {
      const pending = JSON.parse(localStorage.getItem('tp_pending_profile') || 'null');
      if (pending && data && !data.university_id) {
        const { data: upd } = await supabase.from('profiles').update(pending).eq('id', userId).select().single();
        if (upd) setProfile(upd);
        localStorage.removeItem('tp_pending_profile');
      }
    } catch { /* ignore */ }
  }

  async function loadCatalog() {
    const [c, t, q] = await Promise.all([
      supabase.from('courses').select('*').eq('status', 'published').order('code'),
      supabase.from('topics').select('*').order('title'),
      supabase.from('questions').select('course_id, topic_id').eq('status', 'published'),
    ]);
    if (c.data) setCourses(c.data);
    if (t.data) setTopics(t.data);
    if (q.data) {
      const cc: Record<string, number> = {}, tc: Record<string, number> = {};
      q.data.forEach((r: Any) => { cc[r.course_id] = (cc[r.course_id] || 0) + 1; if (r.topic_id) tc[r.topic_id] = (tc[r.topic_id] || 0) + 1; });
      setQCounts(cc); setTCounts(tc);
    }
  }

  useEffect(() => {
    supabase.auth.getSession().then(async ({ data }) => {
      setSession(data.session);
      if (data.session?.user?.email_confirmed_at) {
        await loadProfile(data.session.user.id);
        await loadCatalog();
        setView('dashboard');
      }
      setLoading(false);
    });
    const { data: sub } = supabase.auth.onAuthStateChange((_e, s) => setSession(s));
    return () => sub.subscription.unsubscribe();
  }, []);

  async function afterAuth() {
    const { data } = await supabase.auth.getSession();
    setSession(data.session);
    if (data.session) { await loadProfile(data.session.user.id); await loadCatalog(); }
    setView('dashboard');
  }

  async function logout() {
    await supabase.auth.signOut();
    setSession(null); setProfile(null); setView('landing');
  }

  function go(v: View) {
    if (['dashboard','courses','course','practice','cbt','history','leaderboard','bookmarks','admin'].includes(v) && !(session && confirmed)) { setView('login'); return; }
    if (v === 'admin' && !isAdmin) { setToast('Admin access only.'); setView('dashboard'); return; }
    setView(v); setMenuOpen(false);
  }

  if (loading) return <div className="wrap"><p>Loading TestPilot…</p></div>;

  return (
    <div>
      <header className="topbar">
        <div className="logo" onClick={() => go(session && confirmed ? 'dashboard' : 'landing')} style={{ cursor: 'pointer' }}>
          <GraduationCap color="#172B4D" /> Test<span>Pilot</span>
        </div>
        {session && confirmed ? (
          <>
            <button type="button" className="hamburger" aria-label="Menu" onClick={() => setMenuOpen(o => !o)}>{menuOpen ? <X size={22} /> : <Menu size={22} />}</button>
            <nav className={"nav" + (menuOpen ? " open" : "")}>
              {([['dashboard','Dashboard',LayoutDashboard],['courses','Courses',Library],['practice','Practice',BookOpen],['cbt','CBT Exam',Timer],['history','History',BarChart3],['leaderboard','Leaderboard',Trophy],['bookmarks','Bookmarks',Bookmark]] as const).map(([v, label, Icon]) => (
                <button key={v} className={view === v ? 'active' : ''} onClick={() => go(v)}><Icon size={15} style={{ verticalAlign: -2 }} /> {label}</button>
              ))}
              {isAdmin && <button className={view === 'admin' ? 'active' : ''} onClick={() => go('admin')}><Shield size={15} style={{ verticalAlign: -2 }} /> Admin</button>}
            </nav>
            <div className="userbox" style={{ marginLeft: 'auto', display: 'flex', gap: 10, alignItems: 'center' }}>
              <span className="small muted">{profile?.full_name || session.user.email}{isAdmin ? ' · Admin' : ''}</span>
              <button className="btn ghost" onClick={logout}><LogOut size={15} /> Log out</button>
            </div>
          </>
        ) : (
          <div style={{ marginLeft: 'auto', display: 'flex', gap: 10 }}>
            <button className="btn ghost" onClick={() => setView('login')}>Sign in</button>
            <button className="btn" onClick={() => setView('register')}>Create account</button>
          </div>
        )}
      </header>

      {!supabaseConfigured && <div className="wrap" style={{ paddingBottom: 0 }}><div className="err">Configuration missing: set VITE_SUPABASE_PUBLISHABLE_KEY in Vercel environment variables, then redeploy.</div></div>}
      {toast && <div className="wrap" style={{ paddingBottom: 0 }}><div className="ok">{toast} <button onClick={() => setToast('')} style={{ float: 'right', border: 0, background: 'none' }}>✕</button></div></div>}

      {view === 'landing' && <Landing go={setView} loggedIn={Boolean(session && confirmed)} />}
      {view === 'login' && <Login go={setView} afterAuth={afterAuth} />}
      {view === 'register' && <Register go={setView} />}
      {view === 'verify' && <Verify go={setView} afterAuth={afterAuth} />}
      {view === 'forgot' && <Forgot go={setView} />}
      {session && confirmed && view === 'dashboard' && <Dashboard profile={profile} courses={courses} qCounts={qCounts} go={go} userId={session.user.id} />}
      {session && confirmed && view === 'courses' && <Courses courses={courses} qCounts={qCounts} open={(c: Any) => { setSelectedCourse(c); setView('course'); }} />}
      {session && confirmed && view === 'course' && selectedCourse && <CourseDetail course={selectedCourse} topics={topics.filter(t => t.course_id === selectedCourse.id)} tCounts={tCounts} go={go} />}
      {session && confirmed && view === 'practice' && <Practice courses={courses} topics={topics} qCounts={qCounts} tCounts={tCounts} courseName={courseName} userId={session.user.id} />}
      {session && confirmed && view === 'cbt' && <Cbt courses={courses} topics={topics} qCounts={qCounts} tCounts={tCounts} courseName={courseName} />}
      {session && confirmed && view === 'history' && <History userId={session.user.id} courseName={courseName} />}
      {session && confirmed && view === 'leaderboard' && <Leaderboard userId={session.user.id} />}
      {session && confirmed && view === 'bookmarks' && <Bookmarks userId={session.user.id} courseName={courseName} />}
      {session && confirmed && view === 'admin' && isAdmin && <Admin courses={courses} topics={topics} reload={loadCatalog} profile={profile} />}
    </div>
  );
}

function Landing({ go, loggedIn }: Any) {
  return (
    <div>
      <section className="hero">
        <span className="chip">University CBT &amp; Practice Platform</span>
        <h1>Prepare Smarter.<br />Practise Harder.</h1>
        <p className="muted" style={{ maxWidth: 620, margin: '0 auto 24px', fontSize: 17 }}>
          Practise multiple-choice questions, take timed CBT examinations, review answers after you finish, and track your performance across your courses.
        </p>
        {loggedIn
          ? <button className="btn" onClick={() => go('dashboard')}><Play size={16} /> Open dashboard</button>
          : <div style={{ display: 'flex', gap: 12, justifyContent: 'center', flexWrap: 'wrap' }}>
              <button className="btn" onClick={() => go('register')}>Create free account</button>
              <button className="btn secondary" onClick={() => go('login')}>Sign in</button>
            </div>}
      </section>
      <div className="wrap">
        <div className="grid">
          {[['Practice Centre', 'Tick one or more courses, pick topics inside each course, and practise up to 40 questions at a time.'],
            ['Timed CBT Exams', 'Real countdown, question navigation, mark for review, and secure server-side grading.'],
            ['Review After Finishing', 'Answers and explanations are revealed only after you finish — never during the test.'],
            ['Performance Tracking', 'Your practice, CBT scores, history and leaderboard position, saved to your account.']].map(([t, d]) => (
            <div className="card" key={t}><h3 style={{ marginTop: 0 }}>{t}</h3><p className="muted small">{d}</p></div>
          ))}
        </div>
      </div>
    </div>
  );
}

function Login({ go, afterAuth }: Any) {
  const [email, setEmail] = useState(''); const [password, setPassword] = useState('');
  const [err, setErr] = useState(''); const [busy, setBusy] = useState(false);
  async function submit(e: any) {
    e.preventDefault(); setBusy(true); setErr('');
    const { data, error } = await supabase.auth.signInWithPassword({ email: email.trim().toLowerCase(), password });
    setBusy(false);
    if (error) {
      if ((error as any).code === 'email_not_confirmed' || /confirm/i.test(error.message)) {
        localStorage.setItem('tp_verify_email', email.trim().toLowerCase()); go('verify'); return;
      }
      setErr('Email or password is incorrect.'); return;
    }
    if (!data.user?.email_confirmed_at) { localStorage.setItem('tp_verify_email', email.trim().toLowerCase()); go('verify'); return; }
    afterAuth();
  }
  return <div className="authbox"><div className="card">
    <h2 style={{ marginTop: 0 }}>Sign in to TestPilot</h2>
    {err && <div className="err">{err}</div>}
    <form onSubmit={submit}>
      <label>Email</label><input className="input" type="email" required value={email} onChange={e => setEmail(e.target.value)} />
      <label>Password</label><input className="input" type="password" required value={password} onChange={e => setPassword(e.target.value)} />
      <button className="btn" style={{ width: '100%', marginTop: 18 }} disabled={busy}>{busy ? 'Signing in…' : 'Sign in'}</button>
    </form>
    <p className="small muted">Forgot password? <a href="#" onClick={e => { e.preventDefault(); go('forgot'); }}>Reset with a code</a></p>
    <p className="small muted">No account? <a href="#" onClick={e => { e.preventDefault(); go('register'); }}>Create account</a></p>
  </div></div>;
}

function Register({ go }: Any) {
  const [f, setF] = useState({ name: '', email: '', phone: '', password: '', university: '', faculty: '', department: '', level: '' });
  const [unis, setUnis] = useState<Any[]>([]); const [facs, setFacs] = useState<Any[]>([]);
  const [depts, setDepts] = useState<Any[]>([]); const [levels, setLevels] = useState<Any[]>([]);
  const [err, setErr] = useState(''); const [busy, setBusy] = useState(false);
  const set = (k: string, v: string) => setF(s => ({ ...s, [k]: v }));

  useEffect(() => {
    supabase.from('universities').select('*').order('name').then(({ data }) => setUnis(data || []));
    supabase.from('academic_levels').select('*').order('sort_order').then(({ data }) => setLevels(data || []));
  }, []);
  useEffect(() => {
    if (!f.university) { setFacs([]); return; }
    supabase.from('faculties').select('*').eq('university_id', f.university).order('name').then(({ data }) => setFacs(data || []));
  }, [f.university]);
  useEffect(() => {
    if (!f.faculty) { setDepts([]); return; }
    supabase.from('departments').select('*').eq('faculty_id', f.faculty).order('name').then(({ data }) => setDepts(data || []));
  }, [f.faculty]);

  async function submit(e: any) {
    e.preventDefault(); setErr('');
    let phone = f.phone.replace(/[\s-]/g, '');
    if (phone.startsWith('0')) phone = '+234' + phone.slice(1);
    if (!phone.startsWith('+234')) phone = '+234' + phone.replace(/^\+/, '');
    if (!/^\+234\d{10}$/.test(phone)) { setErr('Enter a valid Nigerian phone number, e.g. 0803 123 4567.'); return; }
    if (f.password.length < 8) { setErr('Password must be at least 8 characters.'); return; }
    setBusy(true);
    const email = f.email.trim().toLowerCase();
    const { error } = await supabase.auth.signUp({
      email, password: f.password,
      options: { data: { full_name: f.name.trim(), phone } },
    });
    setBusy(false);
    if (error) { setErr(/rate|too many/i.test(error.message) ? 'Too many emails sent. Please wait a while and try again.' : errMsg(error)); return; }
    const deptId = depts.find(d => d.name === f.department)?.id || null;
    localStorage.setItem('tp_pending_profile', JSON.stringify({
      full_name: f.name.trim(), phone,
      university_id: f.university || null, faculty_id: f.faculty || null,
      department_id: deptId, academic_level_id: f.level || null,
    }));
    localStorage.setItem('tp_verify_email', email);
    go('verify');
  }
  return <div className="authbox"><div className="card">
    <h2 style={{ marginTop: 0 }}>Create your account</h2>
    <p className="small muted">We will email you a 6-digit confirmation code.</p>
    {err && <div className="err">{err}</div>}
    <form onSubmit={submit}>
      <label>Full name</label><input className="input" required value={f.name} onChange={e => set('name', e.target.value)} />
      <label>Email</label><input className="input" type="email" required value={f.email} onChange={e => set('email', e.target.value)} />
      <label>Phone (Nigeria)</label><input className="input" required placeholder="0803 123 4567" value={f.phone} onChange={e => set('phone', e.target.value)} />
      <label>Password</label><input className="input" type="password" required value={f.password} onChange={e => set('password', e.target.value)} />
      <label>University</label>
      <select className="input" required value={f.university} onChange={e => { set('university', e.target.value); set('faculty', ''); }}>
        <option value="">Select university</option>{unis.map(u => <option key={u.id} value={u.id}>{u.name}</option>)}
      </select>
      <label>Faculty</label>
      <select className="input" required value={f.faculty} onChange={e => set('faculty', e.target.value)} disabled={!f.university}>
        <option value="">Select faculty</option>{facs.map(x => <option key={x.id} value={x.id}>{x.name}</option>)}
      </select>
      <label>Department</label>
      {depts.length
        ? <select className="input" required value={f.department} onChange={e => set('department', e.target.value)}><option value="">Select department</option>{depts.map(d => <option key={d.id} value={d.name}>{d.name}</option>)}</select>
        : <input className="input" required placeholder="e.g. Anatomy" value={f.department} onChange={e => set('department', e.target.value)} />}
      <label>Level</label>
      <select className="input" required value={f.level} onChange={e => set('level', e.target.value)}>
        <option value="">Select level</option>{levels.map(l => <option key={l.id} value={l.id}>{l.label}</option>)}
      </select>
      <button className="btn" style={{ width: '100%', marginTop: 18 }} disabled={busy}>{busy ? 'Creating…' : 'Create account'}</button>
    </form>
    <p className="small muted">Already have an account? <a href="#" onClick={e => { e.preventDefault(); go('login'); }}>Sign in</a></p>
  </div></div>;
}

function Verify({ go, afterAuth }: Any) {
  const [email, setEmail] = useState(localStorage.getItem('tp_verify_email') || '');
  const [code, setCode] = useState(''); const [err, setErr] = useState(''); const [msg, setMsg] = useState(''); const [busy, setBusy] = useState(false);
  async function submit(e: any) {
    e.preventDefault(); setBusy(true); setErr('');
    let { error } = await supabase.auth.verifyOtp({ email: email.trim().toLowerCase(), token: code.trim(), type: 'signup' });
    if (error) ({ error } = await supabase.auth.verifyOtp({ email: email.trim().toLowerCase(), token: code.trim(), type: 'email' }));
    setBusy(false);
    if (error) { setErr('That code is incorrect or expired. Request a new code and try again.'); return; }
    afterAuth();
  }
  async function resend() {
    setErr(''); setMsg('');
    const { error } = await supabase.auth.resend({ type: 'signup', email: email.trim().toLowerCase() });
    if (error) setErr(/rate|too many/i.test(error.message) ? 'Too many emails sent. Please wait a while and try again.' : errMsg(error));
    else setMsg('A new 6-digit code has been sent to your email.');
  }
  return <div className="authbox"><div className="card">
    <h2 style={{ marginTop: 0 }}>Confirm your email</h2>
    <p className="small muted">Enter the 6-digit code sent from TestPilot to your email.</p>
    {err && <div className="err">{err}</div>}{msg && <div className="ok">{msg}</div>}
    <form onSubmit={submit}>
      <label>Email</label><input className="input" type="email" required value={email} onChange={e => setEmail(e.target.value)} />
      <label>6-digit code</label><input className="input" required inputMode="numeric" maxLength={6} value={code} onChange={e => setCode(e.target.value.replace(/\D/g, ''))} />
      <button className="btn" style={{ width: '100%', marginTop: 18 }} disabled={busy || code.length !== 6}>{busy ? 'Confirming…' : 'Confirm email'}</button>
    </form>
    <p className="small muted"><a href="#" onClick={e => { e.preventDefault(); resend(); }}>Resend code</a> · <a href="#" onClick={e => { e.preventDefault(); go('login'); }}>Back to sign in</a></p>
  </div></div>;
}

function Forgot({ go }: Any) {
  const [step, setStep] = useState(1); const [email, setEmail] = useState(''); const [code, setCode] = useState('');
  const [password, setPassword] = useState(''); const [err, setErr] = useState(''); const [msg, setMsg] = useState(''); const [busy, setBusy] = useState(false);
  async function send(e: any) {
    e.preventDefault(); setBusy(true); setErr('');
    const { error } = await supabase.auth.resetPasswordForEmail(email.trim().toLowerCase());
    setBusy(false);
    if (error) { setErr(/rate|too many/i.test(error.message) ? 'Too many emails sent. Please wait a while and try again.' : errMsg(error)); return; }
    setMsg('A 6-digit reset code has been sent from TestPilot.'); setStep(2);
  }
  async function reset(e: any) {
    e.preventDefault(); setBusy(true); setErr('');
    if (password.length < 8) { setErr('Password must be at least 8 characters.'); setBusy(false); return; }
    const { error } = await supabase.auth.verifyOtp({ email: email.trim().toLowerCase(), token: code.trim(), type: 'recovery' });
    if (error) { setBusy(false); setErr('That code is incorrect or expired.'); return; }
    const { error: e2 } = await supabase.auth.updateUser({ password });
    setBusy(false);
    if (e2) { setErr(errMsg(e2)); return; }
    await supabase.auth.signOut();
    setMsg('Password changed. Sign in with your new password.'); setStep(3);
  }
  return <div className="authbox"><div className="card">
    <h2 style={{ marginTop: 0 }}>Reset password</h2>
    {err && <div className="err">{err}</div>}{msg && <div className="ok">{msg}</div>}
    {step === 1 && <form onSubmit={send}>
      <label>Email</label><input className="input" type="email" required value={email} onChange={e => setEmail(e.target.value)} />
      <button className="btn" style={{ width: '100%', marginTop: 18 }} disabled={busy}>Send reset code</button>
    </form>}
    {step === 2 && <form onSubmit={reset}>
      <label>6-digit code</label><input className="input" required inputMode="numeric" maxLength={6} value={code} onChange={e => setCode(e.target.value.replace(/\D/g, ''))} />
      <label>New password</label><input className="input" type="password" required value={password} onChange={e => setPassword(e.target.value)} />
      <button className="btn" style={{ width: '100%', marginTop: 18 }} disabled={busy || code.length !== 6}>Change password</button>
    </form>}
    <p className="small muted"><a href="#" onClick={e => { e.preventDefault(); go('login'); }}>Back to sign in</a></p>
  </div></div>;
}

function Dashboard({ profile, courses, qCounts, go, userId }: Any) {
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
    <h1>Welcome{profile?.full_name ? `, ${profile.full_name.split(' ')[0]}` : ''}</h1>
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

function Courses({ courses, qCounts, open }: Any) {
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
          <p className="small"><strong>{qCounts[c.id] || 0}</strong> questions</p>
          <button className="btn secondary" onClick={() => open(c)}>View topics</button>
        </div>
      ))}
    </div>
    {list.length === 0 && <p className="muted">No course matches your search.</p>}
  </div>;
}

function CourseDetail({ course, topics, tCounts, go }: Any) {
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
function CourseTopicPicker({ courses, topics, qCounts, tCounts, selCourses, setSelCourses, selTopics, setSelTopics }: Any) {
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
        return <div className="course-row" key={c.id}>
          <input type="checkbox" checked={checked} onChange={() => toggleCourse(c)} style={{ marginTop: 3, width: 17, height: 17 }} />
          <div style={{ flex: 1 }}>
            <div onClick={() => toggleCourse(c)} style={{ cursor: 'pointer' }}>
              <strong>{c.code}</strong> {c.title} <span className="muted small">· {qCounts[c.id] || 0} questions</span>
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

function ReviewList({ items, courseName }: Any) {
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

function Practice({ courses, topics, qCounts, tCounts, courseName, userId }: Any) {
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

function Cbt({ courses, topics, qCounts, tCounts, courseName }: Any) {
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

function History({ userId, courseName }: Any) {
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

function Leaderboard({ userId }: Any) {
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

function Bookmarks({ userId, courseName }: Any) {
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

function Admin({ courses, topics, reload, profile }: Any) {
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
