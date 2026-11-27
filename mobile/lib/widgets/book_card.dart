import 'localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/icons.dart';

import '../core/models.dart';
import '../core/theme.dart';
import 'book_cover.dart';
import 'motion/press_feedback.dart';
import 'motion/staggered_column.dart';

IconData subjectIcon(String subject) => switch (subject) {
  'Physics' => SutroIcons.atom,
  'Chemistry' => SutroIcons.flask,
  'Biology' => SutroIcons.leaf,
  _ => SutroIcons.function,
};
String subjectName(String subject) => switch (subject) {
  'Physics' => 'পদার্থবিজ্ঞান',
  'Chemistry' => 'রসায়ন',
  'Biology' => 'জীববিজ্ঞান',
  'Higher_Math' => 'উচ্চতর গণিত',
  _ => 'গণিত',
};
Color subjectColor(String subject) => switch (subject) {
  'Physics' => SutroTheme.lavender,
  'Chemistry' => SutroTheme.yellow,
  'Biology' => SutroTheme.lime,
  'Higher_Math' => const Color(0xFFB7D9E9),
  _ => SutroTheme.coral,
};

String bookLabel(Book book) {
  final name = subjectName(book.subject), paper = book.data['paper'];
  return book.level == 'HSC' && (paper == 1 || paper == 2)
      ? '$name ${paper == 1 ? '১ম' : '২য়'}'
      : name;
}

List<Book> orderedBooks(Iterable<Book> books) {
  const order = ['Physics', 'Chemistry', 'Biology', 'Math', 'Higher_Math'];
  int priority(Book b) {
    final i = order.indexOf(b.subject);
    return i < 0 ? 5 : i;
  }

  return books.toList()..sort((a, b) {
    final d = priority(a).compareTo(priority(b));
    return d == 0 ? a.title.compareTo(b.title) : d;
  });
}

class BookCard extends StatelessWidget {
  const BookCard(this.book, {super.key, this.collapsed = false, this.number});
  final Book book;
  final bool collapsed;
  final int? number;
  @override
  Widget build(BuildContext context) => PressFeedback(
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Get.toNamed('/book', arguments: book),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 2),
          child: Row(
            children: [
              Hero(tag: 'cover-${book.id}', child: BookCover(book)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LText(
                      bookLabel(book),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 21),
                    ),
                    const SizedBox(height: 6),
                    LText('${book.pages} পৃষ্ঠা', style: Theme.of(context).textTheme.bodySmall),
                    if (book.level == 'HSC')
                      const LText('BOU রেফারেন্স বই', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(SutroIcons.arrowUpRight, size: 20),
            ],
          ),
        ),
      ),
    ),
  );
}

class BookDeck extends StatelessWidget {
  const BookDeck(this.books, {super.key});
  final List<Book> books;
  @override
  Widget build(BuildContext context) => StaggeredColumn(
    key: ValueKey(books.map((b) => b.id).join()),
    children: [
      for (final book in books) ...[BookCard(book), const Divider(height: 1)],
    ],
  );
}
