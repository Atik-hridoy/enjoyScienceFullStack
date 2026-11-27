import 'dart:io';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../data/account_service.dart';
import '../../data/user_repository.dart';

class ProfileController extends GetxController {
  final busy = false.obs;
  final message = ''.obs;
  final failed = false.obs;
  final name = TextEditingController();
  AccountService get account => Get.find();
  @override
  void onInit() {
    super.onInit();
    name.text = account.user.value?['name']?.toString() ?? '';
  }

  Future<void> run(Future<void> Function() task) async {
    if (busy.value) {
      return;
    }
    busy.value = true;
    message.value = '';
    failed.value = false;
    try {
      await task();
    } catch (e) {
      failed.value = true;
      message.value = ApiClient.message(e);
    } finally {
      busy.value = false;
    }
  }

  Future<void> saveProfile() => run(() async {
    if (name.text.trim().isEmpty) {
      throw Exception('নাম দাও');
    }
    await account.updateProfile(name.text.trim(), account.settings.level.value);
    Get.back();
  });
  Future<void> backup() => run(() async {
    if (!account.signedIn) {
      Get.toNamed('/welcome');
      return;
    }
    await account.api.dio.put<dynamic>(
      'backup/',
      data: {'snapshot': await Get.find<UserRepository>().snapshot()},
    );
    message.value = 'তোমার অগ্রগতির ব্যাকআপ রাখা হয়েছে।';
  });
  Future<void> restore() => run(() async {
    final response = await account.api.dio.get<dynamic>('backup/');
    final data = Map<String, dynamic>.from(response.data as Map);
    if (data['snapshot'] == null) {
      throw Exception('এখনও কোনো ব্যাকআপ নেই');
    }
    await Get.find<UserRepository>().restore(Map<String, dynamic>.from(data['snapshot'] as Map));
    message.value = 'ব্যাকআপ থেকে অগ্রগতি ফিরেছে।';
  });
  Future<void> delete(String password) => run(() async {
    await account.deleteAccount(password);
    await Get.find<UserRepository>().clearPersonal();
    Get.offAllNamed('/welcome');
  });
  Future<void> exportLocal() => run(() async {
    final file = File('${(await getTemporaryDirectory()).path}/sutro_progress.json');
    await file.writeAsString(jsonEncode(await Get.find<UserRepository>().snapshot()));
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], subject: 'Sutro progress backup'),
    );
  });
  Future<void> importLocal() => run(() async {
    final result = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['json']);
    final path = result?.path;
    if (path == null) {
      return;
    }
    final file = File(path);
    if (await file.length() > 2 * 1024 * 1024) {
      throw const FormatException('Backup exceeds 2 MB');
    }
    await Get.find<UserRepository>().restore(decodeMap(await file.readAsString()));
    message.value = 'ফাইল থেকে অগ্রগতি ফিরেছে।';
  });
  @override
  void onClose() {
    name.dispose();
    super.onClose();
  }
}
