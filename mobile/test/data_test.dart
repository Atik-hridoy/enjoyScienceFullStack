import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sutro/data/content_repository.dart';
import 'package:sutro/data/user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late ContentRepository content;
  late UserRepository user;
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sutro_test_');
    content = ContentRepository();
    await content.init(dir.path);
    user = UserRepository();
    await user.init('${dir.path}/personal.sqlite');
  });
  tearDown(() async {
    await content.db.close();
    await user.db.close();
    await dir.delete(recursive: true);
  });
  test('real bundled content: books, lessons, formulas, Bengali search', () async {
    expect((await content.books()).length, 13);
    expect((await content.lessons()).length, 981);
    expect((await content.formulas()).length, 187);
    expect((await content.search('ভেক্টর')).isNotEmpty, true);
    final literal = await content.search('%');
    expect(
      literal.length,
      5,
    ); // Five real source cards contain a literal percent sign; SQL wildcards must not match everything.
    expect((await content.supplements()).length, 11);
  });
  test('personal notes and review schedule survive backup/restore', () async {
    final id = (await content.lessons()).first.id;
    await user.toggleBookmark(id);
    await user.saveNote(id, 'আমার মনে রাখার সংকেত');
    await user.record(id, 'again');
    final backup = await user.snapshot();
    await user.clearPersonal();
    expect(await user.bookmarkIds(), isEmpty);
    await user.restore(backup);
    expect(await user.bookmarked(id), true);
    expect(await user.note(id), 'আমার মনে রাখার সংকেত');
    expect(await user.todayCount(), 1);
    await user.toggleBookmark(id);
    expect(await user.bookmarked(id), false);
  });
  test('malformed restore rolls back instead of deleting existing notes', () async {
    await user.saveNote('lesson', 'keep me');
    await expectLater(
      user.restore({
        'schema_version': 1,
        'bookmarks': [],
        'notes': [
          {'unexpected': 'bad'},
        ],
      }),
      throwsA(anything),
    );
    expect(await user.note('lesson'), 'keep me');
  });

  test('failed content update rolls back book and installation metadata together', () async {
    await expectLater(
      content.importBook(
        {
          'schema_version': '3.0.0',
          'book': {'id': 'broken', 'title': 'Broken', 'level': 'SSC', 'subject': 'Physics'},
          'chapters': [],
          'lessons': [42],
        },
        [],
        installation: {'id': 'broken', 'path': 'unused', 'sha256': '0', 'version': '1'},
      ),
      throwsA(anything),
    );
    expect(await content.db.query('books', where: 'id=?', whereArgs: ['broken']), isEmpty);
    expect(await content.db.query('installed', where: 'id=?', whereArgs: ['broken']), isEmpty);
    expect((await content.books()).length, 13);
  });
}
