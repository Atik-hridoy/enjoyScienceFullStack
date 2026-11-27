import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../core/api_client.dart';
import '../core/models.dart';
import '../core/settings_service.dart';

class AccountService extends GetxService {
  AccountService(this.api, this.settings);
  final ApiClient api;
  final SettingsService settings;
  final user = Rxn<Json>();
  bool get signedIn => user.value != null;
  Future<void> init() async {
    final saved = settings.prefs.getString('profile');
    if (saved != null && await api.storage.read(key: 'refresh') != null) {
      user.value = decodeMap(saved);
    }
  }

  Future<Json> post(String path, Json data) async {
    final r = await api.dio.post<dynamic>(
      'auth/$path/',
      data: data,
      options: Options(extra: {'public': true}),
    );
    return Map<String, dynamic>.from(r.data as Map);
  }

  Future<void> accept(Json session) async {
    await api.saveTokens(session);
    await cache(Map<String, dynamic>.from(session['user'] as Map));
  }

  Future<void> cache(Json profile) async {
    user.value = profile;
    await settings.prefs.setString('profile', jsonEncode(profile));
  }

  Future<void> updateProfile(String name, String level) async {
    final r = await api.dio.patch<dynamic>('auth/me/', data: {'name': name, 'level': level});
    await cache(Map<String, dynamic>.from(r.data as Map));
    await settings.setLevel(level);
  }

  Future<void> logout() async {
    final token = await api.storage.read(key: 'refresh');
    try {
      if (token != null) {
        await api.dio.post<dynamic>('auth/logout/', data: {'refresh': token});
      }
    } catch (_) {
      /* Local logout remains available offline. */
    }
    await api.clearTokens();
    user.value = null;
    await settings.prefs.remove('profile');
  }

  Future<void> deleteAccount(String password) async {
    await api.dio.delete<dynamic>('auth/me/', data: {'password': password});
    await logout();
  }
}
