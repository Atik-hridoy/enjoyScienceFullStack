import '../../core/localization.dart';
import 'package:dio/dio.dart';

import 'dart:async';

// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../../data/account_service.dart';

class AuthController extends GetxController {
  AuthController(this.mode);
  final String mode;
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController(),
      code = TextEditingController();
  final busy = false.obs, hidden = true.obs;
  final error = ''.obs, seconds = 0.obs;
  Timer? timer;
  String purpose = 'verify';
  AccountService get account => Get.find();
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      email.text = args['email']?.toString() ?? '';
      purpose = args['purpose']?.toString() ?? 'verify';
    }
    if (mode == 'verify' && !(args is Map && args['wait'] == 0)) {
      _countdown();
    }
  }

  bool get resetting => mode == 'verify' && purpose == 'reset';
  String get title => switch (mode) {
    'register' => 'নতুন শুরু, নতুন আত্মবিশ্বাস।',
    'forgot' => 'পাসওয়ার্ড মনে নেই?',
    'verify' => resetting ? 'নতুন পাসওয়ার্ড দাও' : 'ইমেইলটি যাচাই করো',
    _ => 'আবার স্বাগতম।',
  };
  String get action => switch (mode) {
    'register' => 'অ্যাকাউন্ট তৈরি করো',
    'forgot' => 'যাচাই কোড পাঠাও',
    'verify' => resetting ? 'পাসওয়ার্ড বদলাও' : 'যাচাই করে এগিয়ে যাও',
    _ => 'লগইন করো',
  };
  static String? required(String? value) =>
      value == null || value.trim().isEmpty ? tr('এই তথ্যটি প্রয়োজন') : null;
  static String? emailError(String? value) =>
      value != null && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
      ? null
      : tr('সঠিক ইমেইল দাও');
  String? passwordError(String? v) =>
      (v?.length ?? 0) >= 10 || mode == 'login' && (v?.isNotEmpty ?? false)
      ? null
      : tr('অন্তত ১০ অক্ষরের পাসওয়ার্ড দাও');
  Future<void> submit() async {
    if (busy.value || form.currentState?.validate() != true) {
      return;
    }
    busy.value = true;
    error.value = '';
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final mail = email.text.trim().toLowerCase();
      if (mode == 'login') {
        await account.accept(
          await account.post('login', {'email': mail, 'password': password.text}),
        );
        Get.offAllNamed('/home');
      } else if (mode == 'register') {
        await account.post('register', {
          'email': mail,
          'password': password.text,
          'name': name.text.trim(),
          'level': account.settings.level.value,
        });
        Get.offNamed('/verify', arguments: {'email': mail, 'purpose': 'verify'});
      } else if (mode == 'forgot') {
        await account.post('request-code', {'email': mail, 'purpose': 'reset'});
        Get.toNamed('/verify', arguments: {'email': mail, 'purpose': 'reset'});
      } else if (resetting) {
        await account.post('reset-password', {
          'email': mail,
          'code': code.text,
          'password': password.text,
        });
        Get.offAllNamed('/login');
        Get.snackbar(tr('পাসওয়ার্ড বদলেছে'), tr('নতুন পাসওয়ার্ড দিয়ে লগইন করো'));
      } else {
        await account.accept(await account.post('verify', {'email': mail, 'code': code.text}));
        Get.offAllNamed('/home');
      }
    } catch (e) {
      if (mode == 'login' &&
          e is DioException &&
          e.response?.data is Map &&
          (e.response!.data as Map)['code'] == 'verification_required') {
        Get.offNamed(
          '/verify',
          arguments: {'email': email.text.trim(), 'purpose': 'verify', 'wait': 0},
        );
      } else {
        error.value = ApiClient.message(e);
      }
    } finally {
      busy.value = false;
    }
  }

  Future<void> resend() async {
    if (seconds.value > 0 || busy.value) {
      return;
    }
    busy.value = true;
    error.value = '';
    try {
      await account.post('request-code', {'email': email.text.trim(), 'purpose': purpose});
      _countdown();
    } catch (e) {
      error.value = ApiClient.message(e);
    } finally {
      busy.value = false;
    }
  }

  void _countdown() {
    timer?.cancel();
    seconds.value = 60;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds.value > 0) {
        seconds.value--;
      } else {
        t.cancel();
      }
    });
  }

  @override
  void onClose() {
    timer?.cancel();
    for (final c in [name, email, password, confirm, code]) {
      c.dispose();
    }
    super.onClose();
  }
}
