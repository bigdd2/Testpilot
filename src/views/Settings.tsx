import { useEffect, useRef, useState } from 'react';
import { Bell, Camera, GraduationCap, Lock, Moon, Trash2, User } from 'lucide-react';
import { supabase } from '../supabase';
import { Avatar, errMsg, type Any } from '../shared';

function Toggle({ on, onChange, label }: Any) {
  return (
    <button type="button" role="switch" aria-checked={on} aria-label={label}
      className={'toggle' + (on ? ' on' : '')} onClick={() => onChange(!on)}>
      <span />
    </button>
  );
}

// Resize/compress on the phone before upload so slow networks send a small file.
async function shrinkImage(file: File): Promise<Blob> {
  const url = URL.createObjectURL(file);
  try {
    const img = await new Promise<HTMLImageElement>((resolve, reject) => {
      const i = new Image();
      i.onload = () => resolve(i);
      i.onerror = () => reject(new Error('That image could not be read. Try another photo.'));
      i.src = url;
    });
    const scale = Math.min(1, 512 / Math.max(img.naturalWidth, img.naturalHeight));
    const canvas = document.createElement('canvas');
    canvas.width = Math.max(1, Math.round(img.naturalWidth * scale));
    canvas.height = Math.max(1, Math.round(img.naturalHeight * scale));
    const ctx = canvas.getContext('2d');
    if (!ctx) throw new Error('That image could not be read. Try another photo.');
    ctx.fillStyle = '#fff'; ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
    return await new Promise<Blob>((resolve, reject) =>
      canvas.toBlob(b => b ? resolve(b) : reject(new Error('That image could not be read. Try another photo.')), 'image/jpeg', 0.85));
  } finally { URL.revokeObjectURL(url); }
}

