import { Suspense, lazy, useCallback, useEffect, useRef, useState } from 'react';
import type { Session } from '@supabase/supabase-js';
import { BarChart3, BookOpen, Bookmark, ChevronDown, ChevronRight, GraduationCap, LayoutDashboard, Library, LogOut, Menu, Play, Settings as SettingsIcon, Shield, User, Timer, Trophy, X } from 'lucide-react';
import { Avatar, type Any } from './shared';
import { withTimeoutRetry } from './net';

// Heavy views load only when opened, so landing/login stay small on slow 3G.
const Login = lazy(() => import('./views/AuthViews').then(m => ({ default: m.Login })));
const Register = lazy(() => import('./views/AuthViews').then(m => ({ default: m.Register })));
const Verify = lazy(() => import('./views/AuthViews').then(m => ({ default: m.Verify })));
const Forgot = lazy(() => import('./views/AuthViews').then(m => ({ default: m.Forgot })));
const Dashboard = lazy(() => import('./views/DashboardCourses').then(m => ({ default: m.Dashboard })));
const Courses = lazy(() => import('./views/DashboardCourses').then(m => ({ default: m.Courses })));
const CourseDetail = lazy(() => import('./views/DashboardCourses').then(m => ({ default: m.CourseDetail })));
const Practice = lazy(() => import('./views/Practice').then(m => ({ default: m.Practice })));
const Cbt = lazy(() => import('./views/Cbt').then(m => ({ default: m.Cbt })));
const History = lazy(() => import('./views/HistoryEtc').then(m => ({ default: m.History })));
const Leaderboard = lazy(() => import('./views/HistoryEtc').then(m => ({ default: m.Leaderboard })));
const Bookmarks = lazy(() => import('./views/HistoryEtc').then(m => ({ default: m.Bookmarks })));
const Admin = lazy(() => import('./views/Admin').then(m => ({ default: m.Admin })));
const Settings = lazy(() => import('./views/Settings').then(m => ({ default: m.Settings })));
const ProfilePage = lazy(() => import('./views/Settings').then(m => ({ default: m.ProfilePage })));

type View = 'landing'|'login'|'register'|'verify'|'forgot'|'dashboard'|'courses'|'course'|'practice'|'cbt'|'history'|'leaderboard'|'bookmarks'|'profile'|'settings'|'admin';

function Skeleton() {
  return (
    <div className="wrap" aria-busy="true" aria-label="Loading">
      <div className="skeleton" style={{ height: 34, width: '45%', marginBottom: 16 }} />
      <div className="skeleton" style={{ height: 18, width: '70%', marginBottom: 28 }} />
      <div className="grid">
        {[0, 1, 2].map(i => <div key={i} className="skeleton" style={{ height: 140 }} />)}
      </div>
      <p className="muted small" style={{ marginTop: 18 }}>Loading… Please wait</p>
    </div>
  );
}

