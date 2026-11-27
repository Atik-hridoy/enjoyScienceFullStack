import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../data/content_repository.dart';
import '../../data/pack_service.dart';

class BookController extends GetxController {
  late Book book;
  final chapters = <Json>[].obs;
  final lessons = <Topic>[].obs;
  final loading = true.obs;
  final error = ''.obs;
  PackService get packs => Get.find();
  @override
  void onInit() {
    super.onInit();
    book = Get.arguments as Book;
    load();
  }

  Future<void> load() async {
    try {
      final repo = Get.find<ContentRepository>();
      chapters.assignAll(await repo.chapters(book.id));
      lessons.assignAll(await repo.lessons(bookId: book.id));
      loading.value = false;
      if (await repo.syncBook(Get.find<ApiClient>(), book.id)) {
        chapters.assignAll(await repo.chapters(book.id));
        lessons.assignAll(await repo.lessons(bookId: book.id));
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  List<Topic> inChapter(String id) => lessons.where((e) => e.chapterId == id).toList();
  Future<void> download() async {
    await packs.download(book.id);
    await load();
  }
}
