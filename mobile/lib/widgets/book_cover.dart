// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/theme.dart';

class BookCover extends StatelessWidget {
  const BookCover(this.book, {super.key, this.width = 54, this.height = 74});
  final Book book;
  final double width, height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _CoverPainter(book.subject, book.level, book.data['paper'])),
    ),
  );
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(this.subject, this.level, this.paper);
  final String subject, level;
  final dynamic paper;
  @override
  void paint(Canvas c, Size s) {
    final color = switch (subject) {
      'Physics' => SutroTheme.lavender,
      'Chemistry' => SutroTheme.yellow,
      'Biology' => SutroTheme.lime,
      'Higher_Math' => const Color(0xFFB7D9E9),
      _ => SutroTheme.coral,
    };
    final rect = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(8));
    c.drawShadow(Path()..addRRect(rect), Colors.black.withValues(alpha: .18), 3, false);
    c.drawRRect(rect, Paint()..color = color);
    c.drawLine(
      const Offset(7, 2),
      Offset(7, s.height - 2),
      Paint()
        ..color = SutroTheme.ink.withValues(alpha: .16)
        ..strokeWidth = 1.3,
    );
    final p = Paint()
          ..color = SutroTheme.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
        center = Offset(s.width * .56, s.height * .5);
    c.drawCircle(center, s.width * .22, p);
    c.drawLine(
      center + Offset(-s.width * .3, s.width * .1),
      center + Offset(s.width * .3, -s.width * .1),
      p,
    );
    c.drawCircle(center, 2.5, Paint()..color = SutroTheme.ink);
    final label = TextPainter(
      text: TextSpan(
        text: level + (paper == null ? '' : ' / $paper'),
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: s.width * .13,
          fontWeight: FontWeight.w700,
          color: SutroTheme.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: s.width - 14);
    label.paint(c, const Offset(13, 9));
    c.drawLine(Offset(13, s.height - 13), Offset(s.width - 10, s.height - 13), p..strokeWidth = 1);
    c.drawLine(Offset(13, s.height - 9), Offset(s.width * .66, s.height - 9), p);
  }

  @override
  bool shouldRepaint(covariant _CoverPainter old) =>
      old.subject != subject || old.level != level || old.paper != paper;
}