export default function App() {
  const [view, setView] = useState<View>('landing');
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<Any | null>(null);
  const [courses, setCourses] = useState<Any[]>([]);
  const [topics, setTopics] = useState<Any[]>([]);
  const [qCounts, setQCounts] = useState<Record<string, number>>({});
  const [tCounts, setTCounts] = useState<Record<string, number>>({});
  const [selectedCourse, setSelectedCourse] = useState<Any | null>(null);
  const [toast, setToast] = useState(''); const [menuOpen, setMenuOpen] = useState(false); const [examOpen, setExamOpen] = useState(false);
  const [slow, setSlow] = useState(false);
  const [configured, setConfigured] = useState(true);
  const sbRef = useRef<any>(null);

  const isAdmin = profile && ['admin', 'super_admin'].includes(profile.role);
  const confirmed = Boolean(session?.user?.email_confirmed_at);
  const courseName = (id: string) => { const c = courses.find(x => x.id === id); return c ? `${c.code} ${c.title}` : ''; };

  // Supabase client is fetched lazily so it never blocks first paint.
  const getSb = useCallback(async () => {
    if (!sbRef.current) {
      const mod = await import('./supabase');
      sbRef.current = mod.supabase;
      setConfigured(mod.supabaseConfigured);
    }
    return sbRef.current;
  }, []);

  const loadProfile = useCallback(async (userId: string) => {
    const supabase = await getSb();
    const { data, error } = await withTimeoutRetry<any>(() =>
      supabase.from('profiles').select('*').eq('id', userId).single());
    if (error) throw error;
    setProfile(data || null);
    // Apply the saved theme preference (non-blocking).
    supabase.from('student_preferences').select('theme').eq('user_id', userId).maybeSingle()
      .then(({ data: prefs }: Any) => {
        if (prefs?.theme === 'dark' || prefs?.theme === 'light') {
          document.body.classList.toggle('dark', prefs.theme === 'dark');
          localStorage.setItem('tp_theme', prefs.theme);
        }
      }).catch(() => {});
    try {
      const pending = JSON.parse(localStorage.getItem('tp_pending_profile') || 'null');
      if (pending && data) {
        // Fill only still-empty fields (incl. sex/matric/programme) so a
        // registration saved before email confirmation is never lost,
        // and later edits are never overwritten by stale pending data.
        const patch: Any = {};
        Object.entries(pending).forEach(([k, v]) => { if (v != null && v !== '' && !data[k]) patch[k] = v; });
        if (Object.keys(patch).length) {
          const { data: upd } = await supabase.from('profiles').update(patch).eq('id', userId).select().single();
          if (upd) setProfile(upd);
        }
        localStorage.removeItem('tp_pending_profile');
      }
    } catch { /* ignore */ }
  }, [getSb]);

  const loadCatalog = useCallback(async () => {
    const supabase = await getSb();
    const [c, t, q] = await withTimeoutRetry<any>(() => Promise.all([
      supabase.from('courses').select('*').eq('status', 'published').order('code'),
      supabase.from('topics').select('*').order('title'),
      supabase.from('questions').select('course_id, topic_id').eq('status', 'published'),
    ]));
    if (c.error || t.error || q.error) throw (c.error || t.error || q.error);
    if (c.data) setCourses(c.data);
    if (t.data) setTopics(t.data);
    if (q.data) {
      const cc: Record<string, number> = {}, tc: Record<string, number> = {};
      q.data.forEach((r: Any) => { cc[r.course_id] = (cc[r.course_id] || 0) + 1; if (r.topic_id) tc[r.topic_id] = (tc[r.topic_id] || 0) + 1; });
      setQCounts(cc); setTCounts(tc);
    }
  }, [getSb]);

  const loadAccount = useCallback(async (userId: string) => {
    try {
      await Promise.all([loadProfile(userId), loadCatalog()]);
      setSlow(false);
    } catch {
      setSlow(true);
    }
  }, [loadProfile, loadCatalog]);

  useEffect(() => { document.body.classList.toggle('dark', localStorage.getItem('tp_theme') === 'dark'); }, []);

  // Render landing immediately; check the saved session in the background.
  useEffect(() => {
    let cancelled = false;
    let unsub: (() => void) | undefined;
    (async () => {
      // Signed-out visitors never download the Supabase client on landing.
      const hasStoredSession = Object.keys(localStorage).some(k => k.startsWith('sb-') && k.endsWith('-auth-token'));
      if (!hasStoredSession) return;
      try {
        const supabase = await getSb();
        const { data } = await withTimeoutRetry<any>(() => supabase.auth.getSession());
        if (cancelled) return;
        setSession(data.session);
        if (data.session?.user?.email_confirmed_at) {
          setView('dashboard');
          loadAccount(data.session.user.id);
        }
        const { data: sub } = supabase.auth.onAuthStateChange((_e: any, s: any) => setSession(s));
        unsub = () => sub.subscription.unsubscribe();
      } catch {
        if (!cancelled) setSlow(true);
      }
    })();
    return () => { cancelled = true; unsub?.(); };
  }, [getSb, loadAccount]);

  async function afterAuth() {
    setView('dashboard');
    try {
      const supabase = await getSb();
      const { data } = await withTimeoutRetry<any>(() => supabase.auth.getSession());
      setSession(data.session);
      if (data.session) loadAccount(data.session.user.id);
    } catch {
      setSlow(true);
    }
  }

  async function logout() {
    try { const supabase = await getSb(); await supabase.auth.signOut(); } catch { /* still clear locally */ }
    setSession(null); setProfile(null); setView('landing'); setMenuOpen(false); setExamOpen(false);
  }

  function go(v: View) {
    if (['dashboard','courses','course','practice','cbt','history','leaderboard','bookmarks','profile','settings','admin'].includes(v) && !(session && confirmed)) { setView('login'); return; }
    if (v === 'admin' && !isAdmin) { setToast('Admin access only.'); setView('dashboard'); return; }
    setView(v); setMenuOpen(false); setExamOpen(false);
  }

  async function retryLoad() {
    setSlow(false);
    if (session?.user) { await loadAccount(session.user.id); return; }
    try {
      const supabase = await getSb();
      const { data } = await withTimeoutRetry<any>(() => supabase.auth.getSession());
      setSession(data.session);
      if (data.session?.user?.email_confirmed_at) {
        setView('dashboard');
        await loadAccount(data.session.user.id);
      }
    } catch {
      setSlow(true);
    }
  }

  return (
    <div>
      <header className="topbar">
        <div className="logo" onClick={() => go(session && confirmed ? 'dashboard' : 'landing')} style={{ cursor: 'pointer' }}>
          <GraduationCap color="#172B4D" /> Test<span>Pilot</span>
        </div>
        {session && confirmed ? (
          <>
            <button type="button" className="hamburger" aria-label="Menu" onClick={() => setMenuOpen(o => !o)}>{menuOpen ? <X size={22} /> : <Menu size={22} />}</button>
            <div className={"menu-panel" + (menuOpen ? " open" : "")}>
            <div className="menu-profile">
              <Avatar src={profile?.avatar_url} name={profile?.full_name || session.user.email} size={56} onClick={() => go('profile')} />
              <strong style={{ marginTop: 6 }}>{profile?.full_name || 'Student'}{isAdmin ? ' · Admin' : ''}</strong>
              <span className="small muted" style={{ overflowWrap: 'anywhere' }}>{session.user.email}</span>
            </div>
            <nav className={"nav" + (menuOpen ? " open" : "")}>
              <button className={view === 'dashboard' ? 'active' : ''} onClick={() => go('dashboard')}><LayoutDashboard size={15} /> Dashboard</button>
              <button className={view === 'courses' || view === 'course' ? 'active' : ''} onClick={() => go('courses')}><Library size={15} /> Courses</button>
              <span className="exam-wrap">
                <button className={view === 'practice' || view === 'cbt' ? 'active' : ''} aria-expanded={examOpen}
                  onClick={() => setExamOpen(o => !o)}>
                  <BookOpen size={15} /> Examinations {examOpen ? <ChevronDown size={14} /> : <ChevronRight size={14} />}
                </button>
                <span className={"exam-sub" + (examOpen ? " open" : "")}>
                  <button className={view === 'practice' ? 'active' : ''} onClick={() => go('practice')}><BookOpen size={15} /> Practice</button>
                  <button className={view === 'cbt' ? 'active' : ''} onClick={() => go('cbt')}><Timer size={15} /> CBT Exam</button>
                </span>
              </span>
              <button className={view === 'history' ? 'active' : ''} onClick={() => go('history')}><BarChart3 size={15} /> History</button>
              <button className={view === 'leaderboard' ? 'active' : ''} onClick={() => go('leaderboard')}><Trophy size={15} /> Leaderboard</button>
              <button className={view === 'bookmarks' ? 'active' : ''} onClick={() => go('bookmarks')}><Bookmark size={15} /> Bookmarks</button>
              <button className={view === 'profile' ? 'active' : ''} onClick={() => go('profile')}><User size={15} /> My Profile</button>
              <button className={view === 'settings' ? 'active' : ''} onClick={() => go('settings')}><SettingsIcon size={15} /> Settings</button>
              {isAdmin && <button className={view === 'admin' ? 'active' : ''} onClick={() => go('admin')}><Shield size={15} /> Admin</button>}
            </nav>
            <div className={"userbox" + (menuOpen ? " open" : "")}>
              <Avatar src={profile?.avatar_url} name={profile?.full_name || session.user.email} size={30} onClick={() => go('profile')} />
              <span className="small muted">{profile?.full_name || session.user.email}{isAdmin ? ' · Admin' : ''}</span>
              <button className="btn ghost" onClick={logout}><LogOut size={15} /> Log out</button>
            </div>
            </div>
          </>
        ) : (
          <div style={{ marginLeft: 'auto', display: 'flex', gap: 10 }}>
            <button className="btn ghost" onClick={() => setView('login')}>Sign in</button>
            <button className="btn" onClick={() => setView('register')}>Create account</button>
          </div>
        )}
      </header>

      {!configured && <div className="wrap" style={{ paddingBottom: 0 }}><div className="err">Configuration missing: set VITE_SUPABASE_PUBLISHABLE_KEY in Vercel environment variables, then redeploy.</div></div>}
      {slow && (
        <div className="wrap" style={{ paddingBottom: 0 }}>
          <div className="err" role="alert" style={{ display: 'flex', gap: 12, alignItems: 'center', flexWrap: 'wrap' }}>
            <span style={{ flex: 1 }}>Connection is slow. Tap to Retry</span>
            <button type="button" className="btn" onClick={retryLoad}>Retry</button>
          </div>
        </div>
      )}
      {toast && <div className="wrap" style={{ paddingBottom: 0 }}><div className="ok">{toast} <button onClick={() => setToast('')} style={{ float: 'right', border: 0, background: 'none' }}>✕</button></div></div>}

      <Suspense fallback={<Skeleton />}>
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
        {session && confirmed && view === 'profile' && <ProfilePage profile={profile} email={session.user.email} go={go} />}
        {session && confirmed && view === 'settings' && <Settings profile={profile} email={session.user.email} userId={session.user.id} onProfile={setProfile} />}
        {session && confirmed && view === 'admin' && isAdmin && <Admin courses={courses} topics={topics} reload={loadCatalog} profile={profile} />}
      </Suspense>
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
