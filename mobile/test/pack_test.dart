import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutro/data/pack_worker.dart';

void main() {
  test('book archive is verified before publication and rejects checksum mismatch', () async {
    final dir = await Directory.systemTemp.createTemp('sutro_pack_test_');
    try {
      const prefix = 'Revision_Content/bookpacks/test_book/';
      final items = {
        'book.json': utf8.encode(
          jsonEncode({
            'schema_version': '3.0.0',
            'book': {'id': 'test_book'},
          }),
        ),
        'source.pdf': utf8.encode('%PDF-1.4 test'),
      };
      final manifest = {
        'schema_version': '3.0.0',
        'book_id': 'test_book',
        'files': items.entries
            .map(
              (e) => {
                'path': 'bookpacks/test_book/${e.key}',
                'bytes': e.value.length,
                'sha256': sha256.convert(e.value).toString(),
              },
            )
            .toList(),
      };
      final archive = Archive();
      for (final e in items.entries) {
        archive.addFile(ArchiveFile('$prefix${e.key}', e.value.length, e.value));
      }
      final m = utf8.encode(jsonEncode(manifest));
      archive.addFile(ArchiveFile('${prefix}pack_manifest.json', m.length, m));
      final bytes = ZipEncoder().encode(archive);
      final file = File('${dir.path}/book.zip');
      await file.writeAsBytes(bytes);
      final stage = Directory('${dir.path}/stage');
      await stage.create();
      await extractVerifiedPack(
        file.path,
        stage.path,
        'test_book',
        sha256.convert(bytes).toString(),
      );
      expect(await File('${stage.path}/source.pdf').exists(), true);
      await expectLater(
        extractVerifiedPack(file.path, stage.path, 'test_book', '0' * 64),
        throwsFormatException,
      );
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
