import 'package:get/get.dart';

import '../../core/models.dart';
import '../../core/search_aliases.dart';
import '../../data/content_repository.dart';

class FormulasController extends GetxController {
  final all = <Json>[].obs, query = ''.obs, error = ''.obs, loading = true.obs;
  List<Json> get filtered => all.where((f) {
    final text =
        '${f['title']} ${f['latex']} ${maps(f['symbols']).map((s) => s['meaning']).join(' ')}'
            .toLowerCase();
    return searchTerms(query.value).any((q) => text.contains(q.toLowerCase()));
  }).toList();
  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      all.assignAll(await Get.find<ContentRepository>().formulas());
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }
}
