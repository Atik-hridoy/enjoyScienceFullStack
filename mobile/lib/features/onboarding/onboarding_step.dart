import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
import '../../widgets/primitives.dart';
import '../../widgets/science_art.dart';
import '../../widgets/student_hero.dart';
import 'onboarding_controller.dart';

class OnboardingStep extends StatelessWidget {
  const OnboardingStep({super.key, required this.index, required this.controller});
  final int index;
  final OnboardingController controller;
  @override
  Widget build(BuildContext context) {
    const titles = [
      'পড়া ফিরে আসুক\nমনে।',
      'সূত্রের পেছনের\nগল্পটা বোঝো।',
      'তোমার গতি,\nতোমার রিভিশন।',
    ];
    const bodies = [
      'আগে পড়া বিজ্ঞান আবার সহজ করে দেখো। ছোট টপিক, পরিষ্কার ব্যাখ্যা, সব এক জায়গায়।',
      'শুধু সূত্র নয়। প্রতীক, একক ও প্রয়োগের শর্তও থাকুক হাতের কাছে।',
      'উত্তর দেখার আগে মনে করো। প্রতিদিনের ছোট চেষ্টায় শেখাটা থাকুক সঙ্গে।',
    ];
    return LayoutBuilder(
      builder: (context, box) => PageFrame(
        children: [
          if (index == 0)
            StudentHero(height: (box.maxHeight * .51).clamp(210, 320))
          else
            Container(
              height: index == 2 ? 180 : 270,
              width: double.infinity,
              decoration: BoxDecoration(
                color: index == 1 ? SutroTheme.lavender : SutroTheme.lime,
                borderRadius: BorderRadius.circular(32),
              ),
              child: ScienceArt(variant: index),
            ),
          const SizedBox(height: 26),
          LText('${index + 1} / 3', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 12),
          LText(titles[index], style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 14),
          LText(bodies[index], style: Theme.of(context).textTheme.bodyLarge),
          if (index == 2) ...[
            const SizedBox(height: 24),
            const LText('তোমার স্তর', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Obx(
              () => SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'SSC', label: LText('SSC')),
                  ButtonSegment(value: 'HSC', label: LText('HSC')),
                ],
                selected: {controller.settings.level.value},
                onSelectionChanged: (s) => controller.settings.setLevel(s.first),
              ),
            ),
            const SizedBox(height: 16),
            const LText('প্রতিদিন কতটি কার্ড?', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [5, 10, 15]
                    .map(
                      (n) => ChoiceChip(
                        label: LText('$n টি'),
                        selected: controller.settings.goal.value == n,
                        onSelected: (_) => controller.settings.setGoal(n),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
