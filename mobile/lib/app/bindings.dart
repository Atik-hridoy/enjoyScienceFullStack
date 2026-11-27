import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/settings_service.dart';
import '../data/account_service.dart';
import '../data/content_repository.dart';
import '../data/user_repository.dart';
import '../features/home/home_controller.dart';
import '../features/library/library_controller.dart';
import '../features/profile/profile_controller.dart';

class RootBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiClient(), permanent: true);
    Get.put(ContentRepository(), permanent: true);
    Get.put(UserRepository(), permanent: true);
    Get.put(AccountService(Get.find(), Get.find<SettingsService>()), permanent: true);
  }
}

class HomeBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(HomeController.new);
    Get.lazyPut(LibraryController.new);
    Get.lazyPut(ProfileController.new);
  }
}
