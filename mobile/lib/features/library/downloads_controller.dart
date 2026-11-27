import 'dart:io';
import 'dart:convert';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../data/pack_service.dart';

class DownloadsController extends GetxController {
  PackService get packs => Get.find();
  final busy = false.obs, error = ''.obs;
  Future<void> importLocal() async {
    if (busy.value) {
      return;
    }
    final chosen = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['zip']);
    final path = chosen?.path;
    if (path == null) {
      return;
    }
    busy.value = true;
    error.value = '';
    String? id;
    try {
      final input = InputFileStream(path);
      try {
        final archive = ZipDecoder().decodeStream(input);
        final entry = archive.files.where((e) => e.isFile && e.name.endsWith('/book.json')).first;
        if (entry.size > 10 * 1024 * 1024) {
          throw const FormatException('Invalid book metadata');
        }
        final data = decodeMap(utf8.decode(entry.content));
        id = (data['book'] as Map)['id'] as String;
      } finally {
        await input.close();
      }
      if (!RegExp(r'^[a-z0-9_]+$').hasMatch(id)) {
        throw const FormatException('Invalid book ID');
      }
      final hash = (await sha256.bind(File(path).openRead()).first).toString();
      packs.progress[id] = 0;
      await packs.install(File(path), id, hash, 'local');
    } catch (e) {
      error.value = ApiClient.message(e);
    } finally {
      if (id != null) {
        packs.progress.remove(id);
      }
      busy.value = false;
    }
  }
}
