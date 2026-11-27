import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../core/models.dart';
import '../domain/pack_policy.dart';

Future<void> extractVerifiedPack(
  String zipPath,
  String stagePath,
  String bookId,
  String expectedHash,
) async {
  final actual = (await sha256.bind(File(zipPath).openRead()).first).toString();
  if (actual != expectedHash) {
    throw const FormatException('Package checksum mismatch');
  }
  final input = InputFileStream(zipPath);
  try {
    final archive = ZipDecoder().decodeStream(input);
    if (archive.files.fold<int>(0, (n, f) => n + f.size) > 512 * 1024 * 1024 ||
        archive.length > 5000) {
      throw const FormatException('Package exceeds size limit');
    }
    final names = <String>{};
    for (final file in archive) {
      if (file.isSymbolicLink || file.isHardLink) {
        throw const FormatException('Package links are unsupported');
      }
      if (!file.isFile) {
        continue;
      }
      final relative = safePackPath(file.name, bookId);
      if (!names.add(relative)) {
        throw const FormatException('Duplicate package entry');
      }
      final dest = File(p.join(stagePath, relative));
      await dest.parent.create(recursive: true);
      final output = OutputFileStream(dest.path);
      try {
        file.writeContent(output);
      } finally {
        await output.close();
      }
    }
    final manifest = decodeMap(await File(p.join(stagePath, 'pack_manifest.json')).readAsString());
    if (manifest['book_id'] != bookId || manifest['schema_version'] != '3.0.0') {
      throw const FormatException('Package identity mismatch');
    }
    final expectedNames = <String>{'pack_manifest.json'};
    for (final entry in maps(manifest['files'])) {
      final relative = safePackPath('Revision_Content/${entry['path']}', bookId);
      expectedNames.add(relative);
      final file = File(p.join(stagePath, relative));
      if (!await file.exists() ||
          await file.length() != entry['bytes'] ||
          (await sha256.bind(file.openRead()).first).toString() != entry['sha256']) {
        throw const FormatException('Book file checksum mismatch');
      }
    }
    if (names.length != expectedNames.length || !names.containsAll(expectedNames)) {
      throw const FormatException('Unexpected package files');
    }
    final book = decodeMap(await File(p.join(stagePath, 'book.json')).readAsString());
    if (book['schema_version'] != '3.0.0' || (book['book'] as Map)['id'] != bookId) {
      throw const FormatException('Unsupported book data');
    }
  } finally {
    await input.close();
  }
}
