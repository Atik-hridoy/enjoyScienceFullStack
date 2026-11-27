import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sutro/core/api_client.dart';
import 'package:sutro/core/settings_service.dart';
import 'package:sutro/core/theme.dart';
import 'package:sutro/data/account_service.dart';
import 'package:sutro/features/auth/auth_controller.dart';
import 'package:sutro/features/auth/auth_page.dart';

class FakeAuthTransport implements HttpClientAdapter {
  final requests = <String>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    requests.add(options.path);
    final data = options.data as Map;
    if (options.path.contains('register')) {
      return ResponseBody.fromString(
        jsonEncode({'email': data['email']}),
        201,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'access': 'test-access',
        'refresh': 'test-refresh',
        'user': {
          'id': 1,
          'name': 'Student',
          'email': data['email'],
          'level': 'SSC',
          'email_verified': true,
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('registration, code verification, authenticated navigation is a one-way door', (
    tester,
  ) async {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    late FakeAuthTransport transport;
    await tester.runAsync(() async {
      final settings = Get.put(SettingsService(await SharedPreferences.getInstance()));
      final api = Get.put(ApiClient(baseUrl: "https://sutro.test/api/v1/"));
      transport = FakeAuthTransport();
      api.dio.httpClientAdapter = transport;
      Get.put(AccountService(api, settings));
    });
    await tester.pumpWidget(
      GetMaterialApp(
        theme: SutroTheme.build(Brightness.light),
        initialRoute: '/register',
        getPages: [
          for (final mode in ['register', 'verify'])
            GetPage(
              name: '/$mode',
              page: () => AuthPage(mode),
              binding: BindingsBuilder(() => Get.lazyPut(() => AuthController(mode), tag: mode)),
            ),
          GetPage(
            name: '/home',
            page: () => const Scaffold(body: Text('APP_HOME')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final register = Get.find<AuthController>(tag: 'register');
    register.name.text = 'Student';
    register.email.text = 'student@example.com';
    register.password.text = 'Strong-password-72!';
    register.confirm.text = register.password.text;
    await tester.ensureVisible(find.text('অ্যাকাউন্ট তৈরি করো'));
    await tester.tap(find.text('অ্যাকাউন্ট তৈরি করো'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, '/verify');
    final verify = Get.find<AuthController>(tag: 'verify');
    expect(verify.mode, 'verify');
    verify.code.text = '123456';
    await tester.ensureVisible(find.text('যাচাই করে এগিয়ে যাও'));
    await tester.tap(find.text('যাচাই করে এগিয়ে যাও'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pumpAndSettle();
    expect(find.text('APP_HOME'), findsOneWidget);
    expect(Get.find<AccountService>().signedIn, true);
    expect(transport.requests, ['auth/register/', 'auth/verify/']);
    expect(Get.key.currentState!.canPop(), false);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    Get.reset();
  });
}
