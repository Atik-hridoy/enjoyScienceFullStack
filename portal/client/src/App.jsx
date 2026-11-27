import { useEffect, useState } from 'react';
import {
  BookOpen,
  Database,
  FileText,
  FlaskConical,
  LayoutDashboard,
  LogOut,
  RefreshCw,
  Users,
} from 'lucide-react';
import { api, clearSession, getStoredUser, getToken, saveSession } from './api.js';
import BooksTab from './components/BooksTab.jsx';
import LessonModal from './components/LessonModal.jsx';

const TABS = [
  { id: 'overview', label: 'Overview', icon: LayoutDashboard },
  { id: 'books', label: 'Books & Releases', icon: BookOpen },
  { id: 'lessons', label: 'Lessons', icon: FileText },
  { id: 'formulas', label: 'Formulas', icon: FlaskConical },
  { id: 'users', label: 'Users', icon: Users },
  { id: 'backups', label: 'Cloud Backups', icon: Database },
];

export default function App() {
  const [user, setUser] = useState(() => (getToken() ? getStoredUser() : null));
  const [tab, setTab] = useState('overview');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const [overview, setOverview] = useState(null);
  const [books, setBooks] = useState([]);
  const [lessons, setLessons] = useState([]);
  const [formulas, setFormulas] = useState([]);
  const [users, setUsers] = useState([]);
  const [backups, setBackups] = useState([]);

  const [lessonQuery, setLessonQuery] = useState('');
  const [lessonBook, setLessonBook] = useState('');
  const [finalJsonModal, setFinalJsonModal] = useState(null);
  const [finalViewRaw, setFinalViewRaw] = useState(false);
  const [finalChapterIdx, setFinalChapterIdx] = useState(0);
  const [formulaQuery, setFormulaQuery] = useState('');
  const [userQuery, setUserQuery] = useState('');
  const [editingLesson, setEditingLesson] = useState(null);
  const [onLessonSavedCb, setOnLessonSavedCb] = useState(null);

  async function loadTab(activeTab = tab) {
    setLoading(true);
    setError('');
    try {
      if (activeTab === 'overview') {
        setOverview(await api('/api/admin/overview'));
      } else if (activeTab === 'books') {
        setBooks(await api('/api/admin/books'));
      } else if (activeTab === 'lessons') {
        if (!books.length) setBooks(await api('/api/admin/books'));
        const params = new URLSearchParams();
        if (lessonBook) params.set('book_id', lessonBook);
        if (lessonQuery.trim()) params.set('q', lessonQuery.trim());
        setLessons(await api(`/api/admin/lessons?${params.toString()}`));
      } else if (activeTab === 'formulas') {
        const params = formulaQuery.trim()
          ? `?q=${encodeURIComponent(formulaQuery.trim())}`
          : '';
        setFormulas(await api(`/api/admin/formulas${params}`));
      } else if (activeTab === 'users') {
        const params = userQuery.trim() ? `?q=${encodeURIComponent(userQuery.trim())}` : '';
        setUsers(await api(`/api/admin/users${params}`));
      } else if (activeTab === 'backups') {
        setBackups(await api('/api/admin/backups'));
      }
    } catch (err) {
      setError(err.message);
      if (!getToken()) setUser(null);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    if (user) loadTab(tab);
  }, [user, tab]);

  if (!user) {
    return <LoginView onSuccess={(session) => setUser(session.user)} />;
  }

  async function togglePublished(book) {
    const updated = await api(`/api/admin/books/${book.id}`, {
      method: 'PATCH',
      body: { published: !book.published },
    });
    setBooks((prev) =>
      prev.map((b) => (b.id === book.id ? { ...b, published: updated.published } : b)),
    );
  }

  async function saveLesson(id, payload) {
    const updated = await api(`/api/admin/lessons/${id}`, { method: 'PATCH', body: payload });
    setLessons((prev) =>
      prev.map((l) => (l.id === id ? { ...l, title: updated.title, data: updated.data } : l)),
    );
    if (onLessonSavedCb) onLessonSavedCb(updated);
  }

  async function patchUser(id, payload) {
    const updated = await api(`/api/admin/users/${id}`, { method: 'PATCH', body: payload });
    setUsers((prev) => prev.map((u) => (u.id === id ? { ...u, ...updated } : u)));
  }

  function logout() {
    clearSession();
    setUser(null);
  }

  return (
    <div className="shell">
      <aside className="sidebar">
        <div className="sidebar-brand">
          <h2>সূত্র · Portal</h2>
          <small>React + Node Admin Studio</small>
        </div>
        {TABS.map((t) => {
          const Icon = t.icon;
          return (
            <button
              key={t.id}
              className={`nav-btn ${tab === t.id ? 'active' : ''}`}
              onClick={() => setTab(t.id)}
            >
              <Icon size={17} />
              {t.label}
            </button>
          );
        })}
        <div className="sidebar-foot">
          <div style={{ color: '#fff', fontWeight: 600 }}>{user.name}</div>
          <div style={{ marginBottom: 10 }}>{user.email}</div>
          <button className="nav-btn" onClick={logout} style={{ padding: '8px 10px' }}>
            <LogOut size={15} /> Sign out
          </button>
        </div>
      </aside>

      <main className="main">
        <div className="topbar">
          <h1>{TABS.find((t) => t.id === tab)?.label}</h1>
          <button className="btn secondary" onClick={() => loadTab(tab)} disabled={loading}>
            <RefreshCw size={14} /> {loading ? 'Refreshing...' : 'Refresh'}
          </button>
        </div>

        {error && <div className="alert">{error}</div>}

        {tab === 'overview' && overview && (
          <>
            <div className="toolbar">
              <span className={`badge ${overview.django_online ? 'lime' : 'coral'}`}>
                Django API: {overview.django_online ? 'Online' : 'Offline'} ({overview.django_url})
              </span>
              <span className="badge lavender">DB: {overview.db_mode.toUpperCase()}</span>
            </div>
            <div className="stats-grid">
              <Stat label="Books" value={overview.counts.books} />
              <Stat label="Chapters" value={overview.counts.chapters} />
              <Stat label="Lessons" value={overview.counts.lessons} />
              <Stat label="Formulas" value={overview.counts.formulas} />
              <Stat label="Supplements" value={overview.counts.supplements} />
              <Stat label="Pack Releases" value={overview.counts.releases} />
              <Stat label="Total Users" value={overview.counts.users} />
              <Stat label="Verified Users" value={overview.counts.verified_users} />
              <Stat label="Cloud Backups" value={overview.counts.backups} />
            </div>
          </>
        )}

        {tab === 'books' && (
          <BooksTab
            books={books}
            onBooksChange={setBooks}
            onTogglePublished={togglePublished}
            onOpenFinalJson={async (bookId) => {
              try {
                setError('');
                setFinalJsonModal(await api(`/api/admin/books/${bookId}/final-json`));
              } catch (err) {
                setError(err.message);
              }
            }}
            onOpenLabJson={async (chapterId) => {
              try {
                setError('');
                const lab = await api(`/api/admin/chapters/${chapterId}/lab-json`);
                setFinalViewRaw(true);
                setFinalJsonModal({
                  subject: { bn: `Visual Lab JSON · ${lab.chapter?.bn || chapterId}` },
                  curriculum: `${lab.subject?.en || ''} · ${lab.rive_specs?.length || 0} Rive Specs`,
                  total_chapters: 1,
                  total_lessons: lab.rive_specs?.length || 0,
                  ...lab,
                });
              } catch (err) {
                setError(err.message);
              }
            }}
            onEditLesson={(lesson, cb) => {
              setOnLessonSavedCb(() => cb);
              setEditingLesson(lesson);
            }}
            onError={setError}
          />
        )}

        {tab === 'lessons' && (
          <div className="card">
            <div className="toolbar">
              <select
                className="select"
                value={lessonBook}
                onChange={(e) => setLessonBook(e.target.value)}
              >
                <option value="">All Books</option>
                {books.map((b) => (
                  <option key={b.id} value={b.id}>
                    {b.title} ({b.level})
                  </option>
                ))}
              </select>
              <input
                className="input"
                placeholder="Search lesson title or body..."
                value={lessonQuery}
                onChange={(e) => setLessonQuery(e.target.value)}
              />
              <button className="btn" onClick={() => loadTab('lessons')}>
                Search
              </button>
            </div>
            <table>
              <thead>
                <tr>
                  <th>Lesson</th>
                  <th>Book / Chapter</th>
                  <th>Overview</th>
                  <th>Edit</th>
                </tr>
              </thead>
              <tbody>
                {lessons.map((l) => (
                  <tr key={l.id}>
                    <td>
                      <strong>{l.title}</strong>
                      <div className="mono" style={{ color: '#6c6b70' }}>
                        {l.id}
                      </div>
                    </td>
                    <td>
                      <div>{l.book_title}</div>
                      <small style={{ color: '#6c6b70' }}>{l.chapter_title}</small>
                    </td>
                    <td style={{ maxWidth: 360 }}>{l.data?.overview || '—'}</td>
                    <td>
                      <button className="btn sm secondary" onClick={() => setEditingLesson(l)}>
                        Edit
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {tab === 'formulas' && (
          <div className="card">
            <div className="toolbar">
              <input
                className="input"
                placeholder="Search formulas..."
                value={formulaQuery}
                onChange={(e) => setFormulaQuery(e.target.value)}
              />
              <button className="btn" onClick={() => loadTab('formulas')}>
                Search
              </button>
            </div>
            <table>
              <thead>
                <tr>
                  <th>ID</th>
                  <th>Title</th>
                  <th>Expression / Subject</th>
                </tr>
              </thead>
              <tbody>
                {formulas.map((f) => (
                  <tr key={f.id}>
                    <td className="mono">{f.id}</td>
                    <td>
                      <strong>{f.title}</strong>
                    </td>
                    <td className="mono">
                      {f.data?.expression || f.data?.latex || f.data?.formula || '—'}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {tab === 'users' && (
          <div className="card">
            <div className="toolbar">
              <input
                className="input"
                placeholder="Search by email or name..."
                value={userQuery}
                onChange={(e) => setUserQuery(e.target.value)}
              />
              <button className="btn" onClick={() => loadTab('users')}>
                Search
              </button>
            </div>
            <table>
              <thead>
                <tr>
                  <th>User</th>
                  <th>Level</th>
                  <th>Verified</th>
                  <th>Role</th>
                  <th>Active</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {users.map((u) => (
                  <tr key={u.id}>
                    <td>
                      <strong>{u.name}</strong>
                      <div className="mono" style={{ color: '#6c6b70' }}>
                        {u.email}
                      </div>
                    </td>
                    <td>
                      <select
                        className="select"
                        value={u.level}
                        onChange={(e) => patchUser(u.id, { level: e.target.value })}
                      >
                        <option value="SSC">SSC</option>
                        <option value="HSC">HSC</option>
                      </select>
                    </td>
                    <td>
                      <span className={`badge ${u.email_verified ? 'lime' : 'yellow'}`}>
                        {u.email_verified ? 'Verified' : 'Pending'}
                      </span>
                    </td>
                    <td>
                      <span className={`badge ${u.is_staff ? 'lavender' : 'muted'}`}>
                        {u.is_superuser ? 'Superuser' : u.is_staff ? 'Staff' : 'Student'}
                      </span>
                    </td>
                    <td>
                      <span className={`badge ${u.is_active ? 'lime' : 'coral'}`}>
                        {u.is_active ? 'Active' : 'Disabled'}
                      </span>
                    </td>
                    <td style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
                      <button
                        className="btn sm secondary"
                        onClick={() => patchUser(u.id, { email_verified: !u.email_verified })}
                      >
                        {u.email_verified ? 'Unverify' : 'Verify'}
                      </button>
                      <button
                        className="btn sm secondary"
                        onClick={() => patchUser(u.id, { is_staff: !u.is_staff })}
                      >
                        {u.is_staff ? 'Remove Staff' : 'Make Staff'}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {tab === 'backups' && (
          <div className="card">
            <table>
              <thead>
                <tr>
                  <th>User</th>
                  <th>Bookmarks</th>
                  <th>Notes</th>
                  <th>Reviews</th>
                  <th>Review Log</th>
                  <th>Updated</th>
                </tr>
              </thead>
              <tbody>
                {backups.map((b) => (
                  <tr key={b.id}>
                    <td>
                      <strong>{b.name}</strong>
                      <div className="mono" style={{ color: '#6c6b70' }}>
                        {b.email}
                      </div>
                    </td>
                    <td>{b.counts.bookmarks}</td>
                    <td>{b.counts.notes}</td>
                    <td>{b.counts.reviews}</td>
                    <td>{b.counts.review_log}</td>
                    <td className="mono">{String(b.updated_at)}</td>
                  </tr>
                ))}
                {!backups.length && (
                  <tr>
                    <td colSpan={6} style={{ color: '#6c6b70' }}>
                      No cloud backups uploaded yet.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        )}
      </main>

      {editingLesson && (
        <LessonModal
          lesson={editingLesson}
          onClose={() => setEditingLesson(null)}
          onSave={saveLesson}
        />
      )}
      {finalJsonModal && (
        <div
          className="modal-backdrop"
          onClick={() => {
            setFinalJsonModal(null);
            setFinalViewRaw(false);
            setFinalChapterIdx(0);
          }}
        >
          <div className="modal" style={{ maxWidth: 920 }} onClick={(e) => e.stopPropagation()}>
            <div className="topbar" style={{ marginBottom: 12 }}>
              <div>
                <h2>{finalJsonModal.subject?.bn || 'Final Enhanced JSON'}</h2>
                <div className="mono" style={{ color: '#6c6b70', marginTop: 2 }}>
                  {finalJsonModal.curriculum} · {finalJsonModal.total_chapters} chapters ·{' '}
                  {finalJsonModal.total_lessons} lessons
                </div>
              </div>
              <div style={{ display: 'flex', gap: 8 }}>
                <button
                  className="btn sm secondary"
                  onClick={() => setFinalViewRaw((v) => !v)}
                >
                  {finalViewRaw ? 'Structured View' : 'Raw JSON'}
                </button>
                <button
                  className="btn sm secondary"
                  onClick={() => {
                    setFinalJsonModal(null);
                    setFinalViewRaw(false);
                    setFinalChapterIdx(0);
                  }}
                >
                  Close
                </button>
              </div>
            </div>

            {finalViewRaw ? (
              <pre
                className="mono"
                style={{
                  background: '#f6f3ec',
                  padding: 14,
                  borderRadius: 12,
                  maxHeight: '65vh',
                  overflow: 'auto',
                  whiteSpace: 'pre-wrap',
                }}
              >
                {JSON.stringify(finalJsonModal, null, 2)}
              </pre>
            ) : (
              <div>
                <div className="toolbar" style={{ marginBottom: 12 }}>
                  <select
                    className="select"
                    style={{ width: '100%' }}
                    value={finalChapterIdx}
                    onChange={(e) => setFinalChapterIdx(Number(e.target.value))}
                  >
                    {(finalJsonModal.chapters || []).map((ch, idx) => (
                      <option key={ch.chapter_id} value={idx}>
                        Ch {ch.chapter_number}: {ch.chapter_title_bn} ({ch.chapter_title_en}) —{' '}
                        {ch.lessons?.length || 0} lessons
                      </option>
                    ))}
                  </select>
                </div>

                {(() => {
                  const ch = (finalJsonModal.chapters || [])[finalChapterIdx];
                  if (!ch) return null;
                  return (
                    <div style={{ maxHeight: '58vh', overflowY: 'auto', paddingRight: 4 }}>
                      <div className="stat-card" style={{ marginBottom: 14, background: '#f6f3ec' }}>
                        <strong>{ch.chapter_title_bn}</strong> ({ch.chapter_title_en})
                        <p style={{ margin: '6px 0', fontSize: 13 }}>{ch.summary_bn}</p>
                        <p style={{ margin: '4px 0', fontSize: 12, color: '#6c6b70' }}>
                          {ch.summary_en}
                        </p>
                        {ch.key_formulas?.length > 0 && (
                          <div className="mono" style={{ marginTop: 8 }}>
                            <strong>Key Formulas:</strong> {ch.key_formulas.join(' | ')}
                          </div>
                        )}
                      </div>

                      {(ch.lessons || []).map((l) => (
                        <div
                          key={l.lesson_id}
                          style={{
                            border: '1px solid #e4e1d9',
                            borderRadius: 14,
                            padding: 12,
                            marginBottom: 10,
                          }}
                        >
                          <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8 }}>
                            <strong>
                              {l.number} {l.title_bn}
                            </strong>
                            <span className="badge lavender">{l.title_en}</span>
                          </div>
                          <p style={{ margin: '6px 0 4px', fontSize: 13 }}>{l.summary_bn}</p>
                          <p style={{ margin: '0 0 6px', fontSize: 12, color: '#6c6b70' }}>
                            {l.summary_en}
                          </p>
                          {l.definitions?.[0] && (
                            <div style={{ fontSize: 12, marginBottom: 6 }}>
                              <strong>Definition:</strong> {l.definitions[0].definition_bn}
                            </div>
                          )}
                          {l.key_elements?.length > 0 && (
                            <div className="mono" style={{ fontSize: 12, color: '#18181b' }}>
                              <strong>Key Element:</strong> {l.key_elements[0].label_bn} ={' '}
                              {l.key_elements[0].value} [{l.key_elements[0].unit}]
                            </div>
                          )}
                        </div>
                      ))}
                    </div>
                  );
                })()}
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}

function Stat({ label, value }) {
  return (
    <div className="stat-card">
      <div className="stat-label">{label}</div>
      <div className="stat-value">{value}</div>
    </div>
  );
}

function LoginView({ onSuccess }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  async function submit(e) {
    e.preventDefault();
    setBusy(true);
    setError('');
    try {
      const session = await api('/api/admin/login', {
        method: 'POST',
        body: { email, password },
      });
      saveSession(session);
      onSuccess(session);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="login-wrap">
      <div className="login-card">
        <div className="brand-pill">সূত্র · Admin Portal</div>
        <h1 style={{ fontSize: 26, marginBottom: 6 }}>Sign in to Content Studio</h1>
        <p style={{ color: '#6c6b70', fontSize: 14, marginBottom: 20 }}>
          Use a Django staff or superuser account.
        </p>
        {error && <div className="alert">{error}</div>}
        <form onSubmit={submit}>
          <div className="field">
            <label>Email</label>
            <input
              type="email"
              className="input"
              style={{ width: '100%' }}
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>
          <div className="field">
            <label>Password</label>
            <input
              type="password"
              className="input"
              style={{ width: '100%' }}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
          </div>
          <button type="submit" className="btn" style={{ width: '100%', justifyContent: 'center' }} disabled={busy}>
            {busy ? 'Signing in...' : 'Sign in'}
          </button>
        </form>
      </div>
    </div>
  );
}
