// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sutro/app/routes.dart';
import 'package:sutro/core/theme.dart';
import 'package:sutro/features/home/main_shell.dart';
import 'package:sutro/widgets/book_card.dart';
import 'package:sutro/features/library/book_controller.dart';
import 'package:sutro/features/reader/reader_controller.dart';
import 'package:sutro/widgets/topic_tile.dart';
import 'package:sutro/features/onboarding/onboarding_controller.dart';
import 'package:sutro/features/onboarding/onboarding_page.dart';

import 'ui_support.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('real home, library, book and reader ${dark ? 'dark' : 'light'}', (tester) async {
      final fixture = UiFixture();
      await tester.runAsync(fixture.init);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: GetMaterialApp(
            debugShowCheckedModeBanner: false,
            theme: SutroTheme.build(dark ? Brightness.dark : Brightness.light),
            home: const MainShell(),
            getPages: appPages,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => capture(tester, key, dark ? 'home_dark' : 'home_light'));
      await tester.tap(find.byTooltip('বই').last);
      await tester.pumpAndSettle();
      expect(find.text('তোমার লাইব্রেরি'), findsOneWidget);
      await tester.runAsync(() => capture(tester, key, dark ? 'library_dark' : 'library_light'));
      await tester.tap(find.byType(BookCard).first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() => Get.find<BookController>().load());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => capture(tester, key, dark ? 'book_dark' : 'book_light'));
      await tester.ensureVisible(find.byType(ExpansionTile).first);
      await tester.tap(find.byType(ExpansionTile).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TopicTile).first);
      await tester.tap(find.byType(TopicTile).first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() => Get.find<ReaderController>().load());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => capture(tester, key, dark ? 'reader_dark' : 'reader_light'));
      await tester.scrollUntilVisible(
        find.text('উত্তর দেখাও'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('উত্তর দেখাও'));
      await tester.pumpAndSettle();
      expect(find.text('কতটা মনে ছিল?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(fixture.close);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }
  testWidgets('onboarding fits compact phone and large text without overflow', (tester) async {
    final fixture = UiFixture();
    await tester.runAsync(fixture.init);
    Get.put(OnboardingController());
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: SutroTheme.build(Brightness.light),
        home: const OnboardingPage(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('পরবর্তী'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('পরবর্তী'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(fixture.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('main tabs adapt to compact phone and enlarged text', (tester) async {
    final fixture = UiFixture();
    await tester.runAsync(fixture.init);
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: SutroTheme.build(Brightness.dark),
        home: const MainShell(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in ['বই', 'রিভিশন', 'প্রোফাইল']) {
      await tester.tap(find.byTooltip(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(fixture.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
