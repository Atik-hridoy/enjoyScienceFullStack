import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'reader_lab_dynamics_painter.dart';
import 'reader_lab_math_painter.dart';
import 'reader_lab_physics_painter.dart';
import 'reader_lab_vector_painter.dart';

class RiveSpecPainter extends CustomPainter {
  RiveSpecPainter({
    required this.artboard,
    required this.t,
    required this.values,
    required this.ink,
    required this.grid,
    this.formula = '',
  });

  final String artboard;
  final double t;
  final Map<String, dynamic> values;
  final Color ink;
  final Color grid;
  final String formula;

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    if (const {
      'L01_ScalarVsVector',
      'L02_VectorTypes',
      'L03_3DComponents',
      'L04_TrianglePolygon',
      'L05_ParallelogramLaw',
      'L06_RiverBoat',
      'L07_Components',
    }.contains(artboard)) {
      paintArtboard1To7(canvas, size, artboard, t, values, ink);
      return;
    }
    if (artboard.startsWith('L3_')) {
      paintDynamicsArtboard(canvas, size, artboard, t, values, ink);
      return;
    }
    if (artboard.startsWith('PHY_')) {
      paintPhysicsArtboard(canvas, size, artboard, t, values, ink, formula: formula);
      return;
    }
    if (artboard.startsWith('MATH_')) {
      paintMathArtboard(canvas, size, artboard, t, values, ink, formula: formula);
      return;
    }

