import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';

import '../../widgets/book_card.dart';
import '../../widgets/primitives.dart';
import '../../widgets/topic_tile.dart';
import '../home/home_controller.dart';
import 'library_controller.dart';

class LibraryPage extends GetView<LibraryController> {
  const LibraryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    return PageFrame(
      bottomPadding: 150,
      children: [
        const SizedBox(height: 12),
        LText('তোমার লাইব্রেরি', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 10),
        const LText('একটি বই। অনেক ছোট আবিষ্কার।'),
        const SizedBox(height: 24),
        TextField(
          onChanged: (s) => controller.query.value = s,
          decoration: InputDecoration(
            hintText: tr('সব বইয়ের টপিক খুঁজো'),
            prefixIcon: Icon(SutroIcons.magnifyingGlass),
          ),
        ),
        const SizedBox(height: 20),
        Obx(
          () => controller.query.value.trim().isNotEmpty
              ? Column(
                  children: [
                    if (controller.busy.value) const LinearProgressIndicator(),
                    if (!controller.busy.value && controller.results.isEmpty)
                      const EmptyPanel(
                        title: 'এখনও কোনো মিল নেই',
                        body: 'অন্য একটি ছোট শব্দ দিয়ে খুঁজে দেখো।',
                        icon: SutroIcons.magnifyingGlass,
                      ),
                    ...controller.results.map(
                      (e) => TopicTile(
                        e,
                        subtitle: home.books.firstWhereOrNull((b) => b.id == e.bookId)?.title,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'SSC', label: LText('SSC')),
                          ButtonSegment(value: 'HSC', label: LText('HSC')),
                        ],
                        selected: {home.settings.level.value},
                        onSelectionChanged: (s) => home.settings.setLevel(s.first),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (home.settings.level.value == 'HSC') ...[
                      const LText(
                        'BOU রেফারেন্স বই',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (home.loading.value) const LinearProgressIndicator(),
                    if (home.error.isNotEmpty) InlineMessage(home.error.value),
                    ...orderedBooks(
                      home.books.where((b) => b.level == home.settings.level.value),
                    ).indexed.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: BookCard(e.$2, number: e.$1 + 1),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
