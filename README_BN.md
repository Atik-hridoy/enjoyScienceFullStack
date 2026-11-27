# সূত্র — Flutter অ্যাপ ও Django backend

বাংলা SSC/HSC বিজ্ঞান রিভিশনের জন্য কার্যকর Flutter source ও Django REST backend। ১.২ সংস্করণে বাংলা/English UI, ভাষা পছন্দ সংরক্ষণ, English science keyword search, animated tabs, shared book transition, press feedback এবং reduced motion আছে। বইয়ের নোট মূল বাংলা ভাষাতেই থাকে; ১৪৫টি chapter-এর English navigation label আছে।

## কী তৈরি হয়েছে

- Splash ও স্থানীয় ডেটা প্রস্তুতি; তিন ধাপের onboarding; SSC/HSC ও দৈনিক লক্ষ্য বাছাই।
- ইমেইল registration, ছয় সংখ্যার verification code, login, resend, forgot/reset password, token refresh, logout, profile edit ও account deletion।
- অ্যাকাউন্ট ছাড়াই অফলাইন পড়া; Today, Library, Revision ও Profile।
- ১৩ বইয়ের ৯৮১ পাঠের স্থানীয় ডেটা, ১৮৭ সূত্র ও ১১ পরিমাপ কার্ড।
- অধ্যায়/পাঠ ব্রাউজিং, সব বইয়ের বাংলা সার্চ, সূত্রের প্রতীক/একক/শর্ত ও মূল পৃষ্ঠার PDF viewer।
- উত্তর আড়াল করে মনে করার চেষ্টা; নিজের ফল জানানোর পর পরবর্তী রিভিশনের সময় নির্ধারণ।
- বুকমার্ক, ব্যক্তিগত নোট, স্থানীয় backup export/import এবং অ্যাকাউন্টভিত্তিক ঐচ্ছিক online backup।
- মূল PDF-সহ per-book ZIP download/import, checksum, archive path, manifest ও file integrity verification; বাতিল/সরানোর ব্যবস্থা।
- Django Admin, content import command, versioned download API, migrations, Docker Compose-এ PostgreSQL, ঐচ্ছিক Caddy HTTPS configuration এবং CI workflow।

## ফোল্ডার

| অবস্থান | কাজ |
|---|---|
| `mobile/` | Flutter + GetX + Dio; Android/iOS project ও পরীক্ষাগুলো |
| `backend/` | Django/DRF, email auth, content API, backup ও admin |
| `content/Revision_Content/` | প্রস্তুত JSON seed; import command-এর ইনপুট |
| `content/packs/` | ১৩টি মূল বইয়ের ZIP; Complete archive-এ যুক্ত |
| `docs/` | API, architecture, deployment ও পরীক্ষার তথ্য |
| `design/previews/` | আসল Flutter widget engine থেকে render করা UI |

**Complete source archive নিলে সব data ও book pack একসঙ্গে আছে।** ছোট Flutter-only archive-এ স্থানীয় পড়ার ডেটা আছে। ছোট Backend-only archive-এ JSON seed আছে; মূল PDF download চালু করতে আগের Drive-এর ১৩টি বইয়ের ZIP `content/packs/`-এ রাখতে হবে।

## দ্রুত backend চালানো — Windows / PowerShell

প্রথমে Python 3.12 বা পরবর্তী সমর্থিত সংস্করণ লাগবে। নিচের command Complete source-এর root থেকে চালাও।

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

PowerShell activation বন্ধ থাকলে সরাসরি `.\.venv\Scripts\python.exe` দিয়ে command চালানো যায়। Development-এ `DATABASE_URL` না দিলে SQLite চলে; PostgreSQL ব্যবহার করতে `.env`-এ নিজের সংযোগ দাও। `.env` স্বয়ংক্রিয়ভাবে পড়া হয়।

- API health: `http://127.0.0.1:8000/health/`
- Admin: `http://127.0.0.1:8000/admin/`
- বই: `http://127.0.0.1:8000/api/v1/books/`

Development-এ verification/reset code **backend terminal-এ email হিসেবে ছাপা হবে**। বাস্তব ব্যবহারকারীর কাছে email পৌঁছাতে `.env`-এ SMTP credentials ও `django.core.mail.backends.smtp.EmailBackend` বসাতে হবে। কোনো স্থির OTP বা bypass login নেই।

ফোন দিয়ে একই Wi-Fi থেকে backend ব্যবহার করলে কম্পিউটারের LAN IP `DJANGO_ALLOWED_HOSTS`-এ যোগ করো; port 8000-এ সংযোগ অনুমোদিত থাকতে হবে। Development server স্থানীয় পরীক্ষার জন্য।

## Flutter চালানো

পরীক্ষিত Flutter 3.50.1 / Dart 3.14.0। Android Studio-এর Android SDK ও JDK 21 দিয়ে Android build করো। Android SDK Platform 35 ও 36, Build Tools 36.0.0, NDK 28.2.13676358 এবং CMake 3.22.1 প্রয়োজন; Android Studio-এর SDK Manager থেকে এগুলো যোগ করা যায়। iOS build-এর জন্য macOS/Xcode লাগবে।

```powershell
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1/
```

`10.0.2.2` Android emulator থেকে কম্পিউটারের localhost। বাস্তব ফোনে কম্পিউটারের LAN IP বসাও, যেমন `http://192.168.1.20:8000/api/v1/`। URL-এর শেষে `/api/v1/` ও শেষ slash রাখো।

