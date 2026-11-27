// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';
import '../../data/account_service.dart';
import '../../widgets/book_card.dart';
import '../../widgets/design_bits.dart';
import '../../widgets/language_menu.dart';
import '../../widgets/localized_text.dart';
import '../../widgets/primitives.dart';
import '../../widgets/topic_tile.dart';
import 'home_controller.dart';
import 'today_cards.dart';

class TodayPage extends GetView<HomeController> {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    bottomPadding: 150,
    children: [
      Row(
        children: [
          Expanded(
            child: Obx(
              () => LText(
                'হ্যালো, ${Get.find<AccountService>().user.value?['name'] ?? 'বন্ধু'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ),
          const LanguageMenu(),
          RoundAction(
            icon: SutroIcons.magnifyingGlass,
            label: 'টপিক খুঁজো',
            onTap: () => controller.tab.value = 1,
          ),
        ],
      ),
      const SizedBox(height: 22),
      LText('আজকের পড়া', style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 22),
      RevisionHero(controller),
      const SizedBox(height: 10),
      const QuickActions(),
      Obx(
        () => controller.resume.value == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('ফিরে পড়ো'),
                  SurfaceCard(
                    child: TopicTile(controller.resume.value!, subtitle: tr('শেষ পড়েছিলে')),
                  ),
                ],
              ),
      ),
      SectionTitle('তোমার বইগুলো', action: 'সব বই', onAction: () => controller.tab.value = 1),
      Obx(
        () => controller.loading.value
            ? const LinearProgressIndicator()
            : controller.error.isNotEmpty
            ? InlineMessage(controller.error.value)
            : BookDeck(
                orderedBooks(
                  controller.books.where((b) => b.level == controller.settings.level.value),
                ).take(3).toList(),
              ),
      ),
      const SectionTitle('ফিরে দেখার সময়'),
      Obx(
        () => controller.due.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LText('পাঠ পড়ে নিজেকে যাচাই করো। আবার দেখার সময় হলে সেটি এখানে আসবে।'),
              )
            : Column(children: controller.due.take(3).map(TopicTile.new).toList()),
      ),
    ],
  );
}
