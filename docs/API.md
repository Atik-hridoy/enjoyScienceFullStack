# Sutro API v1

Base URL: `https://your-domain/api/v1/`. JSON requests; trailing slash required. Authenticated requests use `Authorization: Bearer <access>`.

| Method | Route | Request / response |
|---|---|---|
| POST | `auth/register/` | `{email,name,password,level}` → verification email; 201 |
| POST | `auth/verify/` | `{email,code}` → `{access,refresh,user}` |
| POST | `auth/login/` | `{email,password}` → session; unverified email returns 403 with `verification_required` |
| POST | `auth/request-code/` | `{email,purpose:"verify" or "reset"}` → generic response |
| POST | `auth/reset-password/` | `{email,code,password}` → updated password |
| POST | `auth/refresh/` | `{refresh}` → new access and rotated refresh |
| POST | `auth/logout/` | `{refresh}` with bearer token → 204 |
| GET/PATCH | `auth/me/` | profile; editable name/level |
| DELETE | `auth/me/` | `{password}` with bearer token → account and backup deletion |
| GET | `books/` | book metadata list; owner-private Drive identifiers excluded |
| GET | `books/{id}/chapters/` | chapter list with guide data |
| GET | `books/{id}/lessons/?chapter={chapter_id}` | optional chapter filter |
| GET | `search/?q=ভেক্টর` | up to 60 matching server lessons |
| GET | `formulas/` | typed formula atlas |
| GET | `supplements/` | measurement bridge |
| GET | `books/{id}/release/` | latest downloadable package metadata |
| GET | `books/{id}/download/` | streamed ZIP; ETag and X-Content-SHA256 |
| GET | `updates/` | currently published releases |
| GET | `backup/` | current account's latest snapshot, or null |
| PUT | `backup/` | `{snapshot:{schema_version:1,bookmarks:[],notes:[],reviews:[],review_log:[]}}`; maximum 2 MB |

Release example:

```json
{
  "book_id":"ssc_physics_bn_2026",
  "schema_version":"3.0.0",
  "content_version":"2026.11.23.1",
  "bytes":57653338,
  "sha256":"64 hex characters",
  "url":"https://your-domain/api/v1/books/ssc_physics_bn_2026/download/",
  "published_at":"ISO-8601 UTC timestamp"
}
```

OTP lifetime: 10 minutes; maximum 5 failed attempts for a code; at least 60 seconds between requests. API-level auth/OTP throttling is configured in settings. OTP values are emailed, never returned in JSON. Production rate limits use the configured Django cache; replace the default per-process cache with a shared cache when scaling to multiple API workers.

Error envelope from DRF exceptions: `{message:"readable error",errors:{...}}`. Direct validation responses may also include a `code`. The Flutter client handles the message and HTTP status. Development console email is intentional; configure SMTP for delivery.
