// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends GetxService {
  SettingsService(this.prefs) {
    language.value = prefs.getString('language') == 'en' ? 'en' : 'bn';
    Get.locale = Locale(language.value);
    reduceMotion.value = prefs.getBool('reduceMotion') ?? false;
    readingId.value = prefs.getString('readingId') ?? '';
    level.value = prefs.getString('level') ?? 'SSC';
    goal.value = prefs.getInt('goal') ?? 5;
    theme.value = ThemeMode.values[prefs.getInt('theme') ?? 0];
  }
  final SharedPreferences prefs;
  final language = 'bn'.obs;
  final reduceMotion = false.obs;
  final readingId = ''.obs;
  final level = 'SSC'.obs;
  final goal = 5.obs;
  final theme = ThemeMode.system.obs;
  Future<void> setLanguage(String value) async {
    if (value != 'bn' && value != 'en') return;
    Get.locale = Locale(value);
    language.value = value;
    await prefs.setString('language', value);
  }

  Future<void> setReduceMotion(bool value) async {
    reduceMotion.value = value;
    await prefs.setBool('reduceMotion', value);
  }

  Future<void> rememberTopic(String id) async {
    readingId.value = id;
    await prefs.setString('readingId', id);
  }

  bool get onboarded => prefs.getBool('onboarded') ?? false;
  Future<void> finishOnboarding() async => prefs.setBool('onboarded', true);
  Future<void> setLevel(String value) async {
    level.value = value;
    await prefs.setString('level', value);
  }

  Future<void> setGoal(int value) async {
    goal.value = value;
    await prefs.setInt('goal', value);
  }

  Future<void> setTheme(ThemeMode value) async {
    theme.value = value;
    await prefs.setInt('theme', value.index);
  }
}
