# অ্যাপ ও backend-এর দায়িত্ব

| কাজ | দায়িত্ব |
|---|---|
| বই, অধ্যায়, পাঠ, সূত্র ও সার্চ | ফোনের bundled SQLite; দৈনন্দিন পড়ায় API প্রয়োজন নেই |
| উত্তর আড়াল/প্রকাশ ও recall rating | Flutter controller ও স্থানীয় user repository |
| ব্যক্তিগত নোট, bookmark ও review time | আলাদা local SQLite; content update-এ মুছে যায় না |
| Verification, reset, login ও account | Django; password validator, expiring hashed OTP ও JWT |
| Token | OS secure storage; profile-এর ক্ষুদ্র cache app-private preferences |
| মূল বই/PDF ও preview | যাচাইকৃত per-book ZIP; download হয়ে app-private directory |
| প্রকাশিত সংস্করণ | PostgreSQL-এর Release record: schema, version, bytes, SHA-256 |
| অনলাইন backup | ব্যবহারকারী চাইলে নিজের account-এ snapshot upload; authenticated user ছাড়া পড়া যায় না |

`mobile/lib/app` routes ও bindings, `core` theme/config/model, `data` storage/network, `domain` recall/ZIP policy, `features` controller/view এবং `widgets` পুনর্ব্যবহারযোগ্য UI। দীর্ঘ widget-গুলো একই feature-এর `part`-এ ভাগ করা। Dart formatter চালিয়ে প্রতিটি handwritten source file ২০০ লাইনের মধ্যে রাখা হয়েছে।

## কনটেন্ট চালু করার পথ

`content/Revision_Content/books/*.json` → backend `import_content` → PostgreSQL records। `content/packs/*.zip` → checked package publication → Release API → Flutter download → SHA-256 → stage extraction → manifest/file verification → local content transaction ও pack installation।

SQL query-তে user input parameter হিসেবে যায়। বাংলা সার্চে title, overview ও search body-তে substring অনুসন্ধান আছে; `%` ও `_` literal হিসেবে escape হয়। মোবাইলের সার্চ index সাধারণ SQLite table-এ রাখা হয়েছে; ঐচ্ছিক FTS module ছাড়াই এটি চলে। Bengali morphology/বানানের সব রূপ স্বয়ংক্রিয়ভাবে সমান করা হয়নি।

## স্মরণচক্র

নিজে পেরেছি: ১, ৩, ৭, ১৪, ৩০ দিনের ব্যবধান; ইঙ্গিত লাগলে প্রায় ১ দিন; না পারলে প্রায় ১০ মিনিট। এটি পরিবর্তনযোগ্য baseline; FSRS-এর পূর্ণ বাস্তবায়ন হিসেবে চিহ্নিত নয়। `review_log`-এ চেষ্টাগুলো এবং `reviews`-এ due time রাখা হয়।

## নির্ভরতা ও সীমা

কনটেন্ট model চালিয়ে runtime-এ তৈরি হয় না; প্রস্তুত ও যাচাইকৃত ডেটা bundled। API URL না দিলে app offline mode-এ শুরু হয়। Server চালু ও SMTP configured থাকলে account flow চলে। কোনো fake subscription, social-login button বা payment success নেই।

শুধু Android/iOS app target। Linux shell থাকলেও সেটি development convenience; সব desktop plugin/platform behavior প্রকাশযোগ্য হিসেবে পরীক্ষা করা হয়নি।
