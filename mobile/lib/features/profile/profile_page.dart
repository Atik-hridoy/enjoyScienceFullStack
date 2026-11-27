import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/settings_service.dart';
import '../../widgets/brand.dart';

import '../../core/icons.dart';

import '../../widgets/primitives.dart';
import 'profile_controller.dart';
part 'profile_preferences.dart';
part 'profile_dialogs.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsService>();
    return PageFrame(
      bottomPadding: 150,
      children: [
        const SizedBox(height: 12),
        LText(
          'তোমার জায়গা',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 24),
        Obx(
          () => SurfaceCard(
            child: Row(
              children: [
                const BrandMark(size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LText(
                        controller.account.user.value?['name']?.toString() ?? 'শিক্ষার্থী',
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      LText(
                        controller.account.user.value?['email']?.toString() ??
                            'অ্যাকাউন্ট ছাড়াই পড়ছ',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: tr('প্রোফাইল'),
                  onPressed: () =>
                      Get.toNamed(controller.account.signedIn ? '/edit-profile' : '/welcome'),
                  icon: const Icon(SutroIcons.arrowUpRight),
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('পড়ার পছন্দ'),
        _PreferencesCard(settings),
        const SectionTitle('বই ও অগ্রগতি'),
        SurfaceCard(
          padding: 4,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(SutroIcons.downloadSimple),
                title: const LText('ডাউনলোড করা বই'),
                trailing: const Icon(SutroIcons.arrowUpRight),
                onTap: () => Get.toNamed('/downloads'),
              ),
              ListTile(
                leading: const Icon(SutroIcons.bookmarkSimple),
                title: const LText('রাখা পাঠ'),
                trailing: const Icon(SutroIcons.arrowUpRight),
                onTap: () => Get.toNamed('/saved'),
              ),
              ListTile(
                leading: const Icon(SutroIcons.export),
                title: const LText('ফাইলে ব্যাকআপ রাখো'),
                onTap: controller.exportLocal,
              ),
              ListTile(
                leading: const Icon(SutroIcons.arrowCounterClockwise),
                title: const LText('ফাইল থেকে ফিরিয়ে আনো'),
                onTap: () => _confirm(
                  context,
                  'ব্যাকআপ ফিরিয়ে আনবে?',
                  'ফোনের বর্তমান নোট ও রিভিশন অগ্রগতির জায়গায় ফাইলের ডেটা বসবে।',
                  controller.importLocal,
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('অ্যাকাউন্ট ও ব্যাকআপ'),
        Obx(
          () => controller.account.signedIn
              ? SurfaceCard(
                  padding: 4,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(SutroIcons.cloudArrowUp),
                        title: const LText('অনলাইনে ব্যাকআপ রাখো'),
                        onTap: controller.busy.value ? null : controller.backup,
                      ),
                      ListTile(
                        leading: const Icon(SutroIcons.cloudArrowDown),
                        title: const LText('অনলাইন ব্যাকআপ ফিরিয়ে আনো'),
                        onTap: () => _confirm(
                          context,
                          'অনলাইন ব্যাকআপ ফিরবে?',
                          'বর্তমান ব্যক্তিগত নোট ও অগ্রগতির জায়গায় অনলাইন কপি বসবে।',
                          controller.restore,
                        ),
                      ),
                      ListTile(
                        leading: const Icon(SutroIcons.signOut),
                        title: const LText('লগআউট'),
                        onTap: () => _confirm(
                          context,
                          'লগআউট করবে?',
                          'ডাউনলোড করা বই ও স্থানীয় পড়ার অগ্রগতি ফোনে থাকবে।',
                          controller.account.logout,
                        ),
                      ),
                      ListTile(
                        leading: const Icon(SutroIcons.trash),
                        title: const LText('অ্যাকাউন্ট মুছে দাও'),
                        onTap: () => _delete(context),
                      ),
                    ],
                  ),
                )
              : EmptyPanel(
                  title: 'তোমার অগ্রগতি সঙ্গে রাখো',
                  body: 'অ্যাকাউন্ট থাকলে নিজের অগ্রগতির অনলাইন ব্যাকআপ রাখতে পারবে।',
                  action: OutlinedButton(
                    onPressed: () => Get.toNamed('/welcome'),
                    child: const LText('লগইন করো'),
                  ),
                ),
        ),
        Obx(
          () => Column(
            children: [
              if (controller.busy.value) const LinearProgressIndicator(),
              InlineMessage(controller.message.value, isError: controller.failed.value),
            ],
          ),
        ),
        const SizedBox(height: 28),
        LText(
          'সূত্র ১.২\nনোটগুলো সংক্ষিপ্ত রিভিশন। বিস্তারিত শেখার জন্য মূল বই ব্যবহার করো।',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
