import 'dart:convert';

import 'localization.dart';

typedef Json = Map<String, dynamic>;
Json decodeMap(String value) => Map<String, dynamic>.from(jsonDecode(value) as Map);
List<Json> maps(dynamic xs) =>
    (xs as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
List<String> strings(dynamic xs) => (xs as List? ?? []).map((e) => e.toString()).toList();

class Book {
  Book(this.data);
  final Json data;
  String get id => data['id'] as String;
  String get title => data['title'] as String;
  String get level => data['level'] as String;
  String get subject => data['subject'] as String;
  int get pages => (data['pdf_page_count'] as num?)?.toInt() ?? 0;
}

class Topic {
  Topic(this.data, {this.bookId = ''});
  final Json data;
  final String bookId;
  String get id => data['lesson_id'] as String;
  bool get hasEnglish =>
      _nonEmpty(data['title_en']) || _nonEmpty(data['overview_en']);

  String get title {
    if (isEnglish && _nonEmpty(data['title_en'])) {
      return data['title_en'].toString();
    }
    return data['title'] as String;
  }

  String get overview {
    if (isEnglish && _nonEmpty(data['overview_en'])) {
      return data['overview_en'].toString();
    }
    return data['overview'] as String? ?? '';
  }

  String get cue {
    if (isEnglish) {
      if (_nonEmpty(data['memory_cue_en'])) {
        return data['memory_cue_en'].toString();
      }
      final tips = data['tips'];
      if (tips is Map && _nonEmpty(tips['en'])) {
        return tips['en'].toString();
      }
    }
    return data['memory_cue'] as String? ?? '';
  }

  String get chapterId => data['chapter_id'] as String;

  List<String> get descriptions {
    if (isEnglish) {
      final enBlocks = data['description_blocks_en'];
      if (enBlocks is List && enBlocks.isNotEmpty) {
        return enBlocks
            .map((e) => e is Map ? e['text'].toString() : e.toString())
            .toList();
      }
      final expEn = data['explanation_en'];
      if (expEn is List && expEn.isNotEmpty) {
        return expEn.map((e) => e.toString()).toList();
      }
      if (_nonEmpty(expEn)) {
        return [expEn.toString()];
      }
    }
    return maps(data['description_blocks']).map((e) => e['text'].toString()).toList();
  }

  List<String> get formulaIds => strings(data['formula_ids']);

  List<Json> get questions {
    if (isEnglish && data['recall_questions_en'] is List) {
      final enQs = maps(data['recall_questions_en']);
      if (enQs.isNotEmpty) return enQs;
    }
    return maps(data['recall_questions']);
  }

  int get page => (data['pdf_page_start'] as num?)?.toInt() ?? 1;

  static bool _nonEmpty(dynamic v) => v is String && v.trim().isNotEmpty;
}
