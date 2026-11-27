import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_logger.dart';

class ApiClient {
  ApiClient({String? baseUrl, FlutterSecureStorage? storage})
    : storage = storage ?? const FlutterSecureStorage(),
      dio = Dio(
        BaseOptions(
          baseUrl: baseUrl ?? _defaultBaseUrl(),
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    if (!kDebugMode &&
        dio.options.baseUrl.isNotEmpty &&
        !dio.options.baseUrl.startsWith('https://')) {
      throw StateError('Release API_BASE_URL must use HTTPS.');
    }
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (dio.options.baseUrl.isEmpty && !options.path.startsWith('https://')) {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'সংযোগটি এখন পাওয়া যাচ্ছে না। অফলাইন রিভিশন চালিয়ে যেতে পারবে।',
              ),
            );
          }
          final token = await this.storage.read(key: 'access');
          if (token != null && options.extra['public'] != true) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          if (error.response?.statusCode != 401 ||
              request.extra['retried'] == true ||
              request.extra['public'] == true) {
            return handler.next(error);
          }
          try {
            _refreshing ??= _refresh();
            final token = await _refreshing;
            request.extra['retried'] = true;
            request.headers['Authorization'] = 'Bearer $token';
            handler.resolve(await dio.fetch<dynamic>(request));
          } catch (_) {
            handler.next(error);
          } finally {
            _refreshing = null;
          }
        },
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(ApiLoggerInterceptor());
      final url = dio.options.baseUrl.isEmpty ? '<EMPTY - offline mode>' : dio.options.baseUrl;
      debugPrint('\x1B[35m[API LOGGER] Ready | baseUrl: $url\x1B[0m');
    }
  }
  final Dio dio;
  final FlutterSecureStorage storage;
  Future<String>? _refreshing;

  static String _defaultBaseUrl() {
    const envUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (envUrl.isNotEmpty) return envUrl;
    if (kDebugMode && !Platform.environment.containsKey('FLUTTER_TEST')) {
      return 'http://192.168.1.6:8000/api/v1/';
    }
    return '';
  }
  Future<String> _refresh() async {
    final token = await storage.read(key: 'refresh');
    if (token == null) {
      throw StateError('Sign in again.');
    }
    final refreshDio = Dio(dio.options);
    if (kDebugMode) {
      refreshDio.interceptors.add(ApiLoggerInterceptor());
    }
    final response = await refreshDio.post<dynamic>('auth/refresh/', data: {'refresh': token});
    final data = Map<String, dynamic>.from(response.data as Map);
    await saveTokens(data);
    return data['access'] as String;
  }

  Future<void> saveTokens(Map<String, dynamic> data) async {
    await storage.write(key: 'access', value: data['access'] as String);
    if (data['refresh'] != null) {
      await storage.write(key: 'refresh', value: data['refresh'] as String);
    }
  }

  Future<void> clearTokens() async {
    await storage.delete(key: 'access');
    await storage.delete(key: 'refresh');
  }

  static String message(Object error) {
    if (error is DioException) {
      if (error.error is String) {
        return error.error.toString();
      }
      final body = error.response?.data;
      if (body is Map && body['message'] != null) {
        return body['message'].toString();
      }
      return 'সংযোগ পাওয়া যাচ্ছে না। ইন্টারনেট ও সার্ভার পরীক্ষা করে আবার চেষ্টা করো।';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
