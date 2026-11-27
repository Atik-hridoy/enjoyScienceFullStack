// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'dart:math' as math;

import '../core/theme.dart';

/// Original vector artwork; decorative, never a scientific diagram.
class ScienceArt extends StatelessWidget {
  const ScienceArt({super.key, this.variant = 0});
  final int variant;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _SciencePainter(variant))),
    ),
  );
}

class _SciencePainter extends CustomPainter {
  _SciencePainter(this.variant);
  final int variant;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 240, size.height / 240);
    final ink = Paint()..color = SutroTheme.ink;
    final line = Paint()
      ..color = SutroTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    void shape(List<Offset> points, Color color) {
      final p = Path()..addPolygon(points, true);
      canvas.drawPath(p, Paint()..color = color);
      canvas.drawPath(p, line);
    }

    // Stacked books with visible pages, spines and purposeful perspective.
    shape([
      const Offset(35, 154),
      const Offset(143, 181),
      const Offset(210, 140),
      const Offset(99, 116),
    ], SutroTheme.yellow);
    shape([
      const Offset(35, 154),
      const Offset(35, 176),
      const Offset(143, 205),
      const Offset(143, 181),
    ], SutroTheme.coral);
    shape([
      const Offset(143, 181),
      const Offset(210, 140),
      const Offset(210, 162),
      const Offset(143, 205),
    ], const Color(0xFFFFFCF4));
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(Offset(151, 186 + i * 5), Offset(201, 156 + i * 5), line..strokeWidth = .8);
    }
    line.strokeWidth = 2;
    shape([
      const Offset(49, 127),
      const Offset(149, 150),
      const Offset(197, 119),
      const Offset(97, 97),
    ], SutroTheme.lime);
    shape([
      const Offset(49, 127),
      const Offset(49, 145),
      const Offset(149, 169),
      const Offset(149, 150),
    ], const Color(0xFFB0C66F));
    shape([
      const Offset(149, 150),
      const Offset(197, 119),
      const Offset(197, 137),
      const Offset(149, 169),
    ], const Color(0xFFFFFCF4));
    canvas.save();
    canvas.translate(102, 67);
    canvas.rotate(-.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-43, -32, 99, 97), const Radius.circular(18)),
      ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-48, -39, 99, 97), const Radius.circular(18)),
      Paint()..color = const Color(0xFFFAF7EF),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-48, -39, 99, 97), const Radius.circular(18)),
      line,
    );
    if (variant % 3 == 2) {
      final check = Path()
        ..moveTo(-15, 0)
        ..lineTo(-2, 13)
        ..lineTo(25, -14);
      canvas.drawPath(
        check,
        Paint()
          ..color = SutroTheme.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      final tp = TextPainter(
        text: TextSpan(
          text: ['F = ma', 'E = mc²'][variant % 2],
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: SutroTheme.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -8));
    }
    canvas.drawLine(const Offset(-27, 26), const Offset(25, 26), line);
    canvas.drawLine(const Offset(-27, 35), const Offset(7, 35), line);
    canvas.restore();
    // An orbital motif gives the illustration a science identity.
    canvas.save();
    canvas.translate(188, 63);
    canvas.rotate(-math.pi / 5);
    canvas.drawOval(const Rect.fromLTWH(-36, -14, 72, 28), line);
    canvas.rotate(math.pi / 2);
    canvas.drawOval(const Rect.fromLTWH(-36, -14, 72, 28), line);
    canvas.drawCircle(Offset.zero, 7, ink);
    canvas.restore();
    canvas.drawCircle(const Offset(30, 65), 6, Paint()..color = SutroTheme.coral);
    canvas.drawCircle(const Offset(207, 198), 4, ink);
    canvas.drawLine(const Offset(34, 208), const Offset(34, 224), line);
    canvas.drawLine(const Offset(26, 216), const Offset(42, 216), line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SciencePainter oldDelegate) => variant != oldDelegate.variant;
}
