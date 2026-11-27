import 'package:get/get.dart';

import '../../core/models.dart';
import '../../data/user_repository.dart';

class SessionController extends GetxController {
  late List<Topic> topics;
  final index = 0.obs, revealed = false.obs, complete = false.obs, busy = false.obs;
  Topic get current => topics[index.value];
  @override
  void onInit() {
    super.onInit();
    topics = (Get.arguments as List).cast<Topic>();
  }

  Future<void> rate(String result) async {
    if (busy.value) {
      return;
    }
    busy.value = true;
    try {
      await Get.find<UserRepository>().record(current.id, result);
      revealed.value = false;
      if (index.value + 1 >= topics.length) {
        complete.value = true;
      } else {
        index.value++;
      }
    } finally {
      busy.value = false;
    }
  }
}
