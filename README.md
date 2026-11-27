# সূত্র · Sutro Full Stack

Offline-first Bangla SSC & HSC science revision platform with a **Flutter** mobile app, **Django REST Framework** backend, and **React + Node.js** Admin Portal.

> Bangla documentation: [README_BN.md](README_BN.md) · API reference: [docs/API.md](docs/API.md) · Architecture: [docs/ARCHITECTURE_BN.md](docs/ARCHITECTURE_BN.md)

---

## Repository Structure

| Directory | Description |
|---|---|
| `mobile/` | Flutter app (GetX, Dio, SQLite, PDF viewer, math rendering, Bangla/English UI) |
| `backend/` | Django 6 / DRF backend (JWT auth, OTP verification, content API, book pack releases, backups) |
| `portal/` | React (Vite) + Node.js (Express) Admin Content & User Studio |
| `content/` | Prepared JSON seed (`Revision_Content/`) and per-book ZIP packs (`packs/`) |
| `docs/` | API, architecture, deployment, and test documentation |
| `design/` | Rendered Flutter UI previews and overview boards |

---

## Quick Start

### 1. Backend (Django)

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
Copy-Item .env.example .env
python manage.py migrate
python manage.py import_content
python manage.py createsuperuser
python manage.py runserver 0.0.0.0:8000
```

- Health check: `http://127.0.0.1:8000/health/`
- Django Admin: `http://127.0.0.1:8000/admin/`
- Books API: `http://127.0.0.1:8000/api/v1/books/`

> In development, OTP verification/reset codes are printed in the **backend terminal** (`console.EmailBackend`). To connect a physical phone over Wi-Fi, add your PC's LAN IP to `DJANGO_ALLOWED_HOSTS` in `backend/.env`.

---

### 2. Mobile App (Flutter)

Tested with **Flutter 3.50.1 / Dart 3.14.0**.

```powershell
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1/
```

- Use `10.0.2.2` for Android Emulator or your PC's LAN IP (e.g. `http://192.168.1.6:8000/api/v1/`) for a physical device.
- Without `API_BASE_URL` in release mode, the app runs in **offline guest mode** using the bundled SQLite database (13 books, 981 lessons, 187 formulas, 11 supplements).

---

### 3. Admin Portal (React + Node.js)

```powershell
# Terminal 1: Start the Node/Express API + static portal server
cd portal\server
npm install
npm start

# Terminal 2 (optional, for frontend dev hot-reload)
cd portal\client
npm install
npm run dev
```

- Production server: `http://127.0.0.1:4000` (after `npm run build` in `portal/client`)
- Vite dev server: `http://localhost:5173`
- Sign in using a Django staff or superuser account.

---

### 4. Docker Compose (PostgreSQL + API)

```powershell
Copy-Item .env.example .env
# Set POSTGRES_PASSWORD and a 50+ char DJANGO_SECRET_KEY in .env
docker compose up --build
docker compose exec api python manage.py createsuperuser
```
