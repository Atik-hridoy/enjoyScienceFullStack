import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Router } from 'express';
import { dbMode, execute, parseJson, queryAll, queryOne } from '../db.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const router = Router();

router.get('/overview', async (_req, res) => {
  try {
    const [books, chapters, lessons, formulas, supplements, releases, users, verifiedUsers, backups] =
      await Promise.all([
        queryOne('SELECT COUNT(*) AS c FROM library_book'),
        queryOne('SELECT COUNT(*) AS c FROM library_chapter'),
        queryOne('SELECT COUNT(*) AS c FROM library_lesson'),
        queryOne('SELECT COUNT(*) AS c FROM library_formula'),
        queryOne('SELECT COUNT(*) AS c FROM library_supplement'),
        queryOne('SELECT COUNT(*) AS c FROM library_release'),
        queryOne('SELECT COUNT(*) AS c FROM accounts_user'),
        queryOne('SELECT COUNT(*) AS c FROM accounts_user WHERE email_verified = ?', [trueVal()]),
        queryOne('SELECT COUNT(*) AS c FROM backups_backup'),
      ]);

    const djangoUrl = (process.env.DJANGO_URL || 'http://127.0.0.1:8000').replace(/\/+$/, '');
    let djangoOnline = false;
    try {
      const h = await fetch(`${djangoUrl}/health/`);
      djangoOnline = h.ok;
    } catch {
      djangoOnline = false;
    }

    res.json({
      db_mode: dbMode(),
      django_online: djangoOnline,
      django_url: djangoUrl,
      counts: {
        books: Number(books?.c ?? 0),
        chapters: Number(chapters?.c ?? 0),
        lessons: Number(lessons?.c ?? 0),
        formulas: Number(formulas?.c ?? 0),
        supplements: Number(supplements?.c ?? 0),
        releases: Number(releases?.c ?? 0),
        users: Number(users?.c ?? 0),
        verified_users: Number(verifiedUsers?.c ?? 0),
        backups: Number(backups?.c ?? 0),
      },
    });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.get('/books', async (_req, res) => {
  const rows = await queryAll(`
    SELECT b.id, b.title, b.level, b.subject, b.paper, b.published, b.data,
           (SELECT COUNT(*) FROM library_chapter c WHERE c.book_id = b.id) AS chapter_count,
           (SELECT COUNT(*) FROM library_lesson l WHERE l.book_id = b.id) AS lesson_count,
           r.content_version, r.schema_version, r.bytes, r.sha256, r.published_at
    FROM library_book b
    LEFT JOIN library_release r ON r.book_id = b.id
    ORDER BY b.level, b.subject, b.paper
  `);
  res.json(
    rows.map((r) => ({
      id: r.id,
      title: r.title,
      level: r.level,
      subject: r.subject,
      paper: r.paper,
      published: Boolean(r.published),
      chapter_count: Number(r.chapter_count),
      lesson_count: Number(r.lesson_count),
      data: parseJson(r.data),
      release: r.content_version
        ? {
            content_version: r.content_version,
            schema_version: r.schema_version,
            bytes: Number(r.bytes),
            sha256: r.sha256,
            published_at: r.published_at,
          }
        : null,
    })),
  );
});

router.patch('/books/:id', async (req, res) => {
  const { published } = req.body;
  if (typeof published !== 'boolean') {
    return res.status(400).json({ message: 'published boolean is required' });
  }
  const changed = await execute('UPDATE library_book SET published = ? WHERE id = ?', [
    dbBool(published),
    req.params.id,
  ]);
  if (!changed) return res.status(404).json({ message: 'Book not found' });
  res.json({ id: req.params.id, published });
});

router.get('/books/:id/final-json', async (req, res) => {
  const row = await queryOne('SELECT id, data FROM library_book WHERE id = ?', [req.params.id]);
  if (!row) return res.status(404).json({ message: 'Book not found' });
  const data = parseJson(row.data);
  const relFile = data?.final_enhanced?.file;
  if (!relFile) return res.status(404).json({ message: 'No final enhanced JSON attached' });
  const mediaRoot = path.resolve(__dirname, '../../../backend/media');
  const fullPath = path.resolve(mediaRoot, relFile);
  if (!fullPath.startsWith(mediaRoot) || !fs.existsSync(fullPath)) {
    return res.status(404).json({ message: 'Final JSON file not found on disk' });
  }
  res.json(JSON.parse(fs.readFileSync(fullPath, 'utf-8')));
});

router.post('/books/:id/upload-json', async (req, res) => {
  const row = await queryOne('SELECT id, data FROM library_book WHERE id = ?', [req.params.id]);
  if (!row) return res.status(404).json({ message: 'Book not found' });

  const { filename, content } = req.body || {};
  if (!content || typeof content !== 'object' || Array.isArray(content)) {
    return res.status(400).json({ message: 'Valid JSON object is required in content' });
  }

  const safeName = `${req.params.id}_final_enhanced.json`;
  const contentFinalDir = path.resolve(__dirname, '../../../content_final');
  const mediaFinalDir = path.resolve(__dirname, '../../../backend/media/final_content');
  fs.mkdirSync(contentFinalDir, { recursive: true });
  fs.mkdirSync(mediaFinalDir, { recursive: true });

  const jsonText = JSON.stringify(content, null, 2) + '\n';
  fs.writeFileSync(path.join(contentFinalDir, safeName), jsonText, 'utf-8');
  const mediaPath = path.join(mediaFinalDir, safeName);
  fs.writeFileSync(mediaPath, jsonText, 'utf-8');

  const chaptersList = Array.isArray(content.chapters) ? content.chapters : [];
  const lessonCount =
    typeof content.total_lessons === 'number'
      ? content.total_lessons
      : Array.isArray(content.lessons)
        ? content.lessons.length
        : chaptersList.reduce((acc, c) => acc + (Array.isArray(c.lessons) ? c.lessons.length : 0), 0);

  const data = parseJson(row.data);
  data.final_enhanced = {
    file: `final_content/${safeName}`,
    original_filename: typeof filename === 'string' ? filename : safeName,
    chapters: content.total_chapters ?? chaptersList.length,
    lessons: lessonCount,
    bytes: Buffer.byteLength(jsonText, 'utf-8'),
    uploaded_at: new Date().toISOString(),
  };

  await execute('UPDATE library_book SET data = ? WHERE id = ?', [
    JSON.stringify(data),
    req.params.id,
  ]);
  res.json({ id: req.params.id, final_enhanced: data.final_enhanced });
});

router.get('/chapters', async (req, res) => {
  const { book_id: bookId } = req.query;
  const rows = bookId
    ? await queryAll(
        'SELECT id, book_id, title, sort_order, data FROM library_chapter WHERE book_id = ? ORDER BY sort_order',
        [bookId],
      )
    : await queryAll(
        'SELECT id, book_id, title, sort_order, data FROM library_chapter ORDER BY book_id, sort_order',
      );
  const labsDir = path.resolve(__dirname, '../../../backend/media/labs');
  res.json(
    rows.map((r) => ({
      ...r,
      data: parseJson(r.data),
      has_lab: fs.existsSync(path.join(labsDir, `${r.id}.json`)),
    })),
  );
});

router.get('/chapters/:id/lab-json', async (req, res) => {
  const safeId = path.basename(req.params.id);
  const labPath = path.resolve(__dirname, '../../../backend/media/labs', `${safeId}.json`);
  if (!fs.existsSync(labPath)) {
    return res.status(404).json({ message: 'No lab JSON found for this chapter' });
  }
  res.json(JSON.parse(fs.readFileSync(labPath, 'utf-8')));
});

router.post('/chapters/:id/upload-lab', async (req, res) => {
  const safeId = path.basename(req.params.id);
  const content = req.body?.content;
  if (!content || typeof content !== 'object' || Array.isArray(content)) {
    return res.status(400).json({ message: 'Valid Lab JSON object is required' });
  }
  const labsDir = path.resolve(__dirname, '../../../backend/media/labs');
  fs.mkdirSync(labsDir, { recursive: true });
  const labPath = path.join(labsDir, `${safeId}.json`);
  fs.writeFileSync(labPath, JSON.stringify(content, null, 2) + '\n', 'utf-8');
  const count = Array.isArray(content.rive_specs) ? content.rive_specs.length : 1;
  res.json({ id: safeId, has_lab: true, specs_count: count });
});

router.post('/chapters/:id/upload-json', async (req, res) => {
  const chRow = await queryOne('SELECT id, book_id, title, sort_order, data FROM library_chapter WHERE id = ?', [
    req.params.id,
  ]);
  if (!chRow) return res.status(404).json({ message: 'Chapter not found' });

  const incoming = req.body?.content;
  if (!incoming || typeof incoming !== 'object' || Array.isArray(incoming)) {
    return res.status(400).json({ message: 'Valid JSON object is required' });
  }

  const chData = parseJson(chRow.data);
  const nextTitle =
    (typeof incoming.chapter_title_bn === 'string' && incoming.chapter_title_bn.trim()) ||
    (typeof incoming.chapter?.bn === 'string' && incoming.chapter.bn.trim()) ||
    (typeof incoming.title === 'string' && incoming.title.trim()) ||
    chRow.title;

  const mergedCh = { ...chData, ...incoming, chapter_id: chRow.id, title: nextTitle };
  if (typeof incoming.chapter_title_en === 'string') mergedCh.title_en = incoming.chapter_title_en;
  else if (typeof incoming.chapter?.en === 'string') mergedCh.title_en = incoming.chapter.en;
  delete mergedCh.lessons;

  await execute('UPDATE library_chapter SET title = ?, data = ? WHERE id = ?', [
    nextTitle,
    JSON.stringify(mergedCh),
    chRow.id,
  ]);

  let updatedLessons = 0;
  let createdLessons = 0;
  const incomingLessons = Array.isArray(incoming.lessons)
    ? incoming.lessons
    : Array.isArray(incoming.topics)
      ? incoming.topics
      : [];

  if (incomingLessons.length > 0) {
    const dbLessons = await queryAll(
      'SELECT id, title, sort_order, data FROM library_lesson WHERE chapter_id = ? ORDER BY sort_order',
      [chRow.id],
    );
    const byId = new Map(dbLessons.map((l) => [l.id, l]));
    const keptIds = new Set();

    for (let i = 0; i < incomingLessons.length; i++) {
      const item = incomingLessons[i];
      if (!item || typeof item !== 'object') continue;
      const target = (item.lesson_id && byId.get(item.lesson_id)) || dbLessons[i];
      const targetId =
        target?.id ||
        (typeof item.lesson_id === 'string' && item.lesson_id.trim()) ||
        `${chRow.book_id}_lesson_${chData.number || chRow.sort_order + 1}_${i + 1}`;
      keptIds.add(targetId);

      // Build clean normalized lesson object (supports Schema 3.0.0, bilingual *_en, and vector_lessons format)
      const normalized = {
        ...item,
        lesson_id: targetId,
        chapter_id: chRow.id,
        sort_order: i,
      };

      // Title (BN + EN)
      if (item.topic && typeof item.topic === 'object') {
        if (typeof item.topic.bn === 'string' && item.topic.bn.trim()) normalized.title = item.topic.bn.trim();
        if (typeof item.topic.en === 'string' && item.topic.en.trim()) normalized.title_en = item.topic.en.trim();
      }
      if (typeof item.title_bn === 'string' && item.title_bn.trim()) normalized.title = item.title_bn.trim();
      if (typeof item.title_en === 'string' && item.title_en.trim()) normalized.title_en = item.title_en.trim();

      // Overview / Definition (BN + EN)
      if (item.definition && typeof item.definition === 'object') {
        if (typeof item.definition.bn === 'string') normalized.overview = item.definition.bn;
        if (typeof item.definition.en === 'string') normalized.overview_en = item.definition.en;
      }
      if (typeof item.summary_bn === 'string') normalized.overview = item.summary_bn;
      if (typeof item.summary_en === 'string') normalized.overview_en = item.summary_en;

      // Description blocks (BN + EN)
      const toBlocks = (arr) =>
        arr.map((t) =>
          typeof t === 'string' ? { text: t, origin: 'admin_chapter_upload' } : t,
        );
      if (item.explanation && typeof item.explanation === 'object') {
        if (Array.isArray(item.explanation.bn)) normalized.description_blocks = toBlocks(item.explanation.bn);
        if (Array.isArray(item.explanation.en)) normalized.description_blocks_en = toBlocks(item.explanation.en);
      }
      if (Array.isArray(item.explanation_bn)) {
        normalized.description_blocks = toBlocks(item.explanation_bn);
      }
      if (Array.isArray(item.explanation_en)) {
        normalized.description_blocks_en = toBlocks(item.explanation_en);
      }
      if (Array.isArray(item.description_blocks)) {
        normalized.description_blocks = toBlocks(item.description_blocks);
      }
      if (Array.isArray(item.description_blocks_en)) {
        normalized.description_blocks_en = toBlocks(item.description_blocks_en);
      }

      // Memory cue / Tips (BN + EN)
      if (item.tips && typeof item.tips === 'object') {
        if (typeof item.tips.bn === 'string') normalized.memory_cue = item.tips.bn;
        if (typeof item.tips.en === 'string') normalized.memory_cue_en = item.tips.en;
      }

      // Recall questions (BN + EN)
      if (Array.isArray(item.recall_qa)) {
        normalized.recall_questions = item.recall_qa.map((q, idx) => ({
          question_id: q.question_id || `${targetId}_recall${String(idx + 1).padStart(2, '0')}`,
          question: q.question || '',
          answer: q.answer || '',
        }));
      }

      const lTitle =
        (typeof normalized.title === 'string' && normalized.title.trim()) ||
        target?.title ||
        `Lesson ${i + 1}`;
      normalized.title = lTitle;

      if (target) {
        await execute('UPDATE library_lesson SET title = ?, sort_order = ?, data = ? WHERE id = ?', [
          lTitle,
          i,
          JSON.stringify(normalized),
          target.id,
        ]);
        updatedLessons++;
      } else {
        await execute(
          'INSERT INTO library_lesson (id, book_id, chapter_id, title, sort_order, data) VALUES (?, ?, ?, ?, ?, ?)',
          [targetId, chRow.book_id, chRow.id, lTitle, i, JSON.stringify(normalized)],
        );
        createdLessons++;
      }
    }

    // Delete any stale lessons in this chapter that are not part of the new upload
    let deletedLessons = 0;
    for (const oldRow of dbLessons) {
      if (!keptIds.has(oldRow.id)) {
        await execute('DELETE FROM library_lesson WHERE id = ?', [oldRow.id]);
        deletedLessons++;
      }
    }

    return res.json({
      id: chRow.id,
      title: nextTitle,
      data: mergedCh,
      updated_lessons: updatedLessons,
      created_lessons: createdLessons,
      deleted_lessons: deletedLessons,
    });
  }

  res.json({
    id: chRow.id,
    title: nextTitle,
    data: mergedCh,
    updated_lessons: updatedLessons,
    created_lessons: createdLessons,
    deleted_lessons: 0,
  });
});

router.get('/lessons', async (req, res) => {
  const { book_id: bookId, chapter_id: chapterId, q = '', limit = '60' } = req.query;
  const where = [];
  const params = [];
  if (bookId) {
    where.push('l.book_id = ?');
    params.push(bookId);
  }
  if (chapterId) {
    where.push('l.chapter_id = ?');
    params.push(chapterId);
  }
  if (String(q).trim()) {
    where.push('(LOWER(l.title) LIKE ? OR LOWER(l.data) LIKE ?)');
    const pat = `%${String(q).trim().toLowerCase()}%`;
    params.push(pat, pat);
  }
  const maxRows = Math.min(Math.max(Number(limit) || 60, 1), 200);
  const clause = where.length ? `WHERE ${where.join(' AND ')}` : '';
  const rows = await queryAll(
    `SELECT l.id, l.book_id, l.chapter_id, l.title, l.sort_order, l.data,
            b.title AS book_title, c.title AS chapter_title
     FROM library_lesson l
     JOIN library_book b ON b.id = l.book_id
     JOIN library_chapter c ON c.id = l.chapter_id
     ${clause}
     ORDER BY l.book_id, l.sort_order
     LIMIT ?`,
    [...params, maxRows],
  );
  res.json(rows.map((r) => ({ ...r, data: parseJson(r.data) })));
});

router.patch('/lessons/:id', async (req, res) => {
  const row = await queryOne('SELECT id, title, data FROM library_lesson WHERE id = ?', [
    req.params.id,
  ]);
  if (!row) return res.status(404).json({ message: 'Lesson not found' });
  const data = parseJson(row.data);
  const title = typeof req.body.title === 'string' ? req.body.title.trim() : row.title;
  if (!title) return res.status(400).json({ message: 'Title cannot be empty' });
  data.title = title;
  if (typeof req.body.overview === 'string') data.overview = req.body.overview;
  if (typeof req.body.memory_cue === 'string') data.memory_cue = req.body.memory_cue;

  await execute('UPDATE library_lesson SET title = ?, data = ? WHERE id = ?', [
    title,
    JSON.stringify(data),
    req.params.id,
  ]);
  res.json({ id: req.params.id, title, data });
});

router.post('/lessons/:id/upload-json', async (req, res) => {
  const row = await queryOne('SELECT id, book_id, chapter_id, title, data FROM library_lesson WHERE id = ?', [
    req.params.id,
  ]);
  if (!row) return res.status(404).json({ message: 'Lesson not found' });

  const incoming = req.body?.content;
  if (!incoming || typeof incoming !== 'object' || Array.isArray(incoming)) {
    return res.status(400).json({ message: 'Valid JSON object is required' });
  }

  const existing = parseJson(row.data);
  const merged = { ...existing, ...incoming };
  merged.lesson_id = row.id;
  merged.chapter_id = existing.chapter_id || row.chapter_id;

  if (typeof incoming.title_bn === 'string' && incoming.title_bn.trim()) {
    merged.title = incoming.title_bn.trim();
  }
  if (typeof incoming.summary_bn === 'string') {
    merged.overview = incoming.summary_bn;
  }
  if (typeof incoming.summary_en === 'string') {
    merged.overview_en = incoming.summary_en;
  }
  if (Array.isArray(incoming.explanation_bn)) {
    merged.description_blocks = incoming.explanation_bn.map((t) =>
      typeof t === 'string' ? { text: t, origin: 'admin_json_upload' } : t,
    );
  }
  if (Array.isArray(incoming.recall_qa)) {
    merged.recall_questions = incoming.recall_qa.map((q, idx) => ({
      question_id: q.question_id || `${row.id}_recall${String(idx + 1).padStart(2, '0')}`,
      question: q.question || '',
      answer: q.answer || '',
    }));
  }

  const nextTitle = (typeof merged.title === 'string' && merged.title.trim()) || row.title;
  merged.title = nextTitle;

  await execute('UPDATE library_lesson SET title = ?, data = ? WHERE id = ?', [
    nextTitle,
    JSON.stringify(merged),
    row.id,
  ]);
  res.json({ id: row.id, title: nextTitle, data: merged });
});

router.get('/formulas', async (req, res) => {
  const q = String(req.query.q || '').trim().toLowerCase();
  const rows = q
    ? await queryAll(
        'SELECT id, title, data FROM library_formula WHERE LOWER(title) LIKE ? OR LOWER(data) LIKE ? ORDER BY id',
        [`%${q}%`, `%${q}%`],
      )
    : await queryAll('SELECT id, title, data FROM library_formula ORDER BY id');
  res.json(rows.map((r) => ({ ...r, data: parseJson(r.data) })));
});

router.get('/releases', async (_req, res) => {
  const rows = await queryAll(`
    SELECT r.id, r.book_id, b.title AS book_title, b.level, r.content_version, r.schema_version,
           r.package, r.sha256, r.bytes, r.published_at
    FROM library_release r
    JOIN library_book b ON b.id = r.book_id
    ORDER BY b.level, b.subject, b.paper
  `);
  res.json(rows.map((r) => ({ ...r, bytes: Number(r.bytes) })));
});

router.get('/users', async (req, res) => {
  const q = String(req.query.q || '').trim().toLowerCase();
  const rows = q
    ? await queryAll(
        `SELECT u.id, u.email, u.name, u.level, u.email_verified, u.is_staff, u.is_superuser, u.is_active, u.date_joined,
                bk.updated_at AS backup_updated_at
         FROM accounts_user u
         LEFT JOIN backups_backup bk ON bk.user_id = u.id
         WHERE LOWER(u.email) LIKE ? OR LOWER(u.name) LIKE ?
         ORDER BY u.date_joined DESC`,
        [`%${q}%`, `%${q}%`],
      )
    : await queryAll(
        `SELECT u.id, u.email, u.name, u.level, u.email_verified, u.is_staff, u.is_superuser, u.is_active, u.date_joined,
                bk.updated_at AS backup_updated_at
         FROM accounts_user u
         LEFT JOIN backups_backup bk ON bk.user_id = u.id
         ORDER BY u.date_joined DESC`,
      );
  res.json(
    rows.map((u) => ({
      ...u,
      email_verified: Boolean(u.email_verified),
      is_staff: Boolean(u.is_staff),
      is_superuser: Boolean(u.is_superuser),
      is_active: Boolean(u.is_active),
    })),
  );
});

router.patch('/users/:id', async (req, res) => {
  const targetId = Number(req.params.id);
  const existing = await queryOne(
    'SELECT id, email, name, level, email_verified, is_staff, is_active FROM accounts_user WHERE id = ?',
    [targetId],
  );
  if (!existing) return res.status(404).json({ message: 'User not found' });

  const updates = [];
  const params = [];
  for (const field of ['email_verified', 'is_staff', 'is_active']) {
    if (typeof req.body[field] === 'boolean') {
      if (targetId === req.adminUser.id && (field === 'is_staff' || field === 'is_active') && !req.body[field]) {
        return res.status(400).json({ message: 'You cannot revoke your own active/staff access.' });
      }
      updates.push(`${field} = ?`);
      params.push(dbBool(req.body[field]));
    }
  }
  if (typeof req.body.level === 'string' && ['SSC', 'HSC'].includes(req.body.level)) {
    updates.push('level = ?');
    params.push(req.body.level);
  }
  if (!updates.length) return res.status(400).json({ message: 'No valid fields provided' });

  params.push(targetId);
  await execute(`UPDATE accounts_user SET ${updates.join(', ')} WHERE id = ?`, params);
  const updated = await queryOne(
    'SELECT id, email, name, level, email_verified, is_staff, is_superuser, is_active, date_joined FROM accounts_user WHERE id = ?',
    [targetId],
  );
  res.json({
    ...updated,
    email_verified: Boolean(updated.email_verified),
    is_staff: Boolean(updated.is_staff),
    is_superuser: Boolean(updated.is_superuser),
    is_active: Boolean(updated.is_active),
  });
});

router.get('/backups', async (_req, res) => {
  const rows = await queryAll(`
    SELECT bk.id, bk.user_id, u.email, u.name, bk.updated_at, bk.snapshot
    FROM backups_backup bk
    JOIN accounts_user u ON u.id = bk.user_id
    ORDER BY bk.updated_at DESC
  `);
  res.json(
    rows.map((r) => {
      const snap = parseJson(r.snapshot);
      return {
        id: r.id,
        user_id: r.user_id,
        email: r.email,
        name: r.name,
        updated_at: r.updated_at,
        counts: {
          bookmarks: Array.isArray(snap.bookmarks) ? snap.bookmarks.length : 0,
          notes: Array.isArray(snap.notes) ? snap.notes.length : 0,
          reviews: Array.isArray(snap.reviews) ? snap.reviews.length : 0,
          review_log: Array.isArray(snap.review_log) ? snap.review_log.length : 0,
        },
      };
    }),
  );
});

function trueVal() {
  return dbMode() === 'postgres' ? true : 1;
}

function dbBool(v) {
  if (dbMode() === 'postgres') return Boolean(v);
  return v ? 1 : 0;
}

export default router;
