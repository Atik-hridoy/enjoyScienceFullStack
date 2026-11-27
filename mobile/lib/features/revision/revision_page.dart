import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';

import '../../core/theme.dart';
import '../../data/content_repository.dart';
import '../../widgets/primitives.dart';
import '../../widgets/topic_tile.dart';
import '../home/home_controller.dart';
import '../home/today_cards.dart';

class RevisionPage extends GetView<HomeController> {
  const RevisionPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    bottomPadding: 150,
    children: [
      const SizedBox(height: 12),
      LText('মনে করার সময়', style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 10),
      const LText('আগে চেষ্টা করো। তারপর উত্তর মিলিয়ে দেখো।'),
      const SizedBox(height: 24),
      RevisionHero(controller),
      const SectionTitle('তোমার তালিকা'),
      Obx(
        () => controller.due.isEmpty
            ? const EmptyPanel(
                title: 'তালিকা ধীরে ধীরে তৈরি হবে',
                body:
                    'লাইব্রেরি থেকে একটি পাঠ খুলে প্রশ্নের উত্তর দাও। তারপর মনে থাকার অবস্থা বেছে নাও।',
                icon: SutroIcons.clockCounterClockwise,
              )
            : Column(children: controller.due.map(TopicTile.new).toList()),
      ),
      const SectionTitle('পরিমাপের ভিত্তি'),
      Material(
        color: SutroTheme.yellow,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            final topics = await Get.find<ContentRepository>().supplements();
            Get.toNamed('/topics', arguments: {'title': 'ভৌতজগৎ ও পরিমাপ', 'topics': topics});
          },
          child: const Padding(
            padding: EdgeInsets.all(22),
            child: Row(
              children: [
                Icon(SutroIcons.ruler, size: 30, color: SutroTheme.ink),
                SizedBox(width: 16),
                Expanded(
                  child: LText(
                    'SI, মাত্রা ও মাপযন্ত্র\n১১টি ছোট রিভিশন কার্ড',
                    style: TextStyle(color: SutroTheme.ink),
                  ),
                ),
                Icon(SutroIcons.arrowUpRight, color: SutroTheme.ink),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
