import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';
import pg from 'pg';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const databaseUrl = process.env.DATABASE_URL?.trim();

let mode = 'sqlite';
let sqliteDb = null;
let pgPool = null;

if (databaseUrl) {
  mode = 'postgres';
  pgPool = new pg.Pool({ connectionString: databaseUrl });
} else {
  const sqlitePath = path.resolve(__dirname, process.env.SQLITE_PATH || '../../backend/db.sqlite3');
  sqliteDb = new DatabaseSync(sqlitePath);
}

function toPgSql(sql) {
  let i = 0;
  return sql.replace(/\?/g, () => `$${++i}`);
}

export async function queryAll(sql, params = []) {
  if (mode === 'postgres') {
    const res = await pgPool.query(toPgSql(sql), params);
    return res.rows;
  }
  return sqliteDb.prepare(sql).all(...params);
}

export async function queryOne(sql, params = []) {
  const rows = await queryAll(sql, params);
  return rows[0] ?? null;
}

export async function execute(sql, params = []) {
  if (mode === 'postgres') {
    const res = await pgPool.query(toPgSql(sql), params);
    return res.rowCount;
  }
  const info = sqliteDb.prepare(sql).run(...params);
  return info.changes;
}

export function parseJson(val, fallback = {}) {
  if (val == null) return fallback;
  if (typeof val === 'object') return val;
  try {
    return JSON.parse(val);
  } catch {
    return fallback;
  }
}

export function dbMode() {
  return mode;
}
