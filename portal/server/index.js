import 'dotenv/config';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import cors from 'cors';
import express from 'express';
import { loginAdmin, requireAdmin } from './auth.js';
import adminRoutes from './routes/admin.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();
const port = Number(process.env.PORT || 4000);
const djangoUrl = (process.env.DJANGO_URL || 'http://127.0.0.1:8000').replace(/\/+$/, '');

app.use(cors());
app.use(express.json({ limit: '10mb' }));

app.get('/api/portal/health', (_req, res) => {
  res.json({ status: 'ok', service: 'sutro-portal-server' });
});

app.post('/api/admin/login', async (req, res) => {
  try {
    const { email = '', password = '' } = req.body || {};
    const session = await loginAdmin(String(email).trim(), String(password));
    res.json(session);
  } catch (err) {
    res.status(err.status || 400).json({ message: err.message });
  }
});

app.use('/api/admin', requireAdmin, adminRoutes);

// Proxy /api/v1/* and /health/ to Django backend
app.use(['/api/v1', '/health'], async (req, res) => {
  try {
    const target = `${djangoUrl}${req.originalUrl}`;
    const headers = { ...req.headers };
    delete headers.host;
    delete headers['content-length'];
    const hasBody = !['GET', 'HEAD'].includes(req.method);
    const upstream = await fetch(target, {
      method: req.method,
      headers,
      body: hasBody ? JSON.stringify(req.body) : undefined,
    });
    res.status(upstream.status);
    upstream.headers.forEach((value, key) => {
      if (!['content-encoding', 'transfer-encoding', 'content-length'].includes(key.toLowerCase())) {
        res.setHeader(key, value);
      }
    });
    const buf = Buffer.from(await upstream.arrayBuffer());
    res.send(buf);
  } catch (err) {
    res.status(502).json({ message: `Django proxy error: ${err.message}` });
  }
});

app.use('/api', (_req, res) => {
  res.status(404).json({ message: 'API route not found. Restart portal/server if recently updated.' });
});

const clientDist = path.resolve(__dirname, '../client/dist');
if (fs.existsSync(clientDist)) {
  app.use(express.static(clientDist));
  app.get('*', (_req, res) => {
    res.sendFile(path.join(clientDist, 'index.html'));
  });
}

app.listen(port, '0.0.0.0', () => {
  console.log(`Sutro Portal Server running at http://127.0.0.1:${port} (Django: ${djangoUrl})`);
});
