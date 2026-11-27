import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sutro/core/localization.dart';
import 'package:sutro/core/settings_service.dart';
import 'package:sutro/features/auth/auth_controller.dart';
import 'package:sutro/features/library/library_controller.dart';
import 'package:sutro/features/library/library_page.dart';
import 'package:sutro/features/library/book_controller.dart';
import 'package:sutro/widgets/book_card.dart';
import 'ui_support.dart';
import 'motion_support.dart';

void main() {
  testWidgets('language persists and animated tabs retain reading position', (tester) async {
    final f = UiFixture();
    await tester.runAsync(f.init);
    await phone(tester);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: motionHarness()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choose-en')));
    await tester.pumpAndSettle();
    expect(find.text('Your study today'), findsOneWidget);
    expect(f.home.settings.prefs.getString('language'), 'en');
    expect(SettingsService(f.home.settings.prefs).language.value, 'en');
    expect(AuthController.required(''), 'This field is required');
    await tester.runAsync(() => capture(tester, key, 'home_en'));
    await tester.tap(find.byTooltip('Library').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final partial = tester
        .widget<Transform>(find.byKey(const ValueKey('tab-enter-1')))
        .transform
        .getTranslation()
        .x;
    expect(partial, greaterThan(0));
    expect(partial, lessThan(22));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Transform>(find.byKey(const ValueKey('tab-enter-1')))
          .transform
          .getTranslation()
          .x,
      0,
    );
    await tester.runAsync(() => capture(tester, key, 'library_en'));
    final scroll = find
        .descendant(of: find.byType(LibraryPage), matching: find.byType(Scrollable))
        .first;
    await tester.drag(scroll, const Offset(0, -420));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(scroll).position.pixels;
    await tester.tap(find.byTooltip('Profile').last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => capture(tester, key, 'profile_en'));
    await tester.tap(find.byTooltip('Library').last);
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(scroll).position.pixels, closeTo(position, .1));
    tester.state<ScrollableState>(scroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BookCard).first);
    await tester.pump(const Duration(milliseconds: 330));
    await tester.runAsync(() => Get.find<BookController>().load());
    await tester.pumpAndSettle();
    expect(find.text('Physical quantities & measurement'), findsOneWidget);
    expect(find.text('Book notes are in Bangla'), findsOneWidget);
    await tester.runAsync(() => capture(tester, key, 'book_en'));
    final chapters = await tester.runAsync(() => f.content.db.query('chapters'));
    for (final row in chapters!) {
      final title = (jsonDecode(row['json'] as String) as Map)['title'] as String;
      expect(RegExp('[\u0980-\u09ff]').hasMatch(tr(title)), isFalse, reason: title);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(f.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  testWidgets('English keywords search Bangla lessons and reduced motion skips movement', (
    tester,
  ) async {
    final f = UiFixture();
    await tester.runAsync(f.init);
    await phone(tester, size: const Size(360, 720));
    await tester.runAsync(() => f.home.settings.setLanguage('en'));
    await tester.runAsync(() => f.home.settings.setReduceMotion(true));
    await tester.pumpWidget(motionHarness(reduced: true, scale: 1.8));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Library').last);
    await tester.pump();
    expect(
      tester
          .widget<Transform>(find.byKey(const ValueKey('tab-enter-1')))
          .transform
          .getTranslation()
          .x,
      0,
    );
    final library = Get.find<LibraryController>();
    library.query.value = 'cell';
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(library.search);
    await tester.pumpAndSettle();
    expect(library.results, isNotEmpty);
    expect(library.results.any((t) => t.title.contains('কোষ')), isTrue);
    await tester.tap(find.byTooltip('Profile').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(f.home.settings.prefs.getBool('reduceMotion'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(f.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  testWidgets('English auth labels and errors use the selected language', (tester) async {
    final f = UiFixture();
    await tester.runAsync(f.init);
    await phone(tester);
    await tester.runAsync(() => f.home.settings.setLanguage('en'));
    await tester.pumpWidget(motionHarness());
    await tester.pumpAndSettle();
    Get.toNamed('/login');
    await tester.pumpAndSettle();
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(f.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