export function Settings({ profile, email, userId, onProfile }: Any) {
  const [msg, setMsg] = useState(''); const [err, setErr] = useState('');
  const [busy, setBusy] = useState('');
  const [preview, setPreview] = useState('');
  const fileRef = useRef<HTMLInputElement>(null);

  const [f, setF] = useState({ name: '', phone: '', sex: '', matric: '', programme: '', university: '', faculty: '', department: '', level: '' });
  const [unis, setUnis] = useState<Any[]>([]); const [facs, setFacs] = useState<Any[]>([]);
  const [depts, setDepts] = useState<Any[]>([]); const [levels, setLevels] = useState<Any[]>([]);
  const set = (k: string, v: string) => setF(s => ({ ...s, [k]: v }));

  const [pw, setPw] = useState({ next: '', confirm: '' });
  const [push, setPush] = useState(true);
  const [examAlerts, setExamAlerts] = useState(() => localStorage.getItem('tp_exam_alerts') !== 'off');
  const [dark, setDark] = useState(() => localStorage.getItem('tp_theme') === 'dark');

  useEffect(() => {
    if (!profile) return;
    setF({
      name: profile.full_name || '', phone: profile.phone || '',
      sex: profile.sex || '', matric: profile.matric_number || '', programme: profile.programme || '',
      university: profile.university_id || '', faculty: profile.faculty_id || '',
      department: '', level: profile.academic_level_id || '',
    });
  }, [profile?.id]); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    supabase.from('universities').select('*').order('name').then(({ data }) => setUnis(data || []));
    supabase.from('academic_levels').select('*').order('sort_order').then(({ data }) => setLevels(data || []));
    supabase.from('student_preferences').select('*').eq('user_id', userId).maybeSingle()
      .then(({ data }) => {
        if (!data) return;
        setPush(data.notifications_enabled !== false);
        if (data.theme === 'dark' || data.theme === 'light') {
          const d = data.theme === 'dark';
          setDark(d); document.body.classList.toggle('dark', d);
          localStorage.setItem('tp_theme', d ? 'dark' : 'light');
        }
      });
  }, [userId]);

  useEffect(() => {
    if (!f.university) { setFacs([]); return; }
    supabase.from('faculties').select('*').eq('university_id', f.university).order('name')
      .then(({ data }) => setFacs(data || []));
  }, [f.university]);

  useEffect(() => {
    if (!f.faculty) { setDepts([]); return; }
    supabase.from('departments').select('*').eq('faculty_id', f.faculty).order('name')
      .then(({ data }) => {
        const list = data || []; setDepts(list);
        // Preselect the saved department once its list arrives.
        if (profile?.department_id) {
          const saved = list.find((d: Any) => d.id === profile.department_id);
          if (saved) setF(s => s.department ? s : { ...s, department: saved.name });
        }
      });
  }, [f.faculty]); // eslint-disable-line react-hooks/exhaustive-deps

  function flash(text: string) { setErr(''); setMsg(text); }

  async function changePhoto(file: File | undefined) {
    if (!file) return;
    setErr(''); setMsg('');
    if (!file.type.startsWith('image/')) { setErr('Please choose an image file (JPG or PNG).'); return; }
    if (file.size > 5 * 1024 * 1024) { setErr('That photo is too big. Please choose one under 5 MB.'); return; }
    setPreview(URL.createObjectURL(file));
    setBusy('photo');
    try {
      const blob = await shrinkImage(file);
      const path = `${userId}/avatar.jpg`;
      const { error: upErr } = await supabase.storage.from('avatars')
        .upload(path, blob, { upsert: true, contentType: 'image/jpeg' });
      if (upErr) throw new Error('Photo could not be uploaded. Check your connection and try again.');
      const { data: pub } = supabase.storage.from('avatars').getPublicUrl(path);
      const avatarUrl = `${pub.publicUrl}?v=${Date.now()}`;
      const { data, error } = await supabase.from('profiles')
        .update({ avatar_url: avatarUrl }).eq('id', userId).select().single();
      if (error) throw error;
      onProfile(data); setPreview('');
      flash('Profile photo updated.');
    } catch (e: any) { setErr(errMsg(e)); setPreview(''); }
    setBusy('');
    if (fileRef.current) fileRef.current.value = '';
  }

  async function removePhoto() {
    setBusy('photo'); setErr(''); setMsg('');
    try {
      await supabase.storage.from('avatars').remove([`${userId}/avatar.jpg`]);
      const { data, error } = await supabase.from('profiles')
        .update({ avatar_url: null }).eq('id', userId).select().single();
      if (error) throw error;
      onProfile(data); flash('Profile photo removed.');
    } catch (e: any) { setErr(errMsg(e)); }
    setBusy('');
  }

  async function saveProfile(e: any) {
    e.preventDefault(); setErr(''); setMsg('');
    if (!f.name.trim()) { setErr('Enter your full name.'); return; }
    let phone = f.phone.replace(/[\s-]/g, '');
    if (phone) {
      if (phone.startsWith('0')) phone = '+234' + phone.slice(1);
      if (!phone.startsWith('+234')) phone = '+234' + phone.replace(/^\+/, '');
      if (!/^\+234\d{10}$/.test(phone)) { setErr('Enter a valid Nigerian phone number, e.g. 0803 123 4567.'); return; }
    }
    setBusy('profile');
    const deptId = depts.find(d => d.name === f.department)?.id
      || (f.department ? profile?.department_id || null : null);
    const { data, error } = await supabase.from('profiles').update({
      full_name: f.name.trim(), phone: phone || null,
      sex: f.sex || null, matric_number: f.matric.trim() || null, programme: f.programme.trim() || null,
      university_id: f.university || null, faculty_id: f.faculty || null,
      department_id: deptId, academic_level_id: f.level || null,
    }).eq('id', userId).select().single();
    setBusy('');
    if (error) { setErr('Profile could not be saved. Check your connection and try again.'); return; }
    onProfile(data);
    flash('Profile saved.');
  }

  async function savePassword(e: any) {
    e.preventDefault(); setErr(''); setMsg('');
    if (pw.next.length < 8) { setErr('New password must be at least 8 characters.'); return; }
    if (pw.next !== pw.confirm) { setErr('The two passwords do not match.'); return; }
    setBusy('password');
    const { error } = await supabase.auth.updateUser({ password: pw.next });
    setBusy('');
    if (error) { setErr(errMsg(error)); return; }
    setPw({ next: '', confirm: '' });
    flash('Password changed. Use it next time you sign in.');
  }

  async function savePrefs(patch: Any) {
    const { error } = await supabase.from('student_preferences')
      .upsert({ user_id: userId, ...patch }, { onConflict: 'user_id' });
    if (error) setErr('That setting could not be saved to your account. It is saved on this phone for now.');
  }

  function togglePush(on: boolean) { setPush(on); savePrefs({ notifications_enabled: on }); }
  function toggleExamAlerts(on: boolean) {
    setExamAlerts(on);
    localStorage.setItem('tp_exam_alerts', on ? 'on' : 'off');
  }
  function toggleDark(on: boolean) {
    setDark(on);
    document.body.classList.toggle('dark', on);
    localStorage.setItem('tp_theme', on ? 'dark' : 'light');
    savePrefs({ theme: on ? 'dark' : 'light' });
  }

  const avatarSrc = preview || profile?.avatar_url || '';

  return <div className="wrap" style={{ maxWidth: 720 }}>
    <h1 style={{ marginTop: 0 }}>Settings</h1>
    {msg && <div className="ok">{msg}</div>}
    {err && <div className="err">{err}</div>}

    <div className="profile-card">
      <Avatar src={avatarSrc} name={profile?.full_name || email} size={64} />
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontWeight: 700, fontSize: 17 }}>{profile?.full_name || 'Student'}</div>
        <div className="small" style={{ opacity: .85, overflowWrap: 'anywhere' }}>{email}</div>
        <div style={{ display: 'flex', gap: 14, marginTop: 6, flexWrap: 'wrap' }}>
          <button type="button" className="linklike" disabled={busy === 'photo'}
            onClick={() => fileRef.current?.click()}>
            <Camera size={14} /> {busy === 'photo' ? 'Uploading…' : 'Change photo'}
          </button>
          {profile?.avatar_url && !preview && (
            <button type="button" className="linklike" disabled={busy === 'photo'} onClick={removePhoto}>
              <Trash2 size={14} /> Remove
            </button>
          )}
        </div>
        <input ref={fileRef} type="file" accept="image/*" hidden
          onChange={e => changePhoto(e.target.files?.[0])} />
      </div>
    </div>

    <p className="settings-head">Account</p>
    <form className="card" onSubmit={saveProfile}>
      <h3 style={{ marginTop: 0, display: 'flex', gap: 8, alignItems: 'center' }}><User size={17} /> Profile Information</h3>
      <p className="muted small" style={{ marginTop: -6 }}>View and update your profile.</p>
      <label>Full name</label>
      <input className="input" required value={f.name} onChange={e => set('name', e.target.value)} />
      <label>Phone (Nigeria)</label>
      <input className="input" placeholder="0803 123 4567" value={f.phone} onChange={e => set('phone', e.target.value)} />
      <label>Sex</label>
      <select className="input" value={f.sex} onChange={e => set('sex', e.target.value)}>
        <option value="">Select sex</option><option value="Male">Male</option><option value="Female">Female</option>
      </select>
      <label>Matric Number</label>
      <input className="input" placeholder="e.g. CSC/2024/0004D" value={f.matric} onChange={e => set('matric', e.target.value)} />
      <label>Programme</label>
      <input className="input" placeholder="e.g. Degree" value={f.programme} onChange={e => set('programme', e.target.value)} />
      <label>University</label>
      <select className="input" value={f.university}
        onChange={e => { set('university', e.target.value); set('faculty', ''); set('department', ''); }}>
        <option value="">Select university</option>
        {unis.map(u => <option key={u.id} value={u.id}>{u.name}</option>)}
      </select>
      <label>Faculty</label>
      <select className="input" value={f.faculty} disabled={!f.university}
        onChange={e => { set('faculty', e.target.value); set('department', ''); }}>
        <option value="">Select faculty</option>
        {facs.map(x => <option key={x.id} value={x.id}>{x.name}</option>)}
      </select>
      <label>Department</label>
      {depts.length
        ? <select className="input" value={f.department} onChange={e => set('department', e.target.value)}>
            <option value="">Select department</option>
            {depts.map(d => <option key={d.id} value={d.name}>{d.name}</option>)}
          </select>
        : <input className="input" placeholder="e.g. Anatomy" value={f.department}
            onChange={e => set('department', e.target.value)} />}
      <label>Level</label>
      <select className="input" value={f.level} onChange={e => set('level', e.target.value)}>
        <option value="">Select level</option>
        {levels.map(l => <option key={l.id} value={l.id}>{l.label}</option>)}
      </select>
      <button className="btn" style={{ marginTop: 18 }} disabled={busy === 'profile'}>
        {busy === 'profile' ? 'Saving…' : 'Save profile'}
      </button>
    </form>

    <form className="card" style={{ marginTop: 16 }} onSubmit={savePassword}>
      <h3 style={{ marginTop: 0, display: 'flex', gap: 8, alignItems: 'center' }}><Lock size={17} /> Change Password</h3>
      <p className="muted small" style={{ marginTop: -6 }}>Update your password.</p>
      <label>New password</label>
      <input className="input" type="password" autoComplete="new-password" value={pw.next}
        onChange={e => setPw({ ...pw, next: e.target.value })} />
      <label>Confirm new password</label>
      <input className="input" type="password" autoComplete="new-password" value={pw.confirm}
        onChange={e => setPw({ ...pw, confirm: e.target.value })} />
      <button className="btn" style={{ marginTop: 18 }} disabled={busy === 'password'}>
        {busy === 'password' ? 'Changing…' : 'Change password'}
      </button>
    </form>

    <p className="settings-head">Notifications</p>
    <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
      <div className="setting-row">
        <Bell size={18} />
        <div style={{ flex: 1 }}><strong>Push Notifications</strong>
          <div className="muted small">Saved to your account.</div></div>
        <Toggle on={push} onChange={togglePush} label="Push Notifications" />
      </div>
      <div className="setting-row" style={{ borderTop: '1px solid #EAECF0' }}>
        <GraduationCap size={18} />
        <div style={{ flex: 1 }}><strong>Examination Alerts</strong>
          <div className="muted small">Saved on this phone.</div></div>
        <Toggle on={examAlerts} onChange={toggleExamAlerts} label="Examination Alerts" />
      </div>
    </div>

    <p className="settings-head">Preferences</p>
    <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
      <div className="setting-row">
        <Moon size={18} />
        <div style={{ flex: 1 }}><strong>Dark Mode</strong>
          <div className="muted small">Easier on the eyes at night.</div></div>
        <Toggle on={dark} onChange={toggleDark} label="Dark Mode" />
      </div>
    </div>
  </div>;
}

