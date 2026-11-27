import '../../widgets/language_menu.dart';
import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';

import '../../core/settings_service.dart';
import '../../widgets/brand.dart';
import '../../widgets/primitives.dart';
import '../../widgets/student_hero.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PageFrame(
        children: [
          Row(
            children: [
              const BrandMark(size: 42),
              const SizedBox(width: 10),
              LText(brandName, style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              const LanguageMenu(),
            ],
          ),
          const SizedBox(height: 24),
          const StudentHero(height: 280),
          const SizedBox(height: 26),
          LText('শেখাটা থাকুক\nতোমার সঙ্গে।', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 12),
          const LText('বিজ্ঞান রিভিশনের নিজের একটি জায়গা।'),
          const SizedBox(height: 24),
          BusyButton(
            label: 'অ্যাকাউন্ট তৈরি করো',
            onPressed: () => Get.toNamed('/register'),
            icon: SutroIcons.arrowUpRight,
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => Get.toNamed('/login'), child: const LText('লগইন করো')),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () async {
                await Get.find<SettingsService>().prefs.setBool('guest', true);
                Get.offAllNamed('/home');
              },
              child: const LText('অ্যাকাউন্ট ছাড়াই পড়ো'),
            ),
          ),
          const SizedBox(height: 8),
          LText(
            'নোট ও রিভিশন ফোনেই থাকে। অ্যাকাউন্টে অনলাইন ব্যাকআপ রাখতে পারবে।',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}
