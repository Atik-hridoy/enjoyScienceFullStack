import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';

import '../../core/theme.dart';
import '../../widgets/design_bits.dart';
import '../../widgets/formula_card.dart';
import '../../widgets/primitives.dart';
import 'reader_controller.dart';
import 'reader_lab.dart';
import 'reader_recall.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  ReaderController get controller => Get.find<ReaderController>();

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const LText('একটি ছোট টপিক'),
        bottom: TabBar(
          controller: _tab,
          tabs: [
            Tab(text: tr('পাঠ')),
            Tab(text: tr('ল্যাব')),
          ],
        ),
        actions: [
          Obx(
            () => IconButton(
              tooltip: tr(controller.bookmarked.value ? 'বুকমার্ক সরাও' : 'পাঠটি রাখো'),
              onPressed: controller.toggleBookmark,
              icon: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  controller.bookmarked.value
                      ? SutroIcons.bookmarkSimpleFilled
                      : SutroIcons.bookmarkSimple,
                  key: ValueKey(controller.bookmarked.value),
                ),
              ),
            ),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          PageFrame(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [TagPill('পৃষ্ঠা ${controller.topic.page}', color: SutroTheme.lavender)],
              ),
              if (isEnglish && !controller.topic.hasEnglish)
                const Padding(padding: EdgeInsets.only(top: 12), child: LText('বইয়ের নোট বাংলায়')),
              const SizedBox(height: 20),
              LText(
                controller.topic.title,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(26),
                  border: Border(left: BorderSide(color: SutroTheme.lavender, width: 4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow('এক নজরে'),
                    const SizedBox(height: 12),
                    LText(controller.topic.overview, style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
              const SectionTitle('সহজ করে বুঝি'),
              ...controller.topic.descriptions.map(
                (text) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: SelectableText(text, style: const TextStyle(fontSize: 17, height: 1.9)),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: SutroTheme.lime,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(SutroIcons.lightbulb, size: 24, color: SutroTheme.ink),
                        SizedBox(width: 10),
                        LText(
                          'মনে রাখো',
                          style: TextStyle(
                            fontFamily: 'Heading',
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            color: SutroTheme.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SelectableText(
                      controller.topic.cue,
                      style: const TextStyle(fontSize: 16, height: 1.8, color: SutroTheme.ink),
                    ),
                  ],
                ),
              ),
              Obx(
                () => controller.formulas.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle('সূত্র, প্রতীক ও শর্ত'),
                          ...controller.formulas.map(FormulaCard.new),
                        ],
                      ),
              ),
              const SectionTitle('এবার নিজেকে যাচাই করো'),
              ReaderRecall(controller),
              const SectionTitle('তোমার এক বাক্যের নোট'),
              TextField(
                controller: controller.note,
                maxLines: 4,
                onChanged: (_) => controller.noteSaved.value = false,
                decoration: InputDecoration(
                  hintText: tr('কীভাবে মনে রাখবে? নিজের ভাষায় লিখে রাখো।'),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => OutlinedButton.icon(
                  onPressed: controller.saveNote,
                  icon: Icon(controller.noteSaved.value ? SutroIcons.check : SutroIcons.notePencil),
                  label: LText(controller.noteSaved.value ? 'নোট রাখা হয়েছে' : 'নোট রাখো'),
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: controller.openSource,
                icon: const Icon(SutroIcons.bookOpen),
                label: const LText('চিত্রসহ মূল পৃষ্ঠা দেখো'),
              ),
              const SizedBox(height: 12),
              LText(
                'সংক্ষিপ্ত রিভিশন। বিস্তারিত ব্যাখ্যা, উদাহরণ ও অনুশীলনের জন্য মূল বই দেখো।',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 30),
            ],
          ),
          ReaderLabView(controller.topic),
        ],
      ),
    );
}
