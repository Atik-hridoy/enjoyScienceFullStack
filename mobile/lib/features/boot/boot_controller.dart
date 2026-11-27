import 'dart:io';

import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/api_client.dart';
import '../../core/settings_service.dart';
import '../../data/account_service.dart';
import '../../data/content_repository.dart';
import '../../data/user_repository.dart';
import '../../data/pack_service.dart';

class BootController extends GetxController {
  final error = ''.obs;
  @override
  void onReady() {
    super.onReady();
    start();
  }

  Future<void> start() async {
    error.value = '';
    try {
      final dir = await getApplicationSupportDirectory();
      await dir.create(recursive: true);
      final content = Get.find<ContentRepository>();
      await content.init(dir.path);
      final users = Get.find<UserRepository>();
      await users.init(p.join(dir.path, 'personal.sqlite'));
      final account = Get.find<AccountService>();
      await account.init();
      final packDir = Directory(p.join(dir.path, 'books'));
      await packDir.create(recursive: true);
      final packs = Get.put(PackService(Get.find<ApiClient>(), content, packDir.path));
      await packs.init();
      final settings = Get.find<SettingsService>();
      Get.offAllNamed(
        !settings.onboarded
            ? '/onboarding'
            : account.signedIn || settings.prefs.getBool('guest') == true
            ? '/home'
            : '/welcome',
      );
    } catch (e) {
      error.value = 'শুরু করা যায়নি। আবার চেষ্টা করো।\n$e';
    }
  }
}
