import { useEffect, useState } from 'react';
import { supabase } from '../supabase';
import { errMsg, type Any } from '../shared';

export function Login({ go, afterAuth }: Any) {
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

export function Register({ go }: Any) {
  const [f, setF] = useState({ name: '', email: '', phone: '', password: '', sex: '', matric: '', programme: '', university: '', faculty: '', department: '', level: '' });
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
    if (!['Male', 'Female'].includes(f.sex)) { setErr('Please select your sex.'); return; }
    setBusy(true);
    const email = f.email.trim().toLowerCase();
    const { error } = await supabase.auth.signUp({
      email, password: f.password,
      options: { data: { full_name: f.name.trim(), phone, sex: f.sex, matric_number: f.matric.trim() || null, programme: f.programme.trim() || null } },
    });
    setBusy(false);
    if (error) { setErr(/rate|too many/i.test(error.message) ? 'Too many emails sent. Please wait a while and try again.' : errMsg(error)); return; }
    const deptId = depts.find(d => d.name === f.department)?.id || null;
    localStorage.setItem('tp_pending_profile', JSON.stringify({
      full_name: f.name.trim(), phone, sex: f.sex,
      matric_number: f.matric.trim() || null, programme: f.programme.trim() || null,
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
      <label>Sex</label>
      <select className="input" required value={f.sex} onChange={e => set('sex', e.target.value)}>
        <option value="">Select sex</option><option value="Male">Male</option><option value="Female">Female</option>
      </select>
      <label>Matric Number <span className="muted">(optional)</span></label>
      <input className="input" placeholder="e.g. CSC/2024/0004D" value={f.matric} onChange={e => set('matric', e.target.value)} />
      <label>Programme <span className="muted">(optional)</span></label>
      <input className="input" placeholder="e.g. Degree" value={f.programme} onChange={e => set('programme', e.target.value)} />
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

export function Verify({ go, afterAuth }: Any) {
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

export function Forgot({ go }: Any) {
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

