import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Renders a crisp textbook-style visual diagram for a Math or Physics formula.
class FormulaFigure extends StatelessWidget {
  const FormulaFigure({required this.title, required this.latex, this.figureKind, super.key});

  final String title;
  final String latex;
  final String? figureKind;

  @override
  Widget build(BuildContext context) {
    final kind = figureKind?.isNotEmpty == true ? figureKind! : _inferKind('$title $latex');
    if (kind == 'none') return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 126,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .55)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CustomPaint(
          painter: _FormulaFigurePainter(kind: kind, ink: colors.onSurface, grid: colors.outlineVariant),
        ),
      ),
    );
  }

  static String _inferKind(String s) {
    final low = s.toLowerCase();
    if (low.contains('(a\\pm b)^2') || low.contains('(a+b)^2') || low.contains('square ident') || low.contains('বর্গের')) return 'square_proof';
    if (low.contains('parabola') || low.contains('পরাবৃত্ত') || low.contains('y^2 = 4ax')) return 'parabola';
    if (low.contains('ellipse') || low.contains('উপবৃত্ত')) return 'ellipse';
    if (low.contains('hyperbola') || low.contains('অধিবৃত্ত')) return 'hyperbola';
    if (low.contains('\\int') || low.contains('integral') || low.contains('যোগজ')) return 'integral_area';
    if (low.contains('\\frac{d}{dx}') || low.contains('\\frac{dy}{dx}') || low.contains('derivative') || low.contains('অন্তরজ') || low.contains('অন্তরীকরণ')) return 'derivative_tangent';
    if (low.contains('sin') || low.contains('cos') || low.contains('tan') || low.contains('trig') || low.contains('ত্রিকোণ')) return 'unit_circle';
    if (low.contains('circle') || low.contains('বৃত্ত') || low.contains('r^2')) return 'circle_geom';
    if (low.contains('mx + c') || low.contains('slope') || low.contains('সরলরেখা') || low.contains('ঢাল')) return 'straight_line';
    if (low.contains('argand') || low.contains('complex') || low.contains('\\omega') || low.contains('জটিল')) return 'complex_argand';
    if (low.contains('matrix') || low.contains('determinant') || low.contains('ম্যাট্রিক্স') || low.contains('নির্ণায়ক')) return 'matrix_det';
    if (low.contains('\\vec') || low.contains('vector') || low.contains('লব্ধি') || low.contains('ভেক্টর') || low.contains('lami')) return 'vector_parallelogram';
    if (low.contains('\\cup') || low.contains('\\cap') || low.contains('সেট') || low.contains('venn') || low.contains('p(a')) return 'set_venn';
    if (low.contains('triangle') || low.contains('cyl') || low.contains('sphere') || low.contains('cone') || low.contains('ত্রিভুজ') || low.contains('ঘন') || low.contains('পরিমিতি')) return 'triangle_mensuration';
    if (low.contains('pendulum') || low.contains('shm') || low.contains('দোলক') || low.contains('wave') || low.contains('তরঙ্গ') || low.contains('ohm') || low.contains('orbit') || low.contains('force') || low.contains('ma')) return 'physics_wave';
    return 'none';
  }
}

class _FormulaFigurePainter extends CustomPainter {
  _FormulaFigurePainter({required this.kind, required this.ink, required this.grid});
  final String kind;
  final Color ink;
  final Color grid;

  static const _green = Color(0xFF4A7C59);
  static const _coral = Color(0xFFC86D51);
  static const _blue = Color(0xFF3B82F6);
  static const _amber = Color(0xFFEAB308);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    switch (kind) {
      case 'square_proof':
        const s = 88.0, a = 56.0, b = s - a;
        final ox = cx - s / 2, oy = cy - s / 2;
        canvas.drawRect(Rect.fromLTWH(ox, oy, a, a), Paint()..color = _green.withValues(alpha: .22));
        canvas.drawRect(Rect.fromLTWH(ox + a, oy, b, a), Paint()..color = _amber.withValues(alpha: .25));
        canvas.drawRect(Rect.fromLTWH(ox, oy + a, a, b), Paint()..color = _amber.withValues(alpha: .25));
        canvas.drawRect(Rect.fromLTWH(ox + a, oy + a, b, b), Paint()..color = _coral.withValues(alpha: .25));
        canvas.drawRect(Rect.fromLTWH(ox, oy, s, s), Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = 1.6);
        canvas.drawLine(Offset(ox + a, oy), Offset(ox + a, oy + s), Paint()..color = ink..strokeWidth = 1.4);
        canvas.drawLine(Offset(ox, oy + a), Offset(ox + s, oy + a), Paint()..color = ink..strokeWidth = 1.4);
        _txt(canvas, 'a²', Offset(ox + a / 2 - 6, oy + a / 2 - 7), _green);
        _txt(canvas, 'ab', Offset(ox + a + b / 2 - 7, oy + a / 2 - 7), ink);
        _txt(canvas, 'ab', Offset(ox + a / 2 - 7, oy + a + b / 2 - 7), ink);
        _txt(canvas, 'b²', Offset(ox + a + b / 2 - 6, oy + a + b / 2 - 7), _coral);

      case 'unit_circle':
        _axes(canvas, size);
        const r = 42.0;
        canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 1.8);
        const rad = -0.72;
        final pt = Offset(cx + r * math.cos(rad), cy + r * math.sin(rad));
        canvas.drawLine(Offset(cx, cy), pt, Paint()..color = _coral..strokeWidth = 2.2);
        canvas.drawLine(pt, Offset(pt.dx, cy), Paint()..color = _green..strokeWidth = 2);
        canvas.drawLine(Offset(cx, cy), Offset(pt.dx, cy), Paint()..color = _amber..strokeWidth = 2);
        _txt(canvas, '1', Offset(cx + 10, cy - 22), _coral);
        _txt(canvas, 'sinθ', Offset(pt.dx + 4, cy - 18), _green);
        _txt(canvas, 'cosθ', Offset(cx + 6, cy + 3), _amber);

