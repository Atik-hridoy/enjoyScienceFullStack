import { Router } from 'express';
import { dbMode, execute, parseJson, queryAll, queryOne } from '../db.js';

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
  res.json(rows.map((r) => ({ ...r, data: parseJson(r.data) })));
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
