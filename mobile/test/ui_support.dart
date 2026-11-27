import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sutro/core/api_client.dart';
import 'package:sutro/core/settings_service.dart';
import 'package:sutro/data/account_service.dart';
import 'package:sutro/data/content_repository.dart';
import 'package:sutro/data/user_repository.dart';
import 'package:sutro/data/pack_service.dart';
import 'package:sutro/features/home/home_controller.dart';
import 'package:sutro/features/library/library_controller.dart';
import 'package:sutro/features/profile/profile_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class UiFixture {
  late Directory dir;
  late ContentRepository content;
  late UserRepository users;
  late HomeController home;
  Future<void> init() async {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({'onboarded': true, 'guest': true, 'level': 'SSC'});
    FlutterSecureStorage.setMockInitialValues({});
    Get.put(SettingsService(await SharedPreferences.getInstance()));
    final api = Get.put(ApiClient());
    Get.put(AccountService(api, Get.find()));
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('sutro_ui_');
    content = Get.put(ContentRepository());
    await content.init(dir.path);
    users = Get.put(UserRepository());
    await users.init('${dir.path}/user.sqlite');
    Get.put(PackService(api, content, dir.path));
    home = Get.put(HomeController());
    await home.load();
    Get.put(LibraryController());
    Get.put(ProfileController());
    for (final f in [
      ('Bangla', 'assets/fonts/NotoSansBengali-Regular.ttf'),
      ('Heading', 'assets/fonts/HindSiliguri-Bold.ttf'),
      ('PhosphorRegular', 'assets/fonts/Phosphor-Regular.ttf'),
      ('PhosphorFill', 'assets/fonts/Phosphor-Fill.ttf'),
      ('Manrope', 'assets/fonts/Manrope.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(f.$1)..addFont(rootBundle.load(f.$2))).load();
    }
  }

  Future<void> close() async {
    Get.reset();
    await content.db.close();
    await users.db.close();
    await dir.delete(recursive: true);
  }
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
  final dir = Directory('../design/previews');
  await dir.create(recursive: true);
  await File('${dir.path}/$name.png').writeAsBytes(bytes.buffer.asUint8List());
  image.dispose();
}
