// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sutro/core/theme.dart';
import 'package:sutro/app/routes.dart';
import 'package:sutro/features/library/library_page.dart';
import 'package:sutro/features/library/formulas_controller.dart';
import 'package:sutro/features/library/formulas_page.dart';
import 'package:sutro/features/library/downloads_controller.dart';
import 'package:sutro/features/library/downloads_page.dart';
import 'package:sutro/features/revision/revision_page.dart';
import 'package:sutro/features/onboarding/onboarding_controller.dart';
import 'package:sutro/features/onboarding/onboarding_page.dart';
import 'package:sutro/features/auth/auth_controller.dart';
import 'package:sutro/features/auth/auth_page.dart';
import 'package:sutro/features/auth/welcome_page.dart';
import 'package:sutro/features/profile/profile_page.dart';

import 'ui_support.dart';

void main() {
  testWidgets('render onboarding, email auth and preferences with real fonts', (tester) async {
    final fixture = UiFixture();
    await tester.runAsync(fixture.init);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final key = GlobalKey();
    Future<void> show(Widget page, String name) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: GetMaterialApp(
            debugShowCheckedModeBanner: false,
            theme: SutroTheme.build(Brightness.light),
            home: page,
            getPages: appPages,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => capture(tester, key, name));
    }

    await show(const WelcomePage(), 'welcome');
    Get.put(OnboardingController());
    await show(const OnboardingPage(), 'onboarding_1');
    Get.find<OnboardingController>().pager.jumpToPage(1);
    await tester.pumpAndSettle();
    await tester.runAsync(() => capture(tester, key, 'onboarding_2'));
    Get.find<OnboardingController>().pager.jumpToPage(2);
    await tester.pumpAndSettle();
    await tester.runAsync(() => capture(tester, key, 'onboarding_3'));
    Get.put(AuthController('login'), tag: 'login');
    await show(const AuthPage('login'), 'login');
    Get.put(AuthController('register'), tag: 'register');
    await show(const AuthPage('register'), 'register');
    await show(const ProfilePage(), 'profile');
    Get.put(FormulasController());
    await tester.runAsync(() => Get.find<FormulasController>().load());
    await show(const FormulasPage(), 'formulas');
    Get.put(DownloadsController());
    await show(const DownloadsPage(), 'downloads');
    await fixture.home.settings.setLevel('HSC');
    await show(const Scaffold(body: SafeArea(child: LibraryPage())), 'library_hsc');
    expect(find.text('পদার্থবিজ্ঞান ১ম'), findsOneWidget);
    await fixture.home.settings.setLevel('SSC');
    await show(const RevisionPage(), 'revision');
    await tester.runAsync(fixture.home.startRevision);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => capture(tester, key, 'session_question'));
    await tester.tap(find.text('উত্তর দেখাও'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => capture(tester, key, 'session_answer'));
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(fixture.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
