import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';

import '../../core/theme.dart';
import '../../widgets/book_card.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/design_bits.dart';
import '../../widgets/primitives.dart';
import '../../widgets/topic_tile.dart';
import 'book_controller.dart';
import 'book_download_card.dart';

class BookPage extends GetView<BookController> {
  const BookPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: LText('${controller.book.level} / বিজ্ঞান'),
      actions: [
        IconButton(
          tooltip: tr('ডাউনলোড'),
          onPressed: () => Get.toNamed('/downloads'),
          icon: const Icon(SutroIcons.downloadSimple),
        ),
      ],
    ),
    body: PageFrame(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: subjectColor(controller.book.subject),
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TagPill(controller.book.level),
                  const Spacer(),
                  Hero(
                    tag: 'cover-${controller.book.id}',
                    child: BookCover(controller.book, width: 60, height: 80),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              LText(
                subjectName(controller.book.subject),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(color: SutroTheme.ink),
              ),
              const SizedBox(height: 10),
              LText(
                controller.book.title == subjectName(controller.book.subject)
                    ? 'অধ্যায় ধরে পড়ো, ছোট টপিকে মনে রাখো।'
                    : controller.book.title,
                style: const TextStyle(color: SutroTheme.ink),
              ),
              const SizedBox(height: 20),
              LText(
                '${controller.book.pages} পৃষ্ঠা · ছোট টপিকে রিভিশন',
                style: const TextStyle(fontSize: 12, color: SutroTheme.ink),
              ),
            ],
          ),
        ),
        if (isEnglish)
          const Padding(padding: EdgeInsets.only(top: 16), child: LText('বইয়ের নোট বাংলায়')),
        const SectionTitle('অধ্যায় থেকে শুরু'),
        Obx(
          () => controller.loading.value
              ? const LinearProgressIndicator()
              : controller.error.isNotEmpty
              ? InlineMessage(controller.error.value)
              : Column(
                  children: controller.chapters.indexed.map((entry) {
                    final ch = entry.$2;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SurfaceCard(
                        padding: 6,
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          leading: Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: subjectColor(controller.book.subject).withValues(alpha: .55),
                            ),
                            child: LText(
                              '${entry.$1 + 1}'.padLeft(2, '0'),
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontWeight: FontWeight.w700,
                                color: SutroTheme.ink,
                              ),
                            ),
                          ),
                          title: LText(
                            '${ch['title']}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: LText(
                            '${controller.inChapter(ch['chapter_id'] as String).length}টি ছোট পাঠ',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          children: controller
                              .inChapter(ch['chapter_id'] as String)
                              .map(TopicTile.new)
                              .toList(),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        const SectionTitle('মূল বই সঙ্গে রাখো'),
        BookDownloadCard(controller),
        const SizedBox(height: 24),
      ],
    ),
  );
}
