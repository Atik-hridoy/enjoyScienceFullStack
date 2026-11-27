// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/floating_nav.dart';
import '../../widgets/motion/tab_motion.dart';
import '../library/library_page.dart';
import '../profile/profile_page.dart';
import '../revision/revision_page.dart';
import 'home_controller.dart';
import 'today_page.dart';

class MainShell extends GetView<HomeController> {
  const MainShell({super.key});
  @override
  Widget build(BuildContext context) => Obx(
    () => Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            TabMotion(
              index: controller.tab.value,
              children: const [TodayPage(), LibraryPage(), RevisionPage(), ProfilePage()],
            ),
            if (MediaQuery.viewInsetsOf(context).bottom == 0)
              Positioned(
                bottom: 12,
                left: 24,
                right: 24,
                child: Center(
                  child: FloatingNav(
                    selected: controller.tab.value,
                    onSelect: (i) {
                      FocusManager.instance.primaryFocus?.unfocus();
                      controller.tab.value = i;
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
