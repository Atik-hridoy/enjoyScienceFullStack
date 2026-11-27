// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sutro/app/page_motion.dart';
import 'package:sutro/app/routes.dart';
import 'package:sutro/core/settings_service.dart';
import 'package:sutro/core/theme.dart';
import 'package:sutro/features/home/main_shell.dart';

Widget motionHarness({bool reduced = false, double scale = 1}) => Obx(() {
  final s = Get.find<SettingsService>();
  return GetMaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(s.language.value),
    supportedLocales: const [Locale('bn'), Locale('en')],
    // Stable GetX 4 uses compatibility Material localization types.
    // ignore: deprecated_member_use
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: SutroTheme.build(Brightness.light, language: s.language.value),
    home: const MainShell(),
    getPages: appPages,
    customTransition: PageMotion(),
    transitionDuration: const Duration(milliseconds: 320),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduced || s.reduceMotion.value,
        textScaler: TextScaler.linear(scale),
      ),
      child: child!,
    ),
  );
});
Future<void> phone(WidgetTester tester, {Size size = const Size(390, 844)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}
