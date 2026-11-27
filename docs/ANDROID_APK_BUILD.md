# সূত্র ১.২ — motion ও language update

২৫ নভেম্বর ২০২৬। Version `1.2.0+3`; package `co.innovationark.sutro.preview`; Android 24+; ARM64।

## কী বদলেছে

- বাংলা / English interface এবং ফোনে ভাষা পছন্দ সংরক্ষণ। Home, onboarding, welcome ও profile থেকে বদলানো যায়।
- Menu, forms, validation message, action label ও chapter navigation-এর English copy। ১৪৫টি স্বতন্ত্র chapter title-এর English label যাচাই হয়েছে।
- English science keyword দিয়ে আসল বাংলা revision index-এ search; যেমন `cell`, `force`, `motion`। মূল বইয়ের নোট, প্রশ্ন ও PDF বাংলাতেই থাকে; English reader-এ ভাষা স্পষ্ট করা আছে।
- Tab-এর state ও scroll position রেখে transition; shared book cover animation; button press, bookmark, progress ও answer reveal motion। App ও device-এর reduced-motion setting মানে।
- বড় generic card ও decorative slogan কমিয়ে বই, আসল review progress ও last-opened topic-কে অগ্রাধিকার। নতুন network translation service বা backend প্রয়োজন নেই।

## যাচাই

- Full mobile suite: ১৮টি test পাস। আসল Flutter frame থেকে motion capture test-ও পাস। Analyzer: কোনো issue নেই।
- Light/dark, ছোট screen, ১.৮× text, language persistence, English forms/errors, actual English-keyword search, tab state/scroll retention, reduced motion, book/chapter/reader navigation, backup ও content integrity পরীক্ষা পাস। সব ১৮৭ সূত্র renderer-এ parse হয়েছে।
- APK: AOT-compiled optimized release preview; debug VM / kernel blob নেই। এটি Play Store production release নয়।
- APK signature, ZIP CRC ও ১৬ KiB ZIP alignment পাস। সাতটি ARM64 native library-এর load segment অন্তত ১৬ KiB aligned।
- Retained preview signing key-এর certificate মিলেছে। আগের Design Preview-এর ওপর update করা যাবে; মূল সূত্র package আলাদা থাকে।
- Bundled database/source database hash মিলেছে; integrity check পাস। ১৩ বই, ৯৮১ lesson, ১৮৭ formula, ১১ supplement এবং ১১৭৯ search record। “কোষ” search-এ 78টি record মেলে।
- Handwritten Dart library file সর্বোচ্চ 175 লাইন। GetX/Dio এবং বিদ্যমান repositories/controllers বজায় আছে।

## ব্যবহার ও সীমা

Offline পড়তে “অ্যাকাউন্ট ছাড়াই পড়ো” বেছে নাও। Source PDF per-book ZIP import দিয়ে যোগ করা যায়। API URL configure করা নেই; login, online backup ও server download নিজের backend সংযোগ দিয়ে build করার পরে চলবে। Backend code ও content schema অপরিবর্তিত; আগের আটটি backend test-এর ফল নতুন করে চালানো হয়নি।

`Sutro_Motion_Demo.mp4` ১০.২ সেকেন্ডের actual Flutter render recording; এটি physical-device FPS benchmark নয়। এই delivery-তে বাস্তব ফোন/emulator runtime, iOS build বা server deployment পরীক্ষার দাবি নেই।

APK bytes: 37486019

SHA-256: `07fd767540c692e29ade6ca3760581e47dca335e3db4060f22f47b06723edaff`
