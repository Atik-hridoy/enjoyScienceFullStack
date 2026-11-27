import { useRef, useState } from 'react';
import { ChevronRight, FolderOpen, Package, Upload } from 'lucide-react';
import { api } from '../api.js';

export default function BooksTab({
  books,
  onBooksChange,
  onTogglePublished,
  onOpenFinalJson,
  onOpenLabJson,
  onEditLesson,
  onError,
}) {
  const [bookLevel, setBookLevel] = useState('ALL');
  const [selectedBook, setSelectedBook] = useState(null);
  const [chapters, setChapters] = useState([]);
  const [selectedChapter, setSelectedChapter] = useState(null);
  const [lessons, setLessons] = useState([]);
  const [busy, setBusy] = useState(false);
  const [uploadingId, setUploadingId] = useState('');
  const [uploadingChapterId, setUploadingChapterId] = useState('');
  const [uploadingLabId, setUploadingLabId] = useState('');
  const [uploadingLessonId, setUploadingLessonId] = useState('');
  const [notice, setNotice] = useState('');
  const fileInputRef = useRef(null);
  const uploadTargetId = useRef('');
  const chapterFileInputRef = useRef(null);
  const uploadChapterTargetId = useRef('');
  const labFileInputRef = useRef(null);
  const uploadLabTargetId = useRef('');
  const lessonFileInputRef = useRef(null);
  const uploadLessonTargetId = useRef('');

  async function openBook(book) {
    setBusy(true);
    onError('');
    try {
      const list = await api(`/api/admin/chapters?book_id=${encodeURIComponent(book.id)}`);
      setSelectedBook(book);
      setSelectedChapter(null);
      setChapters(list);
      setLessons([]);
    } catch (err) {
      onError(err.message);
    } finally {
      setBusy(false);
    }
  }

  async function openChapter(ch) {
    setBusy(true);
    onError('');
    try {
      const list = await api(
        `/api/admin/lessons?book_id=${encodeURIComponent(selectedBook.id)}&chapter_id=${encodeURIComponent(ch.id)}&limit=200`,
      );
      setSelectedChapter(ch);
      setLessons(list);
    } catch (err) {
      onError(err.message);
    } finally {
      setBusy(false);
    }
  }

  function triggerUpload(bookId) {
    uploadTargetId.current = bookId;
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
      fileInputRef.current.click();
    }
  }

  async function handleFileChange(e) {
    const file = e.target.files?.[0];
    const bookId = uploadTargetId.current;
    if (!file || !bookId) return;

    setUploadingId(bookId);
    onError('');
    try {
      const parsed = JSON.parse(await file.text());
      const res = await api(`/api/admin/books/${bookId}/upload-json`, {
        method: 'POST',
        body: { filename: file.name, content: parsed },
      });
      onBooksChange((prev) =>
        prev.map((b) =>
          b.id === bookId ? { ...b, data: { ...b.data, final_enhanced: res.final_enhanced } } : b,
        ),
      );
    } catch (err) {
      onError(`Upload failed: ${err.message}`);
    } finally {
      setUploadingId('');
    }
  }

  function handleLessonEdited(updated) {
    setLessons((prev) =>
      prev.map((l) => (l.id === updated.id ? { ...l, title: updated.title, data: updated.data } : l)),
    );
  }

  function triggerChapterUpload(chapterId) {
    uploadChapterTargetId.current = chapterId;
    if (chapterFileInputRef.current) {
      chapterFileInputRef.current.value = '';
      chapterFileInputRef.current.click();
    }
  }

  async function handleChapterFileChange(e) {
    const file = e.target.files?.[0];
    const chapterId = uploadChapterTargetId.current;
    if (!file || !chapterId) return;

    setUploadingChapterId(chapterId);
    setNotice('');
    onError('');
    try {
      const parsed = JSON.parse(await file.text());
      const updated = await api(`/api/admin/chapters/${chapterId}/upload-json`, {
        method: 'POST',
        body: { content: parsed },
      });
      setChapters((prev) =>
        prev.map((c) => (c.id === chapterId ? { ...c, title: updated.title, data: updated.data } : c)),
      );
      setNotice(
        `Chapter "${updated.title}" updated (${updated.updated_lessons} updated, ${updated.created_lessons || 0} new lessons added).`,
      );
    } catch (err) {
      onError(`Chapter JSON upload failed: ${err.message}`);
    } finally {
      setUploadingChapterId('');
    }
  }

  function triggerLabUpload(chapterId) {
    uploadLabTargetId.current = chapterId;
    if (labFileInputRef.current) {
      labFileInputRef.current.value = '';
      labFileInputRef.current.click();
    }
  }

  async function handleLabFileChange(e) {
    const file = e.target.files?.[0];
    const chapterId = uploadLabTargetId.current;
    if (!file || !chapterId) return;

    setUploadingLabId(chapterId);
    setNotice('');
    onError('');
    try {
      const parsed = JSON.parse(await file.text());
      const res = await api(`/api/admin/chapters/${chapterId}/upload-lab`, {
        method: 'POST',
        body: { content: parsed },
      });
      setChapters((prev) => prev.map((c) => (c.id === chapterId ? { ...c, has_lab: true } : c)));
      setNotice(`Visual Lab JSON uploaded (${res.specs_count} simulations).`);
    } catch (err) {
      onError(`Lab JSON upload failed: ${err.message}`);
    } finally {
      setUploadingLabId('');
    }
  }

  function triggerLessonUpload(lessonId) {
    uploadLessonTargetId.current = lessonId;
    if (lessonFileInputRef.current) {
      lessonFileInputRef.current.value = '';
      lessonFileInputRef.current.click();
    }
  }

  async function handleLessonFileChange(e) {
    const file = e.target.files?.[0];
    const lessonId = uploadLessonTargetId.current;
    if (!file || !lessonId) return;

    setUploadingLessonId(lessonId);
    onError('');
    try {
      const parsed = JSON.parse(await file.text());
      const updated = await api(`/api/admin/lessons/${lessonId}/upload-json`, {
        method: 'POST',
        body: { content: parsed },
      });
      handleLessonEdited(updated);
    } catch (err) {
      onError(`Lesson JSON upload failed: ${err.message}`);
    } finally {
      setUploadingLessonId('');
    }
  }

  if (selectedBook && selectedChapter) {
    return (
      <div className="card">
        <input
          ref={lessonFileInputRef}
          type="file"
          accept=".json,application/json"
          style={{ display: 'none' }}
          onChange={handleLessonFileChange}
        />
        <div className="toolbar" style={{ justifyContent: 'space-between' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, flexWrap: 'wrap' }}>
            <button
              className="btn sm secondary"
              onClick={() => {
                setSelectedBook(null);
                setSelectedChapter(null);
              }}
            >
              Books
            </button>
            <ChevronRight size={14} />
            <button className="btn sm secondary" onClick={() => setSelectedChapter(null)}>
              {selectedBook.title}
            </button>
            <ChevronRight size={14} />
            <strong>{selectedChapter.title}</strong>
          </div>
          <span className="badge lavender">{lessons.length} lessons</span>
        </div>

        <table>
          <thead>
            <tr>
              <th>#</th>
              <th>Lesson Title</th>
              <th>Overview</th>
              <th>Memory Cue</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            {lessons.map((l, i) => (
              <tr key={l.id}>
                <td className="mono">{l.data?.number || i + 1}</td>
                <td>
                  <strong>{l.title}</strong>
                  <div className="mono" style={{ color: '#6c6b70' }}>
                    {l.id}
                  </div>
                </td>
                <td style={{ maxWidth: 320 }}>{l.data?.overview || '—'}</td>
                <td style={{ maxWidth: 260, fontSize: 13 }}>{l.data?.memory_cue || '—'}</td>
                <td style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
                  <button
                    className="btn sm"
                    onClick={() => onEditLesson(l, handleLessonEdited)}
                  >
                    Edit
                  </button>
                  <button
                    className="btn sm secondary"
                    disabled={uploadingLessonId === l.id}
                    onClick={() => triggerLessonUpload(l.id)}
                  >
                    <Upload size={12} />{' '}
                    {uploadingLessonId === l.id ? 'Uploading...' : 'Upload JSON'}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    );
  }

  if (selectedBook) {
    return (
      <div className="card">
        <input
          ref={chapterFileInputRef}
          type="file"
          accept=".json,application/json"
          style={{ display: 'none' }}
          onChange={handleChapterFileChange}
        />
        <input
          ref={labFileInputRef}
          type="file"
          accept=".json,application/json"
          style={{ display: 'none' }}
          onChange={handleLabFileChange}
        />
        <div className="toolbar" style={{ justifyContent: 'space-between' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
            <button className="btn sm secondary" onClick={() => setSelectedBook(null)}>
              ← Books
            </button>
            <ChevronRight size={14} />
            <strong>{selectedBook.title}</strong>
            <span className="badge lavender">
              {selectedBook.level === 'HSC' ? 'HSC (11–12)' : 'SSC (9–10)'}
            </span>
          </div>
          <span className="badge muted">{chapters.length} chapters</span>
        </div>

        {notice && (
          <div
            style={{
              padding: '10px 14px',
              borderRadius: 12,
              background: '#d1e38e',
              color: '#18181b',
              fontSize: 13,
              fontWeight: 600,
              marginBottom: 14,
            }}
          >
            {notice}
          </div>
        )}

        <table>
          <thead>
            <tr>
              <th>#</th>
              <th>Chapter</th>
              <th>Pages</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            {chapters.map((ch) => (
              <tr key={ch.id}>
                <td className="mono">{ch.data?.number || ch.sort_order + 1}</td>
                <td>
                  <strong>{ch.title}</strong>
                  {ch.data?.title_en && (
                    <div style={{ fontSize: 12, color: '#6c6b70' }}>{ch.data.title_en}</div>
                  )}
                </td>
                <td className="mono">
                  {ch.data?.pdf_page_start || '?'}–{ch.data?.pdf_page_end || '?'}
                </td>
                <td style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
                  <button
                    className="btn sm"
                    disabled={busy}
                    onClick={() => openChapter(ch)}
                  >
                    <FolderOpen size={13} /> Browse Lessons
                  </button>
                  <button
                    className="btn sm secondary"
                    disabled={uploadingChapterId === ch.id}
                    onClick={() => triggerChapterUpload(ch.id)}
                  >
                    <Upload size={12} />{' '}
                    {uploadingChapterId === ch.id ? 'Uploading...' : 'Upload JSON'}
                  </button>
                  <button
                    className="btn sm secondary"
                    disabled={uploadingLabId === ch.id}
                    onClick={() => triggerLabUpload(ch.id)}
                  >
                    <Upload size={12} />{' '}
                    {uploadingLabId === ch.id ? 'Uploading...' : 'Upload Lab'}
                  </button>
                  {ch.has_lab && (
                    <button className="btn sm" onClick={() => onOpenLabJson(ch.id)}>
                      View Lab JSON
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    );
  }

  return (
    <div className="card">
      <input
        ref={fileInputRef}
        type="file"
        accept=".json,application/json"
        style={{ display: 'none' }}
        onChange={handleFileChange}
      />
      <div className="toolbar">
        <button
          className={`btn sm ${bookLevel === 'ALL' ? '' : 'secondary'}`}
          onClick={() => setBookLevel('ALL')}
        >
          All ({books.length})
        </button>
        <button
          className={`btn sm ${bookLevel === 'HSC' ? '' : 'secondary'}`}
          onClick={() => setBookLevel('HSC')}
        >
          11–12 / HSC ({books.filter((b) => b.level === 'HSC').length})
        </button>
        <button
          className={`btn sm ${bookLevel === 'SSC' ? '' : 'secondary'}`}
          onClick={() => setBookLevel('SSC')}
        >
          9–10 / SSC ({books.filter((b) => b.level === 'SSC').length})
        </button>
      </div>

      <table>
        <thead>
          <tr>
            <th>Title</th>
            <th>Level</th>
            <th>Subject</th>
            <th>Chapters / Lessons</th>
            <th>Release Pack & Final JSON</th>
            <th>Status</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          {books
            .filter((b) => bookLevel === 'ALL' || b.level === bookLevel)
            .map((b) => (
              <tr key={b.id}>
                <td>
                  <strong>{b.title}</strong>
                  <div className="mono" style={{ color: '#6c6b70' }}>
                    {b.id}
                  </div>
                </td>
                <td>
                  <span className="badge lavender">
                    {b.level === 'HSC' ? 'HSC (11–12)' : 'SSC (9–10)'}
                  </span>
                </td>
                <td>
                  {b.subject}
                  {b.paper ? ` (Paper ${b.paper})` : ''}
                </td>
                <td>
                  <div>
                    {b.chapter_count} ch · {b.lesson_count} lessons
                  </div>
                  <button
                    className="btn sm"
                    style={{ marginTop: 6 }}
                    disabled={busy}
                    onClick={() => openBook(b)}
                  >
                    <FolderOpen size={13} /> Browse Chapters
                  </button>
                </td>
                <td>
                  {b.release ? (
                    <div>
                      <span className="badge yellow">
                        <Package size={11} style={{ verticalAlign: 'middle' }} />{' '}
                        {b.release.content_version}
                      </span>
                      <div className="mono" style={{ color: '#6c6b70', marginTop: 4 }}>
                        {(b.release.bytes / (1024 * 1024)).toFixed(1)} MB ·{' '}
                        {b.release.sha256.slice(0, 12)}...
                      </div>
                    </div>
                  ) : (
                    <span className="badge muted">No ZIP</span>
                  )}
                  <div style={{ display: 'flex', gap: 6, marginTop: 6, flexWrap: 'wrap' }}>
                    <button
                      className="btn sm secondary"
                      disabled={uploadingId === b.id}
                      onClick={() => triggerUpload(b.id)}
                    >
                      <Upload size={12} />{' '}
                      {uploadingId === b.id ? 'Uploading...' : 'Upload JSON'}
                    </button>
                    {b.data?.final_enhanced && (
                      <button
                        className="btn sm"
                        onClick={() => onOpenFinalJson(b.id)}
                      >
                        Final JSON ({b.data.final_enhanced.chapters} ch ·{' '}
                        {b.data.final_enhanced.lessons} lessons)
                      </button>
                    )}
                  </div>
                </td>
                <td>
                  <span className={`badge ${b.published ? 'lime' : 'coral'}`}>
                    {b.published ? 'Published' : 'Hidden'}
                  </span>
                </td>
                <td>
                  <button className="btn sm secondary" onClick={() => onTogglePublished(b)}>
                    {b.published ? 'Unpublish' : 'Publish'}
                  </button>
                </td>
              </tr>
            ))}
        </tbody>
      </table>
    </div>
  );
}