API URL না দিলে অ্যাপ guest/offline পড়ার জন্য খোলে; server-নির্ভর account ও download চালু করতে URL দিয়ে build করতে হবে। Debug build-এ HTTP চলে; release build-এ API URL দিলে HTTPS বাধ্যতামূলক।

```powershell
flutter analyze
flutter test
flutter build apk --debug --target-platform android-arm64 --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/v1/
```

APK: `mobile/build/app/outputs/flutter-apk/app-debug.apk`। এটি পরীক্ষার build। Play Store-এর জন্য নিজের keystore, production HTTPS endpoint ও release configuration দিয়ে bundle বানাতে হবে; `docs/DEPLOYMENT_BN.md` দেখো।


## Motion ও language update — ১.২.০+৩

`Sutro_Design_Preview_ARM64.apk` Android ARM64 ফোনের test build। Package `co.innovationark.sutro.preview`; এটি আগের Design Preview-এর ওপর update করা যাবে। আগের মূল সূত্র app থাকলে তার পাশে আলাদা install হবে। পুরোনো অগ্রগতি নিতে আগের app-এর Profile থেকে ফাইলে backup export করে preview app-এ import করতে পারো।

API URL ছাড়া **“অ্যাকাউন্ট ছাড়াই পড়ো”** বেছে নাও। ১৩ বইয়ের ৯৮১ পাঠ, ১৮৭ সূত্র ও ১১ supplement স্থানীয়ভাবে আছে। মূল PDF per-book ZIP import দিয়ে যোগ করা যায়। Account, online backup ও server download নিজের backend URL দিয়ে build করার পরে চলবে।

নতুন preview package নিজে build করতে PowerShell:

```powershell
$env:ORG_GRADLE_PROJECT_sutroPreview="true"
flutter build apk --release --target-platform android-arm64
Remove-Item Env:ORG_GRADLE_PROJECT_sutroPreview
```

এই flag ছাড়া production application ID `co.innovationark.sutro` আগের মতোই থাকে। APK-টি AOT-compiled release preview; Play Store production release নয়। Preview signing backup source ZIP থেকে আলাদা রাখা হয়েছে; নিজের release key দিয়ে production build করবে।

Actual screen renders: `design/previews/`; তিনটি overview board: `design/boards/`। UI ও dependency asset licenses: `design/ASSET_LICENSES.md`।

## Docker + PostgreSQL

Docker/Compose থাকলে root-এ `.env.example` থেকে `.env` বানাও। `POSTGRES_PASSWORD`-এ URL-safe দীর্ঘ random value এবং `DJANGO_SECRET_KEY`-এ অন্তত ৫০ random character বসাও।

```powershell
Copy-Item .env.example .env
# .env সম্পাদনা করো
docker compose up --build
docker compose exec api python manage.py createsuperuser
```

শুরুতে migrations, static collection ও seed import চলে। প্রথম চালু হতে book pack copy/import-এর সময় লাগে। নতুন কনটেন্টের জন্য:

```powershell
docker compose exec api python manage.py import_content --content-version 2026.11.23.2
```

## ব্যবহারকারীর ডেটা

বই ও ব্যক্তিগত অগ্রগতি আলাদা SQLite database-এ। Logout-এ স্থানীয় নোট থাকে। Account delete নিশ্চিত করলে account/online backup ও স্থানীয় ব্যক্তিগত নোট-অগ্রগতি মুছে যায়; বইয়ের প্যাক থাকে। Backup restore-এর আগে স্পষ্ট confirmation আসে। অনলাইন backup স্বয়ংক্রিয়ভাবে পাঠানো হয় না।

## পরিধি

এটি প্রস্তুত রিভিশন কনটেন্ট পড়া এবং বিতরণের অ্যাপ। নতুন অপরিচিত PDF থেকে on-device AI/OCR দিয়ে পুরো বই লেখা, central AI teacher, 3D simulation বা payment gateway এই source-এর অংশ নয়; এগুলোর কাজ হয়েছে বলে কোনো UI দেখানো হয়নি। HSC ডেটা BOU reference; স্বাধীন শিক্ষক অনুমোদনের দাবি নেই।

Stable GetX 4 এখনও Flutter-এর compatibility Material types ব্যবহার করে। তাই Flutter 3.50-এ সেই import-এর deprecation annotation শুধু নির্দিষ্ট import লাইনে রাখা হয়েছে; analyzer-এর error/warning লুকানো হয়নি।

## বাংলা / English এবং motion

Home, onboarding বা welcome-এর বাংলা/EN button থেকে interface language বদলাও। Profile → Language-এও একই পছন্দ আছে। ভাষা ফোনে সেভ থাকে। Menu, forms, validation, actions ও chapter navigation label বদলায়; মূল বই, lesson notes, questions ও PDF-এর ভাষা বদলায় না। English interface-এ এই সীমা দেখানো আছে। Search-এ `cell`, `force`, `motion`, `photosynthesis`-এর মতো English science keyword দিয়ে বাংলা topic খোঁজা যায়।

Tab বদলালে page state ও scroll position থাকে। বইয়ের cover list থেকে detail-এ যায়; answer reveal, bookmark, button press ও review progress-এ ছোট animation আছে। Profile → Reduce motion বা device-এর Remove animations setting মেনে চলে।

Release preview build-এ আগের private preview signing backup দরকার: তার README অনুযায়ী keystore ও preview-key.properties বসাও। Production package ও release key আলাদা। Signing key source ZIP-এ নেই। `Sutro_Motion_Demo.mp4` আসল Flutter render থেকে তৈরি; physical-device FPS benchmark নয়।
