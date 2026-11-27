import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'reader_lab_vector_painter.dart';

void paintDynamicsArtboard(
  Canvas canvas,
  Size size,
  String artboard,
  double t,
  Map<String, dynamic> v,
  Color ink,
) {
  final cx = size.width / 2, cy = size.height / 2;
  switch (artboard) {
    case 'L3_1_ReferenceFrame':
      final groundMode = numVal(v, 'observerMode', 0).round() == 1;
      final speed = numVal(v, 'trainSpeed', 50) / 100;
      final trackY = cy + 44;
      canvas.drawLine(Offset(12, trackY), Offset(size.width - 12, trackY), Paint()..color = ink.withValues(alpha: .45)..strokeWidth = 2);
      final shift = groundMode ? ((t * speed * size.width) % (size.width + 120)) - 60 : cx;
      final train = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(shift, trackY - 28), width: 130, height: 48), const Radius.circular(10));
      canvas.drawRRect(train, Paint()..color = kGreen.withValues(alpha: .25));
      canvas.drawRRect(train, Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 2.5);
      canvas.drawCircle(Offset(shift - 22, trackY - 26), 7, Paint()..color = kCoral);
      canvas.drawCircle(Offset(shift + 22, trackY - 26), 7, Paint()..color = kBlue);
      if (groundMode) drawArrow(canvas, Offset(shift, trackY - 62), Offset(shift + 55 * speed, trackY - 62), kCoral, 3);
    case 'L3_2_DistanceVsDisplacement':
      final a = Offset(cx - 105, cy + 38), b = Offset(cx + 105, cy - 28);
      final prog = numVal(v, 'progress', 1.0).clamp(0.0, 1.0);
      final curved = numVal(v, 'pathMode', 0).round() == 1;
      final path = Path()..moveTo(a.dx, a.dy);
      if (curved) {
        path.quadraticBezierTo(cx, cy - 95, b.dx, b.dy);
      } else {
        path.lineTo(cx, cy - 60);
        path.lineTo(b.dx, b.dy);
      }
      canvas.drawPath(path, Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 3);
      if (prog > .2) drawArrow(canvas, a, Offset.lerp(a, b, prog)!, kCoral, 3.8);
      canvas.drawCircle(a, 5, Paint()..color = ink);
      canvas.drawCircle(b, 5, Paint()..color = kBlue);
    case 'L3_3_SpeedVelocity':
      drawAxes(canvas, size, ink);
      final pos = numVal(v, 'tPos', 0.5);
      final win = numVal(v, 'dtWindow', 0.4).clamp(0.05, 1.0);
      final p1 = Offset(cx - 100 + pos * 140, cy + 50 - math.sin(pos * math.pi) * 90);
      final p2 = Offset(p1.dx + win * 70, p1.dy - win * 45);
      drawArrow(canvas, p1, p2, kCoral, 3.5);
      canvas.drawCircle(p1, 5, Paint()..color = kBlue);
      canvas.drawCircle(p2, 5, Paint()..color = kGreen);
    case 'L3_4_Acceleration':
      final acc = numVal(v, 'accel', 2.0);
      final y = cy + 28;
      canvas.drawLine(Offset(20, y + 18), Offset(size.width - 20, y + 18), Paint()..color = ink.withValues(alpha: .35)..strokeWidth = 2);
      final u = t * t;
      final x = 32 + (size.width - 64) * (acc >= 0 ? u : (1 - u));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 40, height: 26), const Radius.circular(6)), Paint()..color = kBlue);
      drawArrow(canvas, Offset(x, y - 24), Offset(x + acc * 12, y - 24), kCoral, 3.2);
    case 'L3_5_KinematicEquations':
      drawAxes(canvas, size, ink);
      final u = numVal(v, 'uInit', 10), a = numVal(v, 'accel', 2), sec = numVal(v, 'timeSec', 4);
      final path = Path()..moveTo(30, size.height - 30);
      for (int i = 1; i <= 30; i++) {
        final tt = (i / 30) * sec;
        final s = (u * tt + .5 * a * tt * tt).clamp(0.0, 200.0);
        path.lineTo(30 + (i / 30) * (size.width - 60), size.height - 30 - (s / 200) * (size.height - 60));
      }
      canvas.drawPath(path, Paint()..color = kCoral..style = PaintingStyle.stroke..strokeWidth = 3.2);
    case 'L3_6_MotionGraphs':
      drawAxes(canvas, size, ink);
      final mode = numVal(v, 'motionType', 0).round();
      final cursor = numVal(v, 'tCursor', 0.5);
      final path = Path()..moveTo(24, size.height - 28);
      for (int i = 1; i <= 30; i++) {
        final x = i / 30;
        final y = mode == 0 ? 0.5 : (mode == 1 ? x : x * x);
        path.lineTo(24 + x * (size.width - 48), size.height - 28 - y * (size.height - 56));
      }
      canvas.drawPath(path, Paint()..color = kGreen..style = PaintingStyle.stroke..strokeWidth = 3);
      final cx0 = 24 + cursor * (size.width - 48);
      canvas.drawLine(Offset(cx0, 20), Offset(cx0, size.height - 20), Paint()..color = kCoral..strokeWidth = 1.5);
    case 'L3_7_FreeFall':
      final vac = boolVal(v, 'isVacuum', true);
      final y1 = 26 + (size.height - 52) * (t * t);
      final y2 = 26 + (size.height - 52) * (vac ? t * t : t * .7);
      canvas.drawCircle(Offset(cx - 48, y1), 12, Paint()..color = kCoral);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + 48, y2), width: 22, height: 10), Paint()..color = kGreen);
      canvas.drawLine(Offset(20, size.height - 18), Offset(size.width - 20, size.height - 18), Paint()..color = ink.withValues(alpha: .4)..strokeWidth = 2);
    case 'L3_8_ProjectileMotion':
      final start = Offset(28, size.height - 26);
      final span = size.width - 56;
      final ang = numVal(v, 'theta0', 45) * math.pi / 180;
      final maxH = (size.height - 56) * math.sin(ang);
      final path = Path()..moveTo(start.dx, start.dy);
      for (int i = 1; i <= 40; i++) {
        final u = i / 40;
        path.lineTo(start.dx + span * u, start.dy - 4 * maxH * u * (1 - u));
      }
      canvas.drawPath(path, Paint()..color = ink.withValues(alpha: .3)..style = PaintingStyle.stroke..strokeWidth = 2);
      canvas.drawCircle(Offset(start.dx + span * t, start.dy - 4 * maxH * t * (1 - t)), 8, Paint()..color = kCoral);
    case 'L3_9_CircularMotion':
      drawAxes(canvas, size, ink);
      final r = numVal(v, 'radius', 70).clamp(25.0, 95.0);
      final w = numVal(v, 'omega', 1.5);
      canvas.drawCircle(Offset(cx, cy), r, Paint()..color = ink.withValues(alpha: .25)..style = PaintingStyle.stroke..strokeWidth = 2);
      final th = t * 2 * math.pi * w;
      final pos = Offset(cx + r * math.cos(th), cy + r * math.sin(th));
      drawArrow(canvas, pos, pos + Offset(-math.sin(th) * 44, math.cos(th) * 44), kCoral, 3.2);
      drawArrow(canvas, pos, pos + Offset(-math.cos(th) * 34, -math.sin(th) * 34), kBlue, 2.8);
      canvas.drawCircle(pos, 7, Paint()..color = kGreen);
    case 'L3_10_RelativeMotion':
      final va = numVal(v, 'vA', 40), vb = numVal(v, 'vB', -30);
      final refB = numVal(v, 'frameRef', 0).round() == 1;
      final xA = ((cx - 60 + t * (refB ? va - vb : va) * 2) % size.width);
      final xB = refB ? cx : ((cx + 60 + t * vb * 2) % size.width);
      drawArrow(canvas, Offset(xA, cy - 22), Offset(xA + (refB ? (va - vb) : va), cy - 22), kCoral, 3.5);
      drawArrow(canvas, Offset(xB, cy + 22), Offset(xB + (refB ? 0 : vb), cy + 22), kBlue, 3.5);
  }
}
