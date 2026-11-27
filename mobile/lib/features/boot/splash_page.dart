import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/brand.dart';
import 'boot_controller.dart';

class SplashPage extends GetView<BootController> {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Spacer(),
            const BrandMark(size: 82),
            const SizedBox(height: 24),
            LText(
              'সূত্র',
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const LText('পড়া ফিরে আসুক মনে।'),
            const Spacer(),
            Obx(
              () => controller.error.isEmpty
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Column(
                      children: [
                        LText(controller.error.value, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: controller.start,
                          child: const LText('আবার চেষ্টা করো'),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 28),
            const LText(
              'SSC  /  HSC',
              style: TextStyle(fontFamily: 'Manrope', letterSpacing: 3, fontSize: 12),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}
