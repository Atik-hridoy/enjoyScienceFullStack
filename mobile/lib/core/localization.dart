import 'package:get/get.dart';
import 'l10n/catalog0.dart';
import 'l10n/catalog1.dart';
import 'l10n/catalog2.dart';
import 'l10n/catalog3.dart';
import 'l10n/chapters0.dart';
import 'l10n/chapters1.dart';

bool get isEnglish => Get.locale?.languageCode == 'en';
String get brandName => isEnglish ? 'Sutro' : 'সূত্র';
final interfaceTranslations = <String, String>{
  ...catalog0,
  ...catalog1,
  ...catalog2,
  ...catalog3,
  ...chapters0,
  ...chapters1,
};
String tr(String value) {
  if (!isEnglish) return value;
  final exact = interfaceTranslations[value];
  if (exact != null) return exact;
  for (final rule in _rules) {
    final m = rule.$1.firstMatch(value);
    if (m != null) return rule.$2(m);
  }
  return value;
}

final _rules = <(RegExp, String Function(RegExpMatch))>[
  (RegExp(r'^(.+) (১ম|২য়) পত্র$'), (m) => '${tr(m[1]!)} · Paper ${m[2] == "১ম" ? "I" : "II"}'),
  (RegExp(r'^(\d+) পৃষ্ঠা$'), (m) => '${m[1]} pages'),
  (RegExp(r'^পৃষ্ঠা (\d+)$'), (m) => 'Page ${m[1]}'),
  (RegExp(r'^(\d+) টি কার্ড$'), (m) => '${m[1]} cards'),
  (RegExp(r'^(\d+) টি$'), (m) => '${m[1]}'),
  (RegExp(r'^(SSC|HSC) / বিজ্ঞান$'), (m) => '${m[1]} / Science'),
  (RegExp(r'^(\d+)টি ছোট পাঠ$'), (m) => '${m[1]} short lessons'),
  (RegExp(r'^(\d+) পৃষ্ঠা · ছোট টপিকে রিভিশন$'), (m) => '${m[1]} pages · Topic-by-topic revision'),
  (RegExp(r'^আবার পাঠাতে (\d+) সেকেন্ড$'), (m) => 'Resend in ${m[1]} seconds'),
  (RegExp(r'^(.+)-এ পাঠানো ৬ সংখ্যার কোড দাও।$'), (m) => 'Enter the 6-digit code sent to ${m[1]}.'),
  (RegExp(r'^(.+) (১ম|২য়)$'), (m) => '${tr(m[1]!)} ${m[2] == "১ম" ? "I" : "II"}'),
  (RegExp(r'^হ্যালো, (.+)$'), (m) => 'Hello, ${m[1] == "বন্ধু" ? "friend" : m[1]}'),
  (
    RegExp(r'^(\d+)টি কার্ডে মনে করার চেষ্টা করেছ। পরের রিভিশনের সময় আপডেট হয়েছে।$'),
    (m) => 'You attempted ${m[1]} cards. Your next reviews are scheduled.',
  ),
  (RegExp(r'^(\d+)টি পাঠ ফিরে দেখার সময়$'), (m) => '${m[1]} lessons ready to review'),
  (
    RegExp(r'^SI, মাত্রা ও মাপযন্ত্র\n১১টি ছোট রিভিশন কার্ড$'),
    (m) => 'SI, dimensions & instruments\n11 short revision cards',
  ),
  (
    RegExp(r'^সূত্র ১\.[12]\n.*$', dotAll: true),
    (m) => 'Sutro 1.2\nRevision notes. Use the original textbook to study in depth.',
  ),
  (
    RegExp(r'^শুরু করা যায়নি। আবার চেষ্টা করো।\n(.*)$', dotAll: true),
    (m) => 'Could not start. Please try again.\n${m[1]}',
  ),
];
