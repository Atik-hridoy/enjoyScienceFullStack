// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/models.dart';
import '../../core/localization.dart';
import '../../core/settings_service.dart';
import '../../data/content_repository.dart';
import '../../data/user_repository.dart';
import '../../data/pack_service.dart';

class ReaderController extends GetxController {
  late Topic topic;
  final formulas = <Json>[].obs;
  final bookmarked = false.obs, answerShown = false.obs;
  final note = TextEditingController();
  final noteSaved = false.obs, busy = false.obs, rated = false.obs;
  @override
  void onInit() {
    super.onInit();
    topic = Get.arguments as Topic;
    load();
  }

  Future<void> load() async {
    formulas.assignAll(await Get.find<ContentRepository>().formulas(topic.formulaIds));
    bookmarked.value = await Get.find<UserRepository>().bookmarked(topic.id);
    note.text = await Get.find<UserRepository>().note(topic.id);
    await Get.find<SettingsService>().rememberTopic(topic.id);
  }

  Future<void> toggleBookmark() async {
    await Get.find<UserRepository>().toggleBookmark(topic.id);
    bookmarked.value = !bookmarked.value;
  }

  Future<void> saveNote() async {
    await Get.find<UserRepository>().saveNote(topic.id, note.text);
    noteSaved.value = true;
  }

  Future<void> rate(String result) async {
    if (busy.value || rated.value) {
      return;
    }
    busy.value = true;
    try {
      await Get.find<UserRepository>().record(topic.id, result);
      rated.value = true;
    } finally {
      busy.value = false;
    }
  }

  void openSource() {
    final source = maps(topic.data['source_sections']).firstOrNull;
    final bid = topic.bookId.isNotEmpty ? topic.bookId : source?['book_id']?.toString() ?? '';
    final path = Get.find<PackService>().pdfPath(bid);
    if (path == null) {
      Get.snackbar(
        tr('বইটি ডাউনলোড করো'),
        tr('লাইব্রেরি থেকে সংশ্লিষ্ট মূল বইয়ের প্যাক নামিয়ে নাও।'),
      );
      return;
    }
    final page = topic.bookId.isNotEmpty
        ? topic.page
        : (source?['pdf_page_start'] as num?)?.toInt() ?? 1;
    Get.toNamed('/pdf', arguments: {'path': path, 'page': page, 'title': topic.title});
  }

  @override
  void onClose() {
    note.dispose();
    super.onClose();
  }
}
