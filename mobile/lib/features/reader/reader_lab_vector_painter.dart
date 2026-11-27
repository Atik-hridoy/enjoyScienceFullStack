import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme.dart';

const kGreen = Color(0xFF4A7C59);
const kCoral = Color(0xFFC86D51);
const kBlue = Color(0xFF3B82F6);
const kAmber = Color(0xFFEAB308);

double numVal(Map<String, dynamic> v, String key, double fallback) =>
    (v[key] as num?)?.toDouble() ?? fallback;

bool boolVal(Map<String, dynamic> v, String key, bool fallback) =>
    v[key] is bool ? v[key] as bool : fallback;

void paintArtboard1To7(
  Canvas canvas,
  Size size,
  String artboard,
  double t,
  Map<String, dynamic> v,
  Color ink,
) {
  final cx = size.width / 2, cy = size.height / 2;
  switch (artboard) {
    case 'L01_ScalarVsVector':
      final mag = numVal(v, 'magnitude', 80).clamp(10, 140);
      if (!boolVal(v, 'isVector', true)) {
        const barW = 210.0;
        final fill = (mag / 140) * barW;
        final r = Rect.fromLTWH(cx - barW / 2, cy - 18, barW, 36);
        canvas.drawRect(r, Paint()..color = const Color(0xFFE6EFE8));
        canvas.drawRect(Rect.fromLTWH(r.left, r.top, fill, 36), Paint()..color = kCoral);
        canvas.drawRect(r, Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = 2);
      } else {
        drawAxes(canvas, size, ink);
        final rad = -numVal(v, 'angleDeg', 35) * math.pi / 180;
        final len = mag * 0.78;
        drawArrow(canvas, Offset(cx, cy), Offset(cx + len * math.cos(rad), cy + len * math.sin(rad)), kCoral, 3.8);
      }
    case 'L02_VectorTypes':
      drawAxes(canvas, size, ink);
      final mode = numVal(v, 'modeIndex', 0).round();
      final scale = numVal(v, 'vecScale', 1.2);
      final rad = -numVal(v, 'angleDeg', 45) * math.pi / 180;
      if (mode == 0) {
        canvas.drawCircle(Offset(cx, cy), 40, Paint()..color = ink.withValues(alpha: .25)..style = PaintingStyle.stroke..strokeWidth = 1.5);
        drawArrow(canvas, Offset(cx, cy), Offset(cx + 40 * scale * math.cos(rad), cy + 40 * scale * math.sin(rad)), kGreen, 3);
        drawArrow(canvas, Offset(cx, cy), Offset(cx + 40 * math.cos(rad), cy + 40 * math.sin(rad)), kCoral, 4);
      } else if (mode == 1) {
        final pulse = math.sin(t * 2 * math.pi) * 14;
        final tip = Offset(cx + 75 + pulse, cy - 28);
        drawArrow(canvas, Offset(cx, cy), tip, kGreen, 3);
        drawArrow(canvas, tip, Offset(cx, cy), kCoral, 3);
        canvas.drawCircle(Offset(cx, cy), 5, Paint()..color = ink);
      } else {
        final p1 = Offset(cx + 68 * math.cos(rad), cy + 68 * math.sin(rad));
        final p2 = Offset(cx + 85 * scale * .6 * math.cos(rad + 1.1), cy + 85 * scale * .6 * math.sin(rad + 1.1));
        drawArrow(canvas, Offset(cx, cy), p1, kGreen, 3);
        drawArrow(canvas, Offset(cx, cy), p2, kBlue, 3);
        drawArrow(canvas, p1, p2, kCoral, 3.5);
      }
    case 'L03_3DComponents':
      final yaw = numVal(v, 'orbitYaw', 35) * math.pi / 180;
      Offset proj(double x, double y, double z) {
        final rx = x * math.cos(yaw) - z * math.sin(yaw);
        final rz = x * math.sin(yaw) + z * math.cos(yaw);
        return Offset(cx + rx * .85, cy - y * .85 + rz * .35);
      }
      final o = proj(0, 0, 0);
      drawArrow(canvas, o, proj(95, 0, 0), ink.withValues(alpha: .4), 1.5);
      drawArrow(canvas, o, proj(0, 95, 0), ink.withValues(alpha: .4), 1.5);
      drawArrow(canvas, o, proj(0, 0, 95), ink.withValues(alpha: .4), 1.5);
      final vx = numVal(v, 'ax', 60) * .8, vy = numVal(v, 'ay', 70) * .8, vz = numVal(v, 'az', 50) * .8;
      final tip = proj(vx, vy, vz);
      final px0 = proj(vx, 0, 0), pxy = proj(vx, vy, 0), pxz = proj(vx, 0, vz);
      final dash = Paint()..color = ink.withValues(alpha: .28)..strokeWidth = 1.3;
      canvas.drawLine(px0, pxy, dash);
      canvas.drawLine(pxy, tip, dash);
      canvas.drawLine(px0, pxz, dash);
      canvas.drawLine(pxz, tip, dash);
      drawArrow(canvas, o, tip, kCoral, 4);
    case 'L04_TrianglePolygon':
      final pts = !boolVal(v, 'isPolygon', false)
          ? [Offset(cx - 95, cy + 45), Offset(cx + 5, cy - 55), Offset(cx + 95, cy + 25)]
          : [Offset(cx - 105, cy + 50), Offset(cx - 35, cy - 45), Offset(cx + 55, cy - 60), Offset(cx + 105, cy + 20)];
      final prog = (numVal(v, 'chainProgress', 100) / 100).clamp(0.0, 1.0);
      final segs = pts.length - 1;
      for (int i = 0; i < segs; i++) {
        final u = (prog * segs - i).clamp(0.0, 1.0);
        if (u > 0) drawArrow(canvas, pts[i], Offset.lerp(pts[i], pts[i + 1], u)!, kGreen, 3);
      }
      if (prog >= .95) drawArrow(canvas, pts.first, pts.last, kCoral, 4);
    case 'L05_ParallelogramLaw':
      final o = Offset(cx - 50, cy + 50);
      final pLen = numVal(v, 'pMag', 80) * .85, qLen = numVal(v, 'qMag', 65) * .85;
      final rad = -numVal(v, 'thetaDeg', 60) * math.pi / 180;
      final pEnd = Offset(o.dx + pLen, o.dy);
      final qEnd = Offset(o.dx + qLen * math.cos(rad), o.dy + qLen * math.sin(rad));
      final rEnd = Offset(pEnd.dx + qLen * math.cos(rad), pEnd.dy + qLen * math.sin(rad));
      final dash = Paint()..color = ink.withValues(alpha: .28)..strokeWidth = 1.5;
      canvas.drawLine(pEnd, rEnd, dash);
      canvas.drawLine(qEnd, rEnd, dash);
      drawArrow(canvas, o, pEnd, kGreen, 3);
      drawArrow(canvas, o, qEnd, kBlue, 3);
      drawArrow(canvas, o, rEnd, kCoral, 4);
    case 'L06_RiverBoat':
      const top = 36.0;
      final bot = size.height - 36;
      canvas.drawRect(Rect.fromLTWH(0, top, size.width, bot - top), Paint()..color = const Color(0xFFE0F2FE));
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, top), Paint()..color = const Color(0xFFDCFCE7));
      canvas.drawRect(Rect.fromLTWH(0, bot, size.width, 36), Paint()..color = const Color(0xFFDCFCE7));
      final vBoat = numVal(v, 'boatSpeed', 6), uRiver = numVal(v, 'currentSpeed', 3);
      final alpha = numVal(v, 'alphaDeg', 90) * math.pi / 180;
      final vx = vBoat * math.cos(alpha), vy = vBoat * math.sin(alpha), rx = vx + uRiver;
      final start = Offset(cx - 30, bot);
      const sc = 11.0;
      drawArrow(canvas, start, Offset(start.dx + vx * sc, start.dy - vy * sc), kGreen, 3);
      drawArrow(canvas, Offset(start.dx + vx * sc, start.dy - vy * sc), Offset(start.dx + rx * sc, start.dy - vy * sc), kBlue, 3);
      drawArrow(canvas, start, Offset(start.dx + rx * sc, start.dy - vy * sc), kCoral, 4);
      final bx = start.dx + rx * sc * 1.3 * t;
      final by = start.dy - (bot - top) * t;
      canvas.drawCircle(Offset(bx.clamp(12, size.width - 12), by), 7, Paint()..color = SutroTheme.ink);
    case 'L07_Components':
      drawAxes(canvas, size, ink);
      final mag = numVal(v, 'magnitude', 110) * .78;
      final rad = -numVal(v, 'angleDeg', 38) * math.pi / 180;
      final ax = mag * math.cos(rad), ay = mag * math.sin(rad);
      final dash = Paint()..color = ink.withValues(alpha: .28)..strokeWidth = 1.5;
      canvas.drawLine(Offset(cx + ax, cy), Offset(cx + ax, cy + ay), dash);
      canvas.drawLine(Offset(cx, cy + ay), Offset(cx + ax, cy + ay), dash);
      drawArrow(canvas, Offset(cx, cy), Offset(cx + ax, cy), kGreen, 3);
      drawArrow(canvas, Offset(cx, cy), Offset(cx, cy + ay), kBlue, 3);
      drawArrow(canvas, Offset(cx, cy), Offset(cx + ax, cy + ay), kCoral, 4);
  }
}

void drawAxes(Canvas canvas, Size size, Color ink) {
  final p = Paint()..color = ink.withValues(alpha: .22)..strokeWidth = 1.2;
  canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), p);
  canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), p);
}

void drawArrow(Canvas canvas, Offset a, Offset b, Color color, double width) {
  if ((b - a).distance < 1) return;
  final p = Paint()..color = color..strokeWidth = width..strokeCap = StrokeCap.round;
  canvas.drawLine(a, b, p);
  final ang = math.atan2(b.dy - a.dy, b.dx - a.dx);
  const head = 10.0;
  canvas.drawLine(b, b - Offset(head * math.cos(ang - .45), head * math.sin(ang - .45)), p);
  canvas.drawLine(b, b - Offset(head * math.cos(ang + .45), head * math.sin(ang + .45)), p);
}
