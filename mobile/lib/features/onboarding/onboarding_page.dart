import '../../widgets/language_menu.dart';
import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';

import '../../widgets/brand.dart';
import '../../widgets/primitives.dart';
import 'onboarding_controller.dart';
import 'onboarding_step.dart';

class OnboardingPage extends GetView<OnboardingController> {
  const OnboardingPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 16, 0),
            child: Row(
              children: [
                const BrandMark(size: 32),
                const SizedBox(width: 10),

                const Spacer(),
                const Flexible(child: LanguageMenu()),
                Flexible(
                  child: TextButton(onPressed: controller.finish, child: const LText('এড়িয়ে যাও')),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: controller.pager,
              onPageChanged: (v) => controller.page.value = v,
              children: List.generate(3, (i) => OnboardingStep(index: i, controller: controller)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Obx(
              () => Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: controller.page.value == i ? 28 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: controller.page.value == i
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  BusyButton(
                    label: controller.page.value == 2 ? 'শুরু করো' : 'পরবর্তী',
                    onPressed: controller.next,
                    icon: SutroIcons.arrowRight,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
