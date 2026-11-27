import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

import '../core/models.dart';
import '../domain/review_schedule.dart';

class UserRepository extends GetxService {
  late Database db;
  final revision = 0.obs;
  Future<void> init(String path) async {
    db = await openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await d.execute('CREATE TABLE bookmarks(id TEXT PRIMARY KEY,created_at INTEGER NOT NULL)');
        await d.execute(
          'CREATE TABLE notes(id TEXT PRIMARY KEY,text TEXT NOT NULL,updated_at INTEGER NOT NULL)',
        );
        await d.execute(
          'CREATE TABLE reviews(id TEXT PRIMARY KEY,step INTEGER NOT NULL,due_at INTEGER NOT NULL,updated_at INTEGER NOT NULL)',
        );
        await d.execute(
          'CREATE TABLE review_log(id INTEGER PRIMARY KEY AUTOINCREMENT,lesson_id TEXT NOT NULL,result TEXT NOT NULL,reviewed_at INTEGER NOT NULL)',
        );
      },
    );
  }

  Future<bool> bookmarked(String id) async =>
      (await db.query('bookmarks', where: 'id=?', whereArgs: [id])).isNotEmpty;
  Future<void> toggleBookmark(String id) async {
    if (await bookmarked(id)) {
      await db.delete('bookmarks', where: 'id=?', whereArgs: [id]);
    } else {
      await db.insert('bookmarks', {'id': id, 'created_at': DateTime.now().millisecondsSinceEpoch});
    }
    revision.value++;
  }

  Future<String> note(String id) async {
    final rows = await db.query('notes', where: 'id=?', whereArgs: [id]);
    return rows.isEmpty ? '' : rows.first['text'] as String;
  }

  Future<void> saveNote(String id, String text) async {
    await db.insert('notes', {
      'id': id,
      'text': text,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    revision.value++;
  }

  Future<List<String>> bookmarkIds() async => (await db.query(
    'bookmarks',
    orderBy: 'created_at DESC',
  )).map((e) => e['id'] as String).toList();
  Future<List<String>> dueIds() async => (await db.query(
    'reviews',
    where: 'due_at<=?',
    whereArgs: [DateTime.now().millisecondsSinceEpoch],
    orderBy: 'due_at',
  )).map((e) => e['id'] as String).toList();
  Future<int> todayCount() async {
    final n = DateTime.now();
    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM review_log WHERE reviewed_at>=?', [
            DateTime(n.year, n.month, n.day).millisecondsSinceEpoch,
          ]),
        ) ??
        0;
  }

  Future<void> record(String id, String result) async {
    final rows = await db.query('reviews', where: 'id=?', whereArgs: [id]);
    final now = DateTime.now();
    final decision = scheduleReview(
      result: result,
      previousStep: rows.isEmpty ? 0 : rows.first['step'] as int,
      now: now,
    );
    await db.transaction((tx) async {
      await tx.insert('reviews', {
        'id': id,
        'step': decision.step,
        'due_at': decision.due.millisecondsSinceEpoch,
        'updated_at': now.millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await tx.insert('review_log', {
        'lesson_id': id,
        'result': result,
        'reviewed_at': now.millisecondsSinceEpoch,
      });
    });
    revision.value++;
  }

  Future<void> clearPersonal() async {
    for (final t in ['bookmarks', 'notes', 'reviews', 'review_log']) {
      await db.delete(t);
    }
    revision.value++;
  }

  Future<Json> snapshot() async => {
    'schema_version': 1,
    for (final t in ['bookmarks', 'notes', 'reviews', 'review_log']) t: await db.query(t),
  };
  Future<void> restore(Json snapshot) async {
    if (snapshot['schema_version'] != 1) {
      throw const FormatException('Unsupported backup');
    }
    const columns = {
      'bookmarks': ['id', 'created_at'],
      'notes': ['id', 'text', 'updated_at'],
      'reviews': ['id', 'step', 'due_at', 'updated_at'],
      'review_log': ['id', 'lesson_id', 'result', 'reviewed_at'],
    };
    await db.transaction((tx) async {
      for (final entry in columns.entries) {
        final records = maps(snapshot[entry.key]);
        if (records.length > 10000) {
          throw const FormatException('Too many backup records');
        }
        await tx.delete(entry.key);
        for (final row in records) {
          await tx.insert(entry.key, {for (final k in entry.value) k: row[k]});
        }
      }
    });
    revision.value++;
  }
}
