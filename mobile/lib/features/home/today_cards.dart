// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../widgets/localized_text.dart';
import '../../widgets/primitives.dart';
import '../../widgets/motion/press_feedback.dart';
import 'home_controller.dart';

class RevisionHero extends StatelessWidget {
  const RevisionHero(this.c, {super.key});
  final HomeController c;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: SutroTheme.lime.withValues(alpha: .8),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LText(
                      'দিনের লক্ষ্য',
                      style: TextStyle(fontSize: 12, color: SutroTheme.ink),
                    ),
                    const SizedBox(height: 7),
                    LText(
                      'রিভিশনের সময়',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: SutroTheme.ink),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LText(
                '${c.completed.value}/${c.settings.goal.value}',
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: SutroTheme.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(end: (c.completed.value / c.settings.goal.value).clamp(0, 1)),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 380),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              color: SutroTheme.ink,
              backgroundColor: Colors.white60,
            ),
          ),
          const SizedBox(height: 12),
          LText(
            c.dueCount.value == 0
                ? 'নতুন পাঠ বেছে নাও'
                : '${c.dueCount.value}টি পাঠ ফিরে দেখার সময়',
            style: const TextStyle(fontSize: 12, color: Color(0xFF434938)),
          ),
          const SizedBox(height: 18),
          BusyButton(
            label: 'রিভিশন শুরু করো',
            onPressed: c.startRevision,
            icon: SutroIcons.arrowUpRight,
          ),
        ],
      ),
    ),
  );
}

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final item in const [
        (SutroIcons.function, 'সূত্র', '/formulas'),
        (SutroIcons.bookmarkSimple, 'রাখা পাঠ', '/saved'),
        (SutroIcons.downloadSimple, 'ডাউনলোড', '/downloads'),
      ])
        Expanded(
          child: PressFeedback(
            child: TextButton(
              onPressed: () => Get.toNamed(item.$3),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              ),
              child: Column(
                children: [
                  Icon(item.$1, size: 22),
                  const SizedBox(height: 7),
                  LText(item.$2, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
