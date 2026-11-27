import 'package:get/get.dart';

import '../../core/models.dart';
import '../../core/search_aliases.dart';
import '../../data/content_repository.dart';

class LibraryController extends GetxController {
  final results = <Topic>[].obs, formulas = <Json>[].obs;
  final query = ''.obs, busy = false.obs;
  Worker? worker;
  @override
  void onInit() {
    super.onInit();
    worker = debounce(query, (_) => search(), time: const Duration(milliseconds: 250));
  }

  Future<void> search() async {
    final requested = query.value;
    busy.value = true;
    final found = <Topic>[];
    for (final term in searchTerms(requested)) {
      found.addAll(await Get.find<ContentRepository>().search(term));
    }
    final unique = {for (final topic in found) topic.id: topic};
    if (query.value == requested) {
      results.assignAll(unique.values);
      busy.value = false;
    }
  }

  Future<void> loadFormulas() async {
    formulas.assignAll(await Get.find<ContentRepository>().formulas());
  }

  @override
  void onClose() {
    worker?.dispose();
    super.onClose();
  }
}
