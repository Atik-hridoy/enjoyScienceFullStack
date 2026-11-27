import 'package:get/get.dart';

import '../../core/models.dart';
import '../../core/settings_service.dart';
import '../../data/content_repository.dart';
import '../../data/user_repository.dart';

class HomeController extends GetxController {
  final tab = 0.obs, completed = 0.obs, dueCount = 0.obs;
  final books = <Book>[].obs, due = <Topic>[].obs, saved = <Topic>[].obs;
  final loading = true.obs, error = ''.obs;
  Worker? worker;
  Worker? readingWorker;
  final resume = Rxn<Topic>();
  ContentRepository get content => Get.find();
  UserRepository get users => Get.find();
  SettingsService get settings => Get.find();
  @override
  void onInit() {
    super.onInit();
    readingWorker = ever(settings.readingId, (_) => loadResume());
    load();
    worker = ever(users.revision, (_) => refreshProgress());
  }

  Future<void> load() async {
    try {
      books.assignAll(await content.books());
      await refreshProgress();
      await loadResume();
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadResume() async {
    final id = settings.readingId.value;
    resume.value = id.isEmpty ? null : await content.topic(id);
  }

  Future<void> refreshProgress() async {
    completed.value = await users.todayCount();
    final ids = await users.dueIds();
    dueCount.value = ids.length;
    due.assignAll((await Future.wait(ids.take(20).map(content.topic))).whereType<Topic>());
    saved.assignAll(
      (await Future.wait((await users.bookmarkIds()).map(content.topic))).whereType<Topic>(),
    );
  }

  Future<void> startRevision() async {
    var topics = due.toList();
    if (topics.isEmpty) {
      final levelBooks = books.where((b) => b.level == settings.level.value);
      if (levelBooks.isNotEmpty) {
        topics = (await content.lessons(
          bookId: levelBooks.first.id,
        )).take(settings.goal.value).toList();
      }
    }
    if (topics.isNotEmpty) {
      Get.toNamed('/session', arguments: topics);
    }
  }

  @override
  void onClose() {
    worker?.dispose();
    readingWorker?.dispose();
    super.onClose();
  }
}