// Profile page: navy card (photo, name, email, Sex | Level), then
// Academic Information.
export function ProfilePage({ profile, email, go }: Any) {
  const [names, setNames] = useState<Any>({});
  useEffect(() => {
    if (!profile) return;
    let cancelled = false;
    (async () => {
      const look = async (table: string, id: string | null, col = 'name') => {
        if (!id) return '';
        const { data } = await supabase.from(table).select(col).eq('id', id).maybeSingle();
        return (data as Any)?.[col] || '';
      };
      const [university, faculty, department, level] = await Promise.all([
        look('universities', profile.university_id),
        look('faculties', profile.faculty_id),
        look('departments', profile.department_id),
        look('academic_levels', profile.academic_level_id, 'label'),
      ]);
      if (!cancelled) setNames({ university, faculty, department, level });
    })();
    return () => { cancelled = true; };
  }, [profile?.id, profile?.university_id, profile?.faculty_id, profile?.department_id, profile?.academic_level_id]); // eslint-disable-line react-hooks/exhaustive-deps

  const orEmpty = (v: any) => (v ? String(v) : 'Not added yet');
  const rows: [string, any][] = [
    ['Matric Number', profile?.matric_number],
    ['University', names.university],
    ['Faculty', names.faculty],
    ['Department', names.department],
    ['Programme', profile?.programme],
    ['Phone Number', profile?.phone],
  ];
  return <div className="wrap" style={{ maxWidth: 640 }}>
    <h1 style={{ marginTop: 0 }}>Profile</h1>
    <div className="profile-hero">
      <Avatar src={profile?.avatar_url} name={profile?.full_name || email} size={96} />
      <div className="profile-hero-name">{profile?.full_name || 'Student'}</div>
      <div className="small" style={{ opacity: .85, overflowWrap: 'anywhere' }}>{email}</div>
      <div className="profile-hero-stats">
        <div><strong>{orEmpty(profile?.sex)}</strong><span>Sex</span></div>
        <div><strong>{orEmpty(names.level)}</strong><span>Level</span></div>
      </div>
    </div>
    <div className="card" style={{ marginTop: 18 }}>
      <h3 style={{ marginTop: 0 }}>Academic Information</h3>
      {rows.map(([label, value]) => (
        <div className="profile-row" key={label}>
          <span className="muted">{label}</span>
          <strong style={{ overflowWrap: 'anywhere' }}>{orEmpty(value)}</strong>
        </div>
      ))}
      <button className="btn" style={{ marginTop: 18 }} onClick={() => go('settings')}>
        Edit profile
      </button>
      <p className="muted small" style={{ marginBottom: 0 }}>
        Add or change your matric number, sex, programme, photo and other details in Settings.
      </p>
    </div>
  </div>;
}
