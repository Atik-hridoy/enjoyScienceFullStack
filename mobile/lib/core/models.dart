import 'dart:convert';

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
  String get title => data['title'] as String;
  String get overview => data['overview'] as String? ?? '';
  String get cue => data['memory_cue'] as String? ?? '';
  String get chapterId => data['chapter_id'] as String;
  List<String> get descriptions =>
      maps(data['description_blocks']).map((e) => e['text'].toString()).toList();
  List<String> get formulaIds => strings(data['formula_ids']);
  List<Json> get questions => maps(data['recall_questions']);
  int get page => (data['pdf_page_start'] as num?)?.toInt() ?? 1;
}
