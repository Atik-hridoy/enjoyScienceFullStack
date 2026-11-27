// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/settings_service.dart';

class OnboardingController extends GetxController {
  final page = 0.obs;
  final pager = PageController();
  final settings = Get.find<SettingsService>();
  Future<void> next() async {
    if (page.value < 2) {
      await pager.nextPage(
        duration:
            settings.reduceMotion.value ||
                (Get.context != null && MediaQuery.disableAnimationsOf(Get.context!))
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      await finish();
    }
  }

  Future<void> finish() async {
    await settings.finishOnboarding();
    Get.offAllNamed('/welcome');
  }

  @override
  void onClose() {
    pager.dispose();
    super.onClose();
  }
}
