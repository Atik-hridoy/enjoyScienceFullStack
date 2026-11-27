// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/settings_service.dart';
import 'localized_text.dart';

class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key});
  @override
  Widget build(BuildContext context) => TextButton(
    key: const Key('language-switch'),
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LText('ইন্টারফেসের ভাষা', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              for (final language in [('bn', 'বাংলা', 'Bangla'), ('en', 'English', 'ইংরেজি')])
                ListTile(
                  key: Key('choose-${language.$1}'),
                  title: Text(language.$2),
                  subtitle: Text(language.$3),
                  trailing: Get.find<SettingsService>().language.value == language.$1
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () async {
                    await Get.find<SettingsService>().setLanguage(language.$1);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              const SizedBox(height: 12),
              const LText('অ্যাপের ভাষা বদলাবে। বইয়ের নোট মূল ভাষাতেই থাকবে।'),
            ],
          ),
        ),
      ),
    ),
    child: Text(
      isEnglish ? 'EN / বাংলা' : 'বাংলা / EN',
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}