      case 'parabola':
        _axes(canvas, size);
        final vx = cx - 22;
        canvas.drawLine(Offset(vx - 26, 12), Offset(vx - 26, size.height - 12), Paint()..color = _amber..strokeWidth = 1.8);
        final p = Path();
        for (double dy = -44; dy <= 44; dy += 3) {
          final dx = 0.025 * dy * dy;
          if (dy == -44) {
            p.moveTo(vx + dx, cy + dy);
          } else {
            p.lineTo(vx + dx, cy + dy);
          }
        }
        canvas.drawPath(p, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 2.2);
        canvas.drawCircle(Offset(vx + 24, cy), 4, Paint()..color = _coral);
        _txt(canvas, 'F(a,0)', Offset(vx + 28, cy - 14), _coral);
        _txt(canvas, 'x=-a', Offset(vx - 54, 14), _amber);

      case 'ellipse':
        _axes(canvas, size);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 120, height: 70), Paint()..color = _green..style = PaintingStyle.stroke..strokeWidth = 2.2);
        canvas.drawCircle(Offset(cx - 38, cy), 3.8, Paint()..color = _coral);
        canvas.drawCircle(Offset(cx + 38, cy), 3.8, Paint()..color = _coral);
        _txt(canvas, 'a', Offset(cx + 30, cy + 4), _green);
        _txt(canvas, 'b', Offset(cx + 4, cy - 26), _green);

      case 'hyperbola':
        _axes(canvas, size);
        canvas.drawLine(Offset(cx - 70, cy + 45), Offset(cx + 70, cy - 45), Paint()..color = ink.withValues(alpha: .3)..strokeWidth = 1.2);
        canvas.drawLine(Offset(cx - 70, cy - 45), Offset(cx + 70, cy + 45), Paint()..color = ink.withValues(alpha: .3)..strokeWidth = 1.2);
        for (final sign in [-1.0, 1.0]) {
          final p = Path();
          for (double dy = -40; dy <= 40; dy += 4) {
            final dx = sign * math.sqrt(26 * 26 + 0.8 * dy * dy);
            if (dy == -40) {
              p.moveTo(cx + dx, cy + dy);
            } else {
              p.lineTo(cx + dx, cy + dy);
            }
          }
          canvas.drawPath(p, Paint()..color = _coral..style = PaintingStyle.stroke..strokeWidth = 2.2);
        }

      case 'integral_area':
        _axes(canvas, size);
        for (int i = 0; i < 6; i++) {
          final x = cx - 48 + i * 16.0;
          final h = 18.0 + 0.012 * (x - cx + 48) * (x - cx + 48);
          canvas.drawRect(Rect.fromLTWH(x, cy + 28 - h, 14, h), Paint()..color = _green.withValues(alpha: .28));
        }
        final c = Path();
        for (double dx = -60; dx <= 60; dx += 4) {
          final py = cy + 28 - (16 + 0.012 * (dx + 60) * (dx + 60));
          if (dx == -60) {
            c.moveTo(cx + dx, py);
          } else {
            c.lineTo(cx + dx, py);
          }
        }
        canvas.drawPath(c, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 2.2);
        _txt(canvas, '∫f(x)dx', Offset(cx - 18, 12), _blue);

      case 'derivative_tangent':
        _axes(canvas, size);
        final c = Path();
        for (double dx = -65; dx <= 65; dx += 4) {
          final py = cy + 25 - 0.014 * (dx + 45) * (dx + 45);
          if (dx == -65) {
            c.moveTo(cx + dx, py);
          } else {
            c.lineTo(cx + dx, py);
          }
        }
        canvas.drawPath(c, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 2.2);
        final p = Offset(cx + 5, cy + 25 - 0.014 * 50 * 50);
        canvas.drawLine(p - const Offset(36, -24), p + const Offset(36, -24), Paint()..color = _coral..strokeWidth = 2);
        canvas.drawCircle(p, 4, Paint()..color = _coral);
        _txt(canvas, 'dy/dx', Offset(p.dx + 8, p.dy - 18), _coral);

      case 'circle_geom':
        _axes(canvas, size);
        const r = 38.0;
        canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 2.2);
        final pt = Offset(cx + r * 0.7, cy - r * 0.7);
        canvas.drawLine(Offset(cx, cy), pt, Paint()..color = _coral..strokeWidth = 2);
        canvas.drawLine(pt - const Offset(28, 28), pt + const Offset(28, 28), Paint()..color = _green..strokeWidth = 1.8);
        _txt(canvas, 'r', Offset(cx + 10, cy - 22), _coral);

      case 'straight_line':
        _axes(canvas, size);
        canvas.drawLine(Offset(cx - 65, cy + 32), Offset(cx + 65, cy - 36), Paint()..color = _coral..strokeWidth = 2.2);
        canvas.drawCircle(Offset(cx, cy - 2), 3.8, Paint()..color = _blue);
        _txt(canvas, 'y=mx+c', Offset(cx + 18, cy - 40), _coral);

      case 'complex_argand':
        _axes(canvas, size);
        final z = Offset(cx + 46, cy - 34);
        canvas.drawLine(Offset(cx, cy), z, Paint()..color = _coral..strokeWidth = 2.4);
        canvas.drawLine(z, Offset(z.dx, cy), Paint()..color = _green.withValues(alpha: .6)..strokeWidth = 1.4);
        canvas.drawCircle(z, 4, Paint()..color = _blue);
        _txt(canvas, 'z=x+iy', Offset(z.dx + 4, z.dy - 8), _blue);

      case 'matrix_det':
        _axes(canvas, size);
        final poly = Path()..moveTo(cx, cy)..lineTo(cx + 50, cy)..lineTo(cx + 72, cy - 36)..lineTo(cx + 22, cy - 36)..close();
        canvas.drawPath(poly, Paint()..color = _green.withValues(alpha: .25));
        canvas.drawPath(poly, Paint()..color = _green..style = PaintingStyle.stroke..strokeWidth = 1.8);
        _txt(canvas, '|A|=ad-bc', Offset(cx + 14, cy - 24), _green);

      case 'vector_parallelogram':
        final o = Offset(cx - 50, cy + 28);
        final p = Offset(o.dx + 75, o.dy);
        final q = Offset(o.dx + 32, o.dy - 54);
        final r = Offset(p.dx + 32, p.dy - 54);
        canvas.drawLine(o, p, Paint()..color = _green..strokeWidth = 2.2);
        canvas.drawLine(o, q, Paint()..color = _blue..strokeWidth = 2.2);
        canvas.drawLine(o, r, Paint()..color = _coral..strokeWidth = 2.6);
        canvas.drawLine(p, r, Paint()..color = ink.withValues(alpha: .35)..strokeWidth = 1.2);
        canvas.drawLine(q, r, Paint()..color = ink.withValues(alpha: .35)..strokeWidth = 1.2);
        _txt(canvas, 'R', Offset((o.dx + r.dx) / 2 - 4, (o.dy + r.dy) / 2 - 14), _coral);

      case 'set_venn':
        canvas.drawCircle(Offset(cx - 24, cy), 34, Paint()..color = _blue.withValues(alpha: .16));
        canvas.drawCircle(Offset(cx + 24, cy), 34, Paint()..color = _coral.withValues(alpha: .16));
        canvas.drawCircle(Offset(cx - 24, cy), 34, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 1.8);
        canvas.drawCircle(Offset(cx + 24, cy), 34, Paint()..color = _coral..style = PaintingStyle.stroke..strokeWidth = 1.8);
        _txt(canvas, 'A', Offset(cx - 44, cy - 8), _blue);
        _txt(canvas, 'B', Offset(cx + 34, cy - 8), _coral);

      case 'triangle_mensuration':
        final tri = Path()..moveTo(cx - 46, cy + 30)..lineTo(cx + 46, cy + 30)..lineTo(cx - 46, cy - 32)..close();
        canvas.drawPath(tri, Paint()..color = _blue.withValues(alpha: .15));
        canvas.drawPath(tri, Paint()..color = _blue..style = PaintingStyle.stroke..strokeWidth = 2);
        _txt(canvas, 'a', Offset(cx - 56, cy - 6), _blue);
        _txt(canvas, 'b', Offset(cx - 4, cy + 34), _blue);
        _txt(canvas, 'c', Offset(cx + 4, cy - 12), _coral);

      default:
        final wave = Path();
        for (double x = 24; x <= size.width - 24; x += 4) {
          final y = cy - 26 * math.sin((x - 24) * 0.06);
          if (x == 24) {
            wave.moveTo(x, y);
          } else {
            wave.lineTo(x, y);
          }
        }
        canvas.drawPath(wave, Paint()..color = SutroTheme.lavender.withValues(alpha: .9)..style = PaintingStyle.stroke..strokeWidth = 2.4);
    }
  }

  void _axes(Canvas canvas, Size size) {
    final p = Paint()..color = grid.withValues(alpha: .8)..strokeWidth = 1;
    canvas.drawLine(Offset(14, size.height / 2), Offset(size.width - 14, size.height / 2), p);
    canvas.drawLine(Offset(size.width / 2, 10), Offset(size.width / 2, size.height - 10), p);
  }

  void _txt(Canvas canvas, String text, Offset pos, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _FormulaFigurePainter old) => old.kind != kind;
}
