import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/api_client.dart';
import '../core/models.dart';

class ContentRepository {
  late Database db;
  Future<void> init(String directory) async {
    final path = p.join(directory, 'content_v3.sqlite');
    if (!await File(path).exists()) {
      final bytes = await rootBundle.load('assets/data/revision.sqlite');
      await File('$path.part').writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      await File('$path.part').rename(path);
    }
    db = await openDatabase(path);
    await db.execute(
      'CREATE TABLE IF NOT EXISTS installed(id TEXT PRIMARY KEY,path TEXT NOT NULL,sha256 TEXT NOT NULL,version TEXT NOT NULL)',
    );
  }

  Future<List<Book>> books() async => (await db.query(
    'books',
    orderBy: 'level,subject,paper',
  )).map((e) => Book(decodeMap(e['json'] as String))).toList();
  Future<List<Json>> chapters(String bid) async => (await db.query(
    'chapters',
    where: 'book_id=?',
    whereArgs: [bid],
    orderBy: 'rowid',
  )).map((e) => decodeMap(e['json'] as String)).toList();
  Future<List<Topic>> lessons({String? bookId, String? chapterId}) async {
    final clauses = <String>[];
    final args = <Object>[];
    if (bookId != null) {
      clauses.add('book_id=?');
      args.add(bookId);
    }
    if (chapterId != null) {
      clauses.add('chapter_id=?');
      args.add(chapterId);
    }
    final rows = await db.query(
      'lessons',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args,
      orderBy: 'rowid',
    );
    return rows.map(_topic).toList();
  }

  Topic _topic(Json row) =>
      Topic(decodeMap(row['json'] as String), bookId: row['book_id'] as String);
  Future<Topic?> topic(String id) async {
    final rows = await db.query('lessons', where: 'id=?', whereArgs: [id], limit: 1);
    if (rows.isNotEmpty) {
      return _topic(rows.first);
    }
    final extra = await db.query('supplements', where: 'id=?', whereArgs: [id]);
    return extra.isEmpty ? null : Topic(decodeMap(extra.first['json'] as String));
  }

  Future<List<Topic>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      return [];
    }
    final pattern = '%${_escape(q)}%';
    final rows = await db.rawQuery(
      "SELECT l.* FROM lessons l JOIN search_index s ON s.id=l.id AND s.kind='lesson' WHERE l.title LIKE ? ESCAPE '!' OR l.overview LIKE ? ESCAPE '!' OR s.body LIKE ? ESCAPE '!' LIMIT 80",
      [pattern, pattern, pattern],
    );
    return rows.map(_topic).toList();
  }

  String _escape(String s) => s.replaceAll('!', '!!').replaceAll('%', '!%').replaceAll('_', '!_');
  Future<List<Json>> formulas([List<String>? ids]) async {
    if (ids != null && ids.isEmpty) {
      return [];
    }
    final rows = await db.query(
      'formulas',
      where: ids == null ? null : 'id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: ids,
    );
    return rows.map((e) => decodeMap(e['json'] as String)).toList();
  }

  Future<List<Topic>> supplements() async =>
      (await db.query('supplements')).map((e) => Topic(decodeMap(e['json'] as String))).toList();
  Future<void> importBook(Json b, List<Json> formulas, {Json? installation}) async {
    if (b['schema_version'] != '3.0.0') {
      throw const FormatException('Unsupported book schema');
    }
    final bk = Map<String, dynamic>.from(b['book'] as Map);
    bk.remove('drive_url');
    bk.remove('drive_file_id');
    final bid = bk['id'] as String;
    await db.transaction((tx) async {
      await tx.insert('books', {
        'id': bid,
        'title': bk['title'],
        'level': bk['level'],
        'subject': bk['subject'],
        'paper': bk['paper'],
        'json': jsonEncode(bk),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      for (final c in maps(b['chapters'])) {
        await tx.insert('chapters', {
          'id': c['chapter_id'],
          'book_id': bid,
          'title': c['title'],
          'json': jsonEncode(c),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await tx.delete('lessons', where: 'book_id=?', whereArgs: [bid]);
      for (final e in maps(b['lessons'])) {
        await tx.insert('lessons', {
          'id': e['lesson_id'],
          'book_id': bid,
          'chapter_id': e['chapter_id'],
          'title': e['title'],
          'overview': e['overview'],
          'json': jsonEncode(e),
        });
      }
      for (final g in maps(b['chapter_guides'])) {
        await tx.insert('chapter_guides', {
          'id': g['guide_id'],
          'chapter_id': g['chapter_id'],
          'json': jsonEncode(g),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final f in formulas) {
        await tx.insert('formulas', {
          'id': f['formula_id'],
          'title': f['title'],
          'json': jsonEncode(f),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await tx.delete('search_index', where: 'book_id=?', whereArgs: [bid]);
      for (final e in maps(b['lessons'])) {
        await tx.insert('search_index', {
          'id': e['lesson_id'],
          'book_id': bid,
          'kind': 'lesson',
          'title': e['title'],
          'body': [
            e['overview'],
            ...maps(e['description_blocks']).map((d) => d['text']),
            e['memory_cue'],
          ].join(' '),
        });
      }
      if (installation != null) {
        await tx.insert('installed', installation, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<bool> syncBook(ApiClient api, String bookId) async {
    if (api.dio.options.baseUrl.isEmpty) return false;
    try {
      final opts = Options(extra: {'public': true});
      final res = await Future.wait([
        api.dio.get<dynamic>('books/$bookId/chapters/', options: opts),
        api.dio.get<dynamic>('books/$bookId/lessons/', options: opts),
      ]);
      final chList = maps(res[0].data);
      final lsList = maps(res[1].data);
      await db.transaction((tx) async {
        for (final c in chList) {
          await tx.insert('chapters', {
            'id': c['chapter_id'],
            'book_id': bookId,
            'title': c['title'],
            'json': jsonEncode(c),
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await tx.delete('lessons', where: 'book_id=?', whereArgs: [bookId]);
        await tx.delete('search_index', where: 'book_id=?', whereArgs: [bookId]);
        for (final e in lsList) {
          await tx.insert('lessons', {
            'id': e['lesson_id'],
            'book_id': bookId,
            'chapter_id': e['chapter_id'],
            'title': e['title'],
            'overview': e['overview'] ?? '',
            'json': jsonEncode(e),
          });
          await tx.insert('search_index', {
            'id': e['lesson_id'],
            'book_id': bookId,
            'kind': 'lesson',
            'title': e['title'],
            'body': [
              e['overview'] ?? '',
              ...maps(e['description_blocks']).map((d) => d['text']),
              e['memory_cue'] ?? '',
            ].join(' '),
          });
        }
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}