    final cx = size.width / 2, cy = size.height / 2;
    switch (artboard) {
      case 'L08_LawnRoller':
        final gy = cy + 52;
        canvas.drawLine(
          Offset(16, gy),
          Offset(size.width - 16, gy),
          Paint()
            ..color = ink.withValues(alpha: .5)
            ..strokeWidth = 2,
        );
        final rc = Offset(cx, gy - 26);
        canvas.drawCircle(rc, 26, Paint()..color = const Color(0xFFD5DDD5));
        canvas.drawCircle(
          rc,
          26,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        final ang = numVal(values, 'angleDeg', 35) * math.pi / 180;
        final f = numVal(values, 'force', 80) * .85;
        final fx = f * math.cos(ang), fy = f * math.sin(ang);
        if (boolVal(values, 'isPull', true)) {
          drawArrow(canvas, rc, Offset(rc.dx + fx, rc.dy - fy), kCoral, 4);
          drawArrow(canvas, rc, Offset(rc.dx + fx, rc.dy), kGreen, 2.5);
          drawArrow(canvas, rc, Offset(rc.dx, rc.dy - fy), kBlue, 2.5);
        } else {
          drawArrow(canvas, Offset(rc.dx - fx, rc.dy - fy), rc, kCoral, 4);
          drawArrow(canvas, rc, Offset(rc.dx + fx, rc.dy), kGreen, 2.5);
          drawArrow(canvas, rc, Offset(rc.dx, rc.dy + fy), Colors.red, 2.5);
        }
      case 'L09_DotProduct':
        final o = Offset(cx - 55, cy + 35);
        final aLen = numVal(values, 'aMag', 90) * .85, bLen = numVal(values, 'bMag', 80) * .85;
        final rad = -numVal(values, 'thetaDeg', 45) * math.pi / 180;
        final aEnd = Offset(o.dx + aLen * math.cos(rad), o.dy + aLen * math.sin(rad));
        final projX = o.dx + aLen * math.cos(rad);
        canvas.drawLine(
          aEnd,
          Offset(projX, o.dy),
          Paint()
            ..color = ink.withValues(alpha: .3)
            ..strokeWidth = 1.5,
        );
        drawArrow(canvas, o, Offset(projX, o.dy), kAmber, 5.5);
        drawArrow(canvas, o, Offset(o.dx + bLen, o.dy), kGreen, 3);
        drawArrow(canvas, o, aEnd, kCoral, 3.5);
      case 'L10_CrossProduct':
        final o = Offset(cx - 55, cy + 45);
        final rLen = numVal(values, 'rArm', 80) * .85, fLen = numVal(values, 'force', 70) * .85;
        final rad = -numVal(values, 'thetaDeg', 60) * math.pi / 180;
        final rEnd = Offset(o.dx + rLen, o.dy);
        final fEnd = Offset(o.dx + fLen * math.cos(rad), o.dy + fLen * math.sin(rad));
        final corner = Offset(rEnd.dx + fLen * math.cos(rad), rEnd.dy + fLen * math.sin(rad));
        final poly = Path()
          ..moveTo(o.dx, o.dy)
          ..lineTo(rEnd.dx, rEnd.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(fEnd.dx, fEnd.dy)
          ..close();
        canvas.drawPath(poly, Paint()..color = kGreen.withValues(alpha: .18));
        drawArrow(canvas, o, rEnd, kGreen, 3.8);
        drawArrow(canvas, rEnd, corner, kCoral, 3.8);
      case 'L11_VectorDiff':
        drawAxes(canvas, size, ink);
        const r = 74.0;
        canvas.drawCircle(
          Offset(cx, cy),
          r,
          Paint()
            ..color = ink.withValues(alpha: .25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        final speed = numVal(values, 'orbitSpeed', 1.0);
        final th = t * 2 * math.pi * speed;
        final pos = Offset(cx + r * math.cos(th), cy + r * math.sin(th));
        drawArrow(canvas, Offset(cx, cy), pos, kGreen, 2.5);
        drawArrow(canvas, pos, pos + Offset(-math.sin(th) * 50, math.cos(th) * 50), kCoral, 3.5);
        drawArrow(canvas, pos, pos + Offset(-math.cos(th) * 40, -math.sin(th) * 40), kBlue, 3);
      case 'L12_Gradient':
        final rect = Offset.zero & size;
        canvas.drawRect(
          rect,
          Paint()
            ..shader = RadialGradient(
              colors: [kCoral.withValues(alpha: .48), kGreen.withValues(alpha: .06)],
            ).createShader(rect),
        );
        for (double gx = -90; gx <= 90; gx += 45) {
          for (double gy = -60; gy <= 60; gy += 45) {
            if (gx == 0 && gy == 0) continue;
            final d = math.sqrt(gx * gx + gy * gy);
            final len = math.max(10.0, 26 - d * .12);
            final p = Offset(cx + gx, cy + gy);
            drawArrow(canvas, p, p - Offset(gx / d * len, gy / d * len), kGreen, 1.8);
          }
        }
        final px = cx + numVal(values, 'probeX', 40) * .75;
        final py = cy - numVal(values, 'probeY', 40) * .75;
        final dx = px - cx, dy = py - cy;
        final pd = math.sqrt(dx * dx + dy * dy);
        if (pd > 2) {
          drawArrow(
            canvas,
            Offset(px, py),
            Offset(px, py) - Offset(dx / pd * 34, dy / pd * 34),
            kCoral,
            3.8,
          );
        }
      case 'L13_DivCurl':
        final mode = numVal(values, 'fieldMode', 0).round();
        for (double gx = -120; gx <= 120; gx += 40) {
          for (double gy = -80; gy <= 80; gy += 40) {
            final d = math.sqrt(gx * gx + gy * gy);
            if (d < 1 && mode != 3) continue;
            final p = Offset(cx + gx, cy + gy);
            final vec = switch (mode) {
              0 => Offset(gx / d * 20, gy / d * 20),
              1 => Offset(-gx / d * 20, -gy / d * 20),
              2 => Offset(-gy / d * 20, gx / d * 20),
              _ => const Offset(20, 0),
            };
            drawArrow(canvas, p, p + vec, kGreen, 2);
          }
        }
      default:
        drawAxes(canvas, size, ink);
        drawArrow(
          canvas,
          Offset(cx, cy),
          Offset(cx + 60 * math.cos(t * 2 * math.pi), cy + 60 * math.sin(t * 2 * math.pi)),
          kCoral,
          3.5,
        );
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final p = Paint()
      ..color = grid.withValues(alpha: .42)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y <= size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant RiveSpecPainter old) => true;
}
