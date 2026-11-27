import { useState } from 'react';

export default function LessonModal({ lesson, onClose, onSave }) {
  const [title, setTitle] = useState(lesson.title || '');
  const [overview, setOverview] = useState(lesson.data?.overview || '');
  const [memoryCue, setMemoryCue] = useState(lesson.data?.memory_cue || '');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  async function submit(e) {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      await onSave(lesson.id, { title, overview, memory_cue: memoryCue });
      onClose();
    } catch (err) {
      setError(err.message);
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()}>
        <h2>Edit Lesson</h2>
        <p className="mono" style={{ color: '#6c6b70', marginTop: 4 }}>
          {lesson.id} · {lesson.book_title}
        </p>
        {error && <div className="alert">{error}</div>}
        <form onSubmit={submit}>
          <div className="field">
            <label>Title</label>
            <input
              className="input"
              style={{ width: '100%' }}
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              required
            />
          </div>
          <div className="field">
            <label>Overview</label>
            <textarea
              className="textarea"
              value={overview}
              onChange={(e) => setOverview(e.target.value)}
            />
          </div>
          <div className="field">
            <label>Memory Cue</label>
            <textarea
              className="textarea"
              style={{ minHeight: 70 }}
              value={memoryCue}
              onChange={(e) => setMemoryCue(e.target.value)}
            />
          </div>
          <div style={{ display: 'flex', gap: 10, justifyContent: 'flex-end' }}>
            <button type="button" className="btn secondary" onClick={onClose}>
              Cancel
            </button>
            <button type="submit" className="btn" disabled={saving}>
              {saving ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
