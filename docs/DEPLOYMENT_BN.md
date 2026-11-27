# চালানো ও প্রকাশের নির্দেশনা

## স্থানীয় server

Root README-এর Python বা Docker পদ্ধতি অনুসরণ করো। Server চালানোর পরে `health/`, `books/`, একটি book release এবং download পরীক্ষা করো। `import_content` পুনরায় চালালে একই ID-তে data update হয়; duplicate book তৈরি হয় না। নতুন content version দিতে `--content-version` ব্যবহার করো।

## নতুন কনটেন্ট প্রকাশ

১. প্রস্তুত schema 3.0.0-এর JSON `content/Revision_Content/`-এ রাখো।
২. সংশ্লিষ্ট per-book ZIP `content/packs/`-এ রাখো। পূর্ণ master ZIP-কে per-book ZIP হিসেবে ব্যবহার কোরো না।
৩. `python manage.py import_content --content-version 2026.11.23.2` চালাও।
৪. release response-এর size/hash এবং download যাচাই করো। ফোনে ডাউনলোড করা পুরোনো data স্বয়ংক্রিয়ভাবে হারায় না।

## VPS-এ Docker

Code এবং content রাখার পর root `.env`-এ নিজের দীর্ঘ random secrets, allowed domain এবং SMTP দাও। Production profile-এ public domain-এর DNS VPS-এর IP-তে নির্দেশ করতে হবে।

```dotenv
DJANGO_DEBUG=0
DJANGO_ALLOWED_HOSTS=api.your-domain.com
DOMAIN=api.your-domain.com
TRUST_PROXY=1
SECURE_SSL_REDIRECT=1
```

```bash
docker compose --profile production up -d --build
docker compose exec api python manage.py createsuperuser
```

Caddy domain-এর HTTPS পরিচালনা করে। বাইরের ব্যবহারকারীর জন্য ৮০/৪৪৩ খোলা রাখো; API-এর সরাসরি ৮০০০ port production firewall-এ বন্ধ রাখো। PostgreSQL port Compose-এ বাইরের জন্য প্রকাশিত নয়। `postgres_data`, `media_data` এবং প্রয়োজনীয় config-এর backup রাখো।

এই কাজের সময়ে কোনো VPS-এ deployment বা domain configuration করা হয়নি। Docker/Compose ফাইল দেওয়া আছে; নির্বাচিত host-এ চালাতে হবে।

## Android release signing

`mobile/android/key.properties.example` অনুসরণ করে নিজের keystore-এর path/password বসাও। Actual keystore ও `key.properties` source repository-তে দেবে না।

```bash
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.your-domain.com/api/v1/
```

Debug APK ব্যক্তিগত পরীক্ষার জন্য; এটি Play Store publishing artifact নয়। Production API URL-এ HTTPS লাগবে। iOS signing/build macOS ও নিজের Apple development configuration দিয়ে করতে হবে।

## Content review

বাংলা notes ও source PDF আগের প্রস্তুত package-এর। HSC অংশ BOU reference; নির্দিষ্ট বাণিজ্যিক লেখক বা পরীক্ষাবর্ষের অনুমোদিত পূর্ণ সংস্করণ বলে প্রকাশ করবে না। শিক্ষাগত যাচাইয়ের পর নিজের release policy অনুযায়ী কনটেন্ট প্রকাশ করো।

## Design preview signing

`ORG_GRADLE_PROJECT_sutroPreview=true` দিলে debug build-এর package suffix `.preview` এবং label “সূত্র Preview” হয়। Production package স্বয়ংক্রিয়ভাবে বদলায় না।

Preview signing backup থাকলে তার README অনুসরণ করো: keystore `mobile/android/app/sutro-preview.jks`, properties `mobile/android/preview-key.properties`। এই দুটি file commit করবে না; source archive-এ অন্তর্ভুক্ত নেই। Backup না দিলে Android-এর স্থানীয় debug key ব্যবহৃত হবে; ভিন্ন key দিয়ে তৈরি APK একই package-এর আগের install update করতে পারবে না।
