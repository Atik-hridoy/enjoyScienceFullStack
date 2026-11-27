import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Color-coded Postman-style HTTP logger for debug builds.
class ApiLoggerInterceptor extends Interceptor {
  static const _reset = '\x1B[0m';
  static const _bold = '\x1B[1m';
  static const _dim = '\x1B[90m';
  static const _red = '\x1B[31m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _cyan = '\x1B[36m';
  static const _magenta = '\x1B[35m';

  static const _encoder = JsonEncoder.withIndent('  ');
  static const _maxBodyChars = 4000;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['_api_log_start'] = DateTime.now().microsecondsSinceEpoch;
    final lines = <String>[
      '$_cyan$_bold┌── [API REQ] ${options.method} ${options.uri}$_reset',
      if (options.queryParameters.isNotEmpty)
        '$_cyan│ Query: $_reset${_pretty(options.queryParameters)}',
      if (options.headers.isNotEmpty)
        '$_cyan│ Headers: $_reset${_pretty(_maskHeaders(options.headers))}',
      if (options.data != null)
        '$_cyan│ Body: $_reset${_formatData(options.data)}',
      '$_cyan└────────────────────────────────────────────────────────$_reset',
    ];
    _emit(lines);
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final opts = response.requestOptions;
    final ms = _elapsedMs(opts);
    final code = response.statusCode ?? 0;
    final color = code >= 300 ? _yellow : _green;
    final lines = <String>[
      '$color$_bold┌── [API RES $code ${response.statusMessage ?? ''}] ${opts.method} ${opts.uri} ($_magenta${ms}ms$color)$_reset',
      if (response.headers.map.isNotEmpty)
        '$color│ Headers: $_reset${_pretty(response.headers.map)}',
      if (opts.responseType == ResponseType.stream || opts.responseType == ResponseType.bytes)
        '$color│ Body: $_dim[${opts.responseType.name} payload]$_reset'
      else if (response.data != null)
        '$color│ Body: $_reset${_formatData(response.data)}',
      '$color└────────────────────────────────────────────────────────$_reset',
    ];
    _emit(lines);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final opts = err.requestOptions;
    final ms = _elapsedMs(opts);
    final code = err.response?.statusCode;
    final statusText = code != null ? '$code ${err.response?.statusMessage ?? ''}' : err.type.name;
    final lines = <String>[
      '$_red$_bold┌── [API ERR $statusText] ${opts.method} ${opts.uri} ($_magenta${ms}ms$_red)$_reset',
      '$_red│ Message: $_reset${err.message ?? err.error ?? 'Unknown error'}',
      if (err.response?.headers.map.isNotEmpty ?? false)
        '$_red│ Headers: $_reset${_pretty(err.response!.headers.map)}',
      if (err.response?.data != null)
        '$_red│ Body: $_reset${_formatData(err.response!.data)}',
      '$_red└────────────────────────────────────────────────────────$_reset',
    ];
    _emit(lines);
    handler.next(err);
  }

  int _elapsedMs(RequestOptions options) {
    final start = options.extra['_api_log_start'] as int?;
    if (start == null) return 0;
    return ((DateTime.now().microsecondsSinceEpoch - start) / 1000).round();
  }

  Map<String, dynamic> _maskHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (key.toLowerCase() == 'authorization' && value is String && value.length > 24) {
        return MapEntry(key, '${value.substring(0, 16)}...${value.substring(value.length - 6)}');
      }
      return MapEntry(key, value);
    });
  }

  String _formatData(dynamic data) {
    if (data is FormData) {
      return _pretty({
        'fields': {for (final f in data.fields) f.key: f.value},
        'files': [for (final f in data.files) '${f.key}: ${f.value.filename}'],
      });
    }
    if (data is List<int>) {
      return '<binary ${data.length} bytes>';
    }
    return _pretty(data);
  }

  String _pretty(dynamic value) {
    String text;
    try {
      if (value is String) {
        final trimmed = value.trim();
        if (_looksLikeHtml(trimmed)) {
          text = _encoder.convert({
            'format': 'text/html',
            'title': ?_htmlTitle(trimmed),
            'note': 'HTML body omitted (${value.length} chars)',
          });
        } else if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
          text = _encoder.convert(jsonDecode(trimmed));
        } else {
          text = value;
        }
      } else {
        text = _encoder.convert(value);
      }
    } catch (_) {
      text = value.toString();
    }
    if (text.length > _maxBodyChars) {
      return '${text.substring(0, _maxBodyChars)}\n... [truncated ${text.length - _maxBodyChars} chars]';
    }
    return text;
  }

  bool _looksLikeHtml(String s) {
    final lower = s.length > 200 ? s.substring(0, 200).toLowerCase() : s.toLowerCase();
    return lower.startsWith('<!doctype html') || lower.startsWith('<html');
  }

  String? _htmlTitle(String html) {
    final m = RegExp(r'<title[^>]*>(.*?)</title>', caseSensitive: false, dotAll: true).firstMatch(html);
    final t = m?.group(1)?.replaceAll(RegExp(r'\s+'), ' ').trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  void _emit(List<String> lines) {
    for (final line in lines) {
      debugPrint(line);
    }
  }
}
