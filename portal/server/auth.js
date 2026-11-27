import { queryOne } from './db.js';

const djangoUrl = () => (process.env.DJANGO_URL || 'http://127.0.0.1:8000').replace(/\/+$/, '');

export async function loginAdmin(email, password) {
  const res = await fetch(`${djangoUrl()}/api/v1/auth/login/`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password }),
  });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(body.message || 'Login failed');
    err.status = res.status;
    throw err;
  }
  const user = await queryOne(
    'SELECT id, email, name, level, is_staff, is_superuser, email_verified FROM accounts_user WHERE id = ?',
    [body.user.id],
  );
  if (!user || (!user.is_staff && !user.is_superuser)) {
    const err = new Error('Admin access requires a staff or superuser account.');
    err.status = 403;
    throw err;
  }
  return {
    access: body.access,
    refresh: body.refresh,
    user: {
      id: user.id,
      email: user.email,
      name: user.name,
      level: user.level,
      is_staff: Boolean(user.is_staff),
      is_superuser: Boolean(user.is_superuser),
    },
  };
}

export async function requireAdmin(req, res, next) {
  const auth = req.headers.authorization || '';
  if (!auth.startsWith('Bearer ')) {
    return res.status(401).json({ message: 'Missing bearer token' });
  }
  try {
    const meRes = await fetch(`${djangoUrl()}/api/v1/auth/me/`, {
      headers: { Authorization: auth },
    });
    if (!meRes.ok) {
      return res.status(401).json({ message: 'Session expired or invalid' });
    }
    const me = await meRes.json();
    const user = await queryOne(
      'SELECT id, email, name, is_staff, is_superuser FROM accounts_user WHERE id = ?',
      [me.id],
    );
    if (!user || (!user.is_staff && !user.is_superuser)) {
      return res.status(403).json({ message: 'Staff privileges required' });
    }
    req.adminUser = user;
    next();
  } catch (err) {
    res.status(502).json({ message: `Backend unreachable: ${err.message}` });
  }
}
