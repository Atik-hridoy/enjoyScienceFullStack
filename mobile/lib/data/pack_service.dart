import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../core/api_client.dart';
import '../core/models.dart';
import 'content_repository.dart';
import 'pack_worker.dart';

class PackService extends GetxService {
  PackService(this.api, this.content, this.directory);
  final ApiClient api;
  final ContentRepository content;
  final String directory;
  final installed = <String, String>{}.obs;
  final progress = <String, double>{}.obs;
  final errors = <String, String>{}.obs;
  final tokens = <String, CancelToken>{};
  Future<void> init() async {
    for (final r in await content.db.query('installed')) {
      if (await File(p.join(r['path'] as String, 'source.pdf')).exists()) {
        installed[r['id'] as String] = r['path'] as String;
      }
    }
  }

  String? pdfPath(String id) => installed[id] == null ? null : p.join(installed[id]!, 'source.pdf');
  void cancel(String id) => tokens[id]?.cancel('Cancelled');
  Future<void> download(String id) async {
    if (progress.containsKey(id)) {
      return;
    }
    errors.remove(id);
    progress[id] = 0;
    final token = CancelToken();
    tokens[id] = token;
    final part = File(p.join(directory, '$id.download'));
    try {
      final response = await api.dio.get<dynamic>(
        'books/$id/release/',
        options: Options(extra: {'public': true}),
      );
      final release = Map<String, dynamic>.from(response.data as Map);
      final url = release['url'] as String;
      final uri = Uri.parse(url);
      if (uri.scheme != 'https' && !(kDebugMode && uri.scheme == 'http')) {
        throw const FormatException('Insecure download URL');
      }
      if (release['schema_version'] != '3.0.0') {
        throw const FormatException('Update the app to read this package.');
      }
      await api.dio.download(
        url,
        part.path,
        cancelToken: token,
        options: Options(extra: {'public': true}, receiveTimeout: const Duration(minutes: 10)),
        onReceiveProgress: (received, total) {
          progress[id] = total > 0 ? received / total * .85 : 0;
        },
      );
      if (await part.length() != release['bytes']) {
        throw const FormatException('Incomplete download');
      }
      if (token.isCancelled) {
        throw Exception('ডাউনলোড বাতিল হয়েছে');
      }
      await install(part, id, release['sha256'] as String, release['content_version'] as String);
    } catch (e) {
      errors[id] = ApiClient.message(e);
    } finally {
      if (await part.exists()) {
        await part.delete();
      }
      progress.remove(id);
      tokens.remove(id);
    }
  }

  Future<void> install(File zip, String id, String hash, String version) async {
    final stage = Directory(p.join(directory, '$id.stage'));
    final target = Directory(p.join(directory, id));
    final old = Directory(p.join(directory, '$id.old'));
    if (await stage.exists()) {
      await stage.delete(recursive: true);
    }
    await stage.create(recursive: true);
    try {
      final zp = zip.path, sp = stage.path;
      await Isolate.run(() => extractVerifiedPack(zp, sp, id, hash));
      progress[id] = .95;
      final b = decodeMap(await File(p.join(stage.path, 'book.json')).readAsString());
      final f = decodeMap(await File(p.join(stage.path, 'formula_atlas.json')).readAsString());
      if (await old.exists()) {
        await old.delete(recursive: true);
      }
      if (await target.exists()) {
        await target.rename(old.path);
      }
      await stage.rename(target.path);
      try {
        await content.importBook(
          b,
          maps(f['formulas']),
          installation: {'id': id, 'path': target.path, 'sha256': hash, 'version': version},
        );
      } catch (_) {
        await target.delete(recursive: true);
        if (await old.exists()) {
          await old.rename(target.path);
        }
        rethrow;
      }
      installed[id] = target.path;
      if (await old.exists()) {
        await old.delete(recursive: true);
      }
    } finally {
      if (await stage.exists()) {
        await stage.delete(recursive: true);
      }
    }
  }

  Future<void> remove(String id) async {
    final path = installed[id];
    if (path != null && await Directory(path).exists()) {
      await Directory(path).delete(recursive: true);
    }
    await content.db.delete('installed', where: 'id=?', whereArgs: [id]);
    installed.remove(id);
  }
}
