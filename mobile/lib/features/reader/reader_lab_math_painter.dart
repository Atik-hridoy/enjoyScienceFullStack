import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'reader_lab_vector_painter.dart';

/// Paints all `MATH_*` simulation artboards with clear student labels & live substitutions.
void paintMathArtboard(
  Canvas canvas,
  Size size,
  String artboard,
  double t,
  Map<String, dynamic> v,
  Color ink, {
  String formula = '',
}) {
  final cx = size.width / 2;
  final cy = size.height / 2;

  switch (artboard) {
    case 'MATH_MatrixDet':
      drawAxes(canvas, size, ink);
      final a = numVal(v, 'scaleA', 2).clamp(0.5, 2.8).toDouble();
      final b = numVal(v, 'shearB', 1).clamp(-2.0, 2.0).toDouble();
      const u = 32.0;
      const d = 1.0;
      canvas.drawRect(
        Rect.fromLTWH(cx, cy - u, u, u),
        Paint()..color = ink.withValues(alpha: .28)..style = PaintingStyle.stroke..strokeWidth = 1.2,
      );
      _label(canvas, 'Unit=1', Offset(cx + 2, cy - u - 14), ink.withValues(alpha: .65));
      final p0 = Offset(cx, cy);
      final p1 = Offset(cx + a * u, cy);
      final p2 = Offset(cx + (a + b) * u, cy - d * u);
      final p3 = Offset(cx + b * u, cy - d * u);
      final poly = Path()..moveTo(p0.dx, p0.dy)..lineTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..lineTo(p3.dx, p3.dy)..close();
      canvas.drawPath(poly, Paint()..color = kGreen.withValues(alpha: .22));
      canvas.drawPath(poly, Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 2);
      drawArrow(canvas, p0, p1, kCoral, 3);
      drawArrow(canvas, p0, p3, kBlue, 3);
      _label(canvas, '(${a.toStringAsFixed(1)}, 0)', p1 + const Offset(-14, 4), kCoral);
      _label(canvas, '(${b.toStringAsFixed(1)}, 1)', p3 + const Offset(-12, -16), kBlue);
      _badge(canvas, 'A = [${a.toStringAsFixed(1)}  ${b.toStringAsFixed(1)} ; 0  1]', const Offset(10, 8), ink);
      _badge(canvas, 'Area = |A| = (${a.toStringAsFixed(1)}×1) - (${b.toStringAsFixed(1)}×0) = ${a.toStringAsFixed(2)}', Offset(10, size.height - 26), kGreen);

    case 'MATH_Calculus':
      final ox = cx;
      final oy = cy + 48;
      canvas.drawLine(Offset(16, oy), Offset(size.width - 16, oy), Paint()..color = ink.withValues(alpha: .45)..strokeWidth = 1.4);
      canvas.drawLine(Offset(ox, 12), Offset(ox, size.height - 12), Paint()..color = ink.withValues(alpha: .45)..strokeWidth = 1.4);

      final calcMode = numVal(v, 'calcMode', 0).round();
      final slices = numVal(v, 'slices', 10).round().clamp(4, 20);
      double fn(double dx) => 0.011 * dx * dx;

      if (calcMode == 1) {
        const xStart = -84.0;
        const span = 168.0;
        final w = span / slices;
        double areaSum = 0;
        for (int i = 0; i < slices; i++) {
          final dx = xStart + i * w;
          final h = fn(dx + w / 2);
          areaSum += (h / 30) * (w / 30);
          canvas.drawRect(Rect.fromLTWH(ox + dx, oy - h, w - 1, h), Paint()..color = kGreen.withValues(alpha: .28));
          canvas.drawRect(Rect.fromLTWH(ox + dx, oy - h, w - 1, h), Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 1);
        }
        _badge(canvas, 'y = x²  |  n = $slices  |  Area ≈ ${areaSum.toStringAsFixed(2)}', Offset(10, size.height - 26), kGreen);
      } else {
        final baseX = numVal(v, 'xPos', 1).clamp(-2.0, 2.0).toDouble();
        final x0 = baseX * 42.0;
        final y0 = oy - fn(x0);
        final scrSlope = -0.022 * x0;
        canvas.drawLine(
          Offset(ox + x0 - 44, y0 - scrSlope * 44),
          Offset(ox + x0 + 44, y0 + scrSlope * 44),
          Paint()..color = kCoral..strokeWidth = 2.6,
        );
        canvas.drawCircle(Offset(ox + x0, y0), 4.8, Paint()..color = kCoral);
        _label(canvas, 'P(${baseX.toStringAsFixed(1)}, ${(baseX * baseX).toStringAsFixed(1)})', Offset(ox + x0 + 8, y0 - 16), kCoral);
        _badge(canvas, 'f(x) = x²  |  f\'(${baseX.toStringAsFixed(1)}) = 2x = ${(2 * baseX).toStringAsFixed(2)}', Offset(10, size.height - 26), kCoral);
      }

      final curve = Path();
      for (double dx = -105; dx <= 105; dx += 3) {
        final px = ox + dx, py = oy - fn(dx);
        if (dx == -105) {
          curve.moveTo(px, py);
        } else {
          curve.lineTo(px, py);
        }
      }
      canvas.drawPath(curve, Paint()..color = kBlue..style = PaintingStyle.stroke..strokeWidth = 2.5);

    case 'MATH_TrigUnit':
      final deg = numVal(v, 'angleDeg', 45).clamp(0, 360).toDouble();
      final theta = deg * math.pi / 180;
      const r = 52.0;
      final oc = Offset(cx - 65, cy);
      canvas.drawLine(Offset(oc.dx - r - 12, oc.dy), Offset(oc.dx + r + 12, oc.dy), Paint()..color = ink.withValues(alpha: .35)..strokeWidth = 1.2);
      canvas.drawLine(Offset(oc.dx, oc.dy - r - 12), Offset(oc.dx, oc.dy + r + 12), Paint()..color = ink.withValues(alpha: .35)..strokeWidth = 1.2);
      canvas.drawCircle(oc, r, Paint()..color = ink.withValues(alpha: .35)..style = PaintingStyle.stroke..strokeWidth = 1.8);

      final pt = Offset(oc.dx + r * math.cos(theta), oc.dy - r * math.sin(theta));
      canvas.drawLine(oc, Offset(pt.dx, oc.dy), Paint()..color = kAmber..strokeWidth = 3);
      canvas.drawLine(Offset(pt.dx, oc.dy), pt, Paint()..color = kGreen..strokeWidth = 3);
      drawArrow(canvas, oc, pt, kCoral, 2.8);
      _label(canvas, 'r=1', Offset((oc.dx + pt.dx) / 2 - 10, (oc.dy + pt.dy) / 2 - 14), kCoral);
      _label(canvas, 'cosθ', Offset((oc.dx + pt.dx) / 2 - 12, oc.dy + 4), kAmber);
      _label(canvas, 'sinθ', Offset(pt.dx + 4, (oc.dy + pt.dy) / 2 - 6), kGreen);

      if (boolVal(v, 'showWave', true)) {
        final waveStart = oc.dx + r + 24;
        final waveEnd = size.width - 16;
        canvas.drawLine(Offset(waveStart, oc.dy), Offset(waveEnd, oc.dy), Paint()..color = ink.withValues(alpha: .3)..strokeWidth = 1.2);
        canvas.drawLine(pt, Offset(waveStart, pt.dy), Paint()..color = kGreen.withValues(alpha: .45)..strokeWidth = 1.4);
        final wave = Path();
        for (double x = 0; x <= waveEnd - waveStart; x += 2.5) {
          final wx = waveStart + x;
          final wy = oc.dy - r * math.sin(theta + x * 0.055);
          if (x == 0) {
            wave.moveTo(wx, wy);
          } else {
            wave.lineTo(wx, wy);
          }
        }
        canvas.drawPath(wave, Paint()..color = kBlue..style = PaintingStyle.stroke..strokeWidth = 2.4);
      }
      _badge(
        canvas,
        'θ=${deg.round()}° | sinθ=${math.sin(theta).toStringAsFixed(2)} | cosθ=${math.cos(theta).toStringAsFixed(2)}',
        Offset(10, size.height - 26),
        ink,
      );

    case 'MATH_CircleConic':
      drawAxes(canvas, size, ink);
      final r = numVal(v, 'radius', 55).clamp(25.0, 75.0).toDouble();
      final e = numVal(v, 'eccentricity', 0).clamp(0.0, 1.6).toDouble();
      if (e < 0.08) {
        canvas.drawCircle(Offset(cx, cy), r, Paint()..color = kBlue.withValues(alpha: .12));
        canvas.drawCircle(Offset(cx, cy), r, Paint()..color = kBlue..style = PaintingStyle.stroke..strokeWidth = 2.4);
        final th = -t * 2 * math.pi;
        drawArrow(canvas, Offset(cx, cy), Offset(cx + r * math.cos(th), cy + r * math.sin(th)), kCoral, 2.8);
        _badge(canvas, 'Circle: x² + y² = r²  |  e = 0, r = ${r.round()}', Offset(10, size.height - 26), kBlue);
      } else if (e < 0.92) {
        final b = r * math.sqrt(1 - e * e);
        final c = r * e;
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: b * 2), Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 2.4);
        canvas.drawCircle(Offset(cx - c, cy), 4, Paint()..color = kCoral);
        canvas.drawCircle(Offset(cx + c, cy), 4, Paint()..color = kCoral);
        _label(canvas, 'F₁', Offset(cx - c - 6, cy + 6), kCoral);
        _label(canvas, 'F₂', Offset(cx + c - 6, cy + 6), kCoral);
        _badge(canvas, 'Ellipse: x²/a² + y²/b² = 1  |  e = ${e.toStringAsFixed(2)} < 1', Offset(10, size.height - 26), kGreen);
      } else if (e <= 1.08) {
        final a = r * 0.45;
        canvas.drawLine(Offset(cx - a, 12), Offset(cx - a, size.height - 12), Paint()..color = kAmber..strokeWidth = 1.8);
        _label(canvas, 'x=-a', Offset(cx - a - 28, 14), kAmber);
        final p = Path();
        for (double dy = -68; dy <= 68; dy += 3) {
          final dx = (dy * dy) / (4 * a);
          if (dy == -68) {
            p.moveTo(cx + dx, cy + dy);
          } else {
            p.lineTo(cx + dx, cy + dy);
          }
        }
        canvas.drawPath(p, Paint()..color = kBlue..style = PaintingStyle.stroke..strokeWidth = 2.4);
        canvas.drawCircle(Offset(cx + a, cy), 4.2, Paint()..color = kCoral);
        _label(canvas, 'F(a,0)', Offset(cx + a + 5, cy - 14), kCoral);
        _badge(canvas, 'Parabola: y² = 4ax  |  e = 1', Offset(10, size.height - 26), kBlue);
      } else {
        final a = r * 0.55;
        final b = a * math.sqrt(e * e - 1);
        final slope = b / a;
        canvas.drawLine(Offset(cx - 110, cy + 110 * slope), Offset(cx + 110, cy - 110 * slope), Paint()..color = ink.withValues(alpha: .28)..strokeWidth = 1.3);
        canvas.drawLine(Offset(cx - 110, cy - 110 * slope), Offset(cx + 110, cy + 110 * slope), Paint()..color = ink.withValues(alpha: .28)..strokeWidth = 1.3);
        for (final sign in [-1.0, 1.0]) {
          final p = Path();
          for (double dy = -65; dy <= 65; dy += 3) {
            final dx = sign * a * math.sqrt(1 + (dy * dy) / (b * b));
            if (dy == -65) {
              p.moveTo(cx + dx, cy + dy);
            } else {
              p.lineTo(cx + dx, cy + dy);
            }
          }
          canvas.drawPath(p, Paint()..color = kCoral..style = PaintingStyle.stroke..strokeWidth = 2.4);
        }
        _badge(canvas, 'Hyperbola: x²/a² - y²/b² = 1  |  e = ${e.toStringAsFixed(2)} > 1', Offset(10, size.height - 26), kCoral);
      }

    case 'MATH_CoordinateLine':
      drawAxes(canvas, size, ink);
      final m = numVal(v, 'slopeM', 1.2).clamp(-2.5, 2.5).toDouble();
      final c = numVal(v, 'interceptC', 15).clamp(-40.0, 40.0).toDouble();
      final p1 = Offset(cx - 115, cy - (-115 * m + c));
      final p2 = Offset(cx + 115, cy - (115 * m + c));
      canvas.drawLine(p1, p2, Paint()..color = kCoral..strokeWidth = 2.6);
      final yAt0 = cy - c;
      final yAt35 = cy - (35 * m + c);
      canvas.drawLine(Offset(cx, yAt0), Offset(cx + 35, yAt0), Paint()..color = kGreen..strokeWidth = 1.8);
      canvas.drawLine(Offset(cx + 35, yAt0), Offset(cx + 35, yAt35), Paint()..color = kBlue..strokeWidth = 1.8);
      canvas.drawCircle(Offset(cx, yAt0), 4.5, Paint()..color = kBlue);
      _label(canvas, '(0, ${c.round()})', Offset(cx - 38, yAt0 - 14), kBlue);
      _label(canvas, 'Δx', Offset(cx + 12, yAt0 + 3), kGreen);
      _label(canvas, 'Δy', Offset(cx + 39, (yAt0 + yAt35) / 2 - 6), kBlue);
      _badge(canvas, 'y = ${m.toStringAsFixed(1)}x + ${c.round()}  (Slope m = Δy/Δx)', Offset(10, size.height - 26), kCoral);

    case 'MATH_ComplexPoly':
      drawAxes(canvas, size, ink);
      final rx = numVal(v, 'realX', 50).clamp(-80.0, 80.0).toDouble();
      final iy = numVal(v, 'imagY', 45).clamp(-70.0, 70.0).toDouble();
      final z = Offset(cx + rx, cy - iy);
      final zBar = Offset(cx + rx, cy + iy);
      canvas.drawLine(Offset(z.dx, cy), z, Paint()..color = kGreen.withValues(alpha: .55)..strokeWidth = 1.5);
      canvas.drawLine(Offset(cx, cy), zBar, Paint()..color = ink.withValues(alpha: .3)..strokeWidth = 1.5);
      drawArrow(canvas, Offset(cx, cy), z, kCoral, 3);
      canvas.drawCircle(z, 4.5, Paint()..color = kBlue);
      _label(canvas, 'z = ${rx.round()} + ${iy.round()}i', z + const Offset(6, -14), kBlue);
      _label(canvas, 'z̄', zBar + const Offset(6, 2), ink.withValues(alpha: .6));
      final mod = math.sqrt(rx * rx + iy * iy);
      final argDeg = math.atan2(iy, rx) * 180 / math.pi;
      _badge(canvas, '|z| = √(x²+y²) = ${mod.toStringAsFixed(1)}  |  θ = ${argDeg.round()}°', Offset(10, size.height - 26), kBlue);

    case 'MATH_Geometry3D':
      final b = numVal(v, 'baseLen', 100).clamp(40.0, 140.0).toDouble();
      final h = numVal(v, 'heightLen', 80).clamp(30.0, 120.0).toDouble();
      final p0 = Offset(cx - b / 2, cy + h / 2 - 8);
      final p1 = Offset(cx + b / 2, cy + h / 2 - 8);
      final p2 = Offset(cx - b / 2, cy - h / 2 - 8);
      final tri = Path()..moveTo(p0.dx, p0.dy)..lineTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..close();
      canvas.drawPath(tri, Paint()..color = kBlue.withValues(alpha: .16));
      canvas.drawPath(tri, Paint()..color = kBlue..style = PaintingStyle.stroke..strokeWidth = 2.4);
      canvas.drawRect(Rect.fromLTWH(p0.dx, p0.dy - 12, 12, 12), Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 1.5);
      _label(canvas, 'b=${b.round()}', Offset((p0.dx + p1.dx) / 2 - 14, p0.dy + 4), kBlue);
      _label(canvas, 'h=${h.round()}', Offset(p0.dx - 38, (p0.dy + p2.dy) / 2 - 6), kBlue);
      final hyp = math.sqrt(b * b + h * h);
      final area = 0.5 * b * h;
      _label(canvas, 'c=${hyp.toStringAsFixed(1)}', Offset((p1.dx + p2.dx) / 2 + 6, (p1.dy + p2.dy) / 2 - 12), kCoral);
      _badge(canvas, 'c = √(b²+h²) = ${hyp.toStringAsFixed(1)}  |  Area = ½bh = ${area.round()}', Offset(10, size.height - 26), kBlue);

    default:
      final n = numVal(v, 'nItems', 5).round().clamp(2, 8);
      final r = numVal(v, 'ratioR', 2).clamp(1.0, 4.0).toDouble();
      final maxTerm = math.pow(r, n - 1).toDouble();
      const barW = 26.0;
      double sum = 0;
      for (int i = 0; i < n; i++) {
        final term = math.pow(r, i).toDouble();
        sum += term;
        final h = math.max(14.0, (term / maxTerm) * 108.0);
        final x = cx - (n * (barW + 8)) / 2 + i * (barW + 8);
        final top = cy + 44 - h;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, top, barW, h), const Radius.circular(5)),
          Paint()..color = i.isEven ? kGreen : kCoral,
        );
        _label(canvas, term % 1 == 0 ? '${term.round()}' : term.toStringAsFixed(1), Offset(x + 2, top - 15), ink);
      }
      _badge(canvas, 'Series: n=$n, r=${r.toStringAsFixed(1)}  |  Sum = ${sum.toStringAsFixed(1)}', Offset(10, size.height - 26), kGreen);
  }
}

void _badge(Canvas canvas, String text, Offset pos, Color color) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 320);
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(pos.dx - 4, pos.dy - 2, tp.width + 10, tp.height + 4), const Radius.circular(6)),
    Paint()..color = color.withValues(alpha: .10),
  );
  tp.paint(canvas, pos);
}

void _label(Canvas canvas, String text, Offset pos, Color color) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 160);
  tp.paint(canvas, pos);
}
