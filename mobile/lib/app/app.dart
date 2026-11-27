// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'page_motion.dart';

import '../core/settings_service.dart';
import '../core/theme.dart';
import 'bindings.dart';
import 'routes.dart';

class SutroApp extends StatelessWidget {
  const SutroApp({super.key});
  @override
  Widget build(BuildContext context) => Obx(
    () => GetMaterialApp(
      title: 'সূত্র · Sutro',
      debugShowCheckedModeBanner: false,
      theme: SutroTheme.build(
        Brightness.light,
        language: Get.find<SettingsService>().language.value,
      ),
      darkTheme: SutroTheme.build(
        Brightness.dark,
        language: Get.find<SettingsService>().language.value,
      ),
      locale: Locale(Get.find<SettingsService>().language.value),
      supportedLocales: const [Locale('bn'), Locale('en')],
      // Compatibility localization types used by stable GetX 4.
      // ignore: deprecated_member_use
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              MediaQuery.disableAnimationsOf(context) ||
              Get.find<SettingsService>().reduceMotion.value,
        ),
        child: child!,
      ),
      themeMode: Get.find<SettingsService>().theme.value,
      initialRoute: '/splash',
      initialBinding: RootBindings(),
      getPages: appPages,
      defaultTransition: Transition.native,
      customTransition: PageMotion(),
      transitionDuration: const Duration(milliseconds: 320),
    ),
  );
}
