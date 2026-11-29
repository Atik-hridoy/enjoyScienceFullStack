import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'reader_lab_vector_painter.dart';

/// Paints all `PHY_*` Physics simulation & formula-forming artboards.
void paintPhysicsArtboard(
  Canvas canvas,
  Size size,
  String artboard,
  double t,
  Map<String, dynamic> v,
  Color ink, {
  String formula = '',
}) {
  final cx = size.width / 2, cy = size.height / 2 + 10;
  switch (artboard) {
    case 'PHY_NewtonForce':
      final mass = numVal(v, 'massKg', 5).clamp(1, 20);
      final force = numVal(v, 'forceN', 40).clamp(5, 100);
      final mu = numVal(v, 'frictionMu', 0.15).clamp(0, 0.8);
      final net = math.max(0.0, force - mu * mass * 9.8);
      final accel = net / mass;
      final gy = cy + 44;
      canvas.drawLine(
        Offset(18, gy),
        Offset(size.width - 18, gy),
        Paint()
          ..color = ink.withValues(alpha: .5)
          ..strokeWidth = 2,
      );
      final x = 44 + ((0.5 * accel * t * t * 18) % (size.width - 130));
      final boxW = 28 + mass * 1.4;
      final rect = Rect.fromLTWH(x, gy - boxW, boxW, boxW);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = kGreen.withValues(alpha: .22),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = kGreen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      drawArrow(
        canvas,
        Offset(rect.right, rect.center.dy),
        Offset(rect.right + force * 0.7, rect.center.dy),
        kCoral,
        3.5,
      );
      if (mu > 0.02) {
        drawArrow(
          canvas,
          Offset(rect.left, gy - 6),
          Offset(rect.left - mu * mass * 3.5, gy - 6),
          kAmber,
          2.5,
        );
      }
      _drawLabel(
        canvas,
        'a = ${accel.toStringAsFixed(1)} m/s²',
        Offset(rect.center.dx - 28, rect.top - 18),
        ink,
      );

    case 'PHY_EnergyWork':
      final force = numVal(v, 'forceN', 50);
      final rad = -numVal(v, 'angleDeg', 30) * math.pi / 180;
      final gy = cy + 46;
      canvas.drawLine(
        Offset(18, gy),
        Offset(size.width - 18, gy),
        Paint()
          ..color = ink.withValues(alpha: .45)
          ..strokeWidth = 2,
      );
      final travel = (t * 140) % (size.width - 140);
      final box = Rect.fromLTWH(42 + travel, gy - 34, 38, 34);
      canvas.drawRect(box, Paint()..color = kBlue.withValues(alpha: .22));
      canvas.drawRect(
        box,
        Paint()
          ..color = kBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final fEnd = Offset(
        box.center.dx + force * 0.85 * math.cos(rad),
        box.center.dy + force * 0.85 * math.sin(rad),
      );
      drawArrow(canvas, box.center, fEnd, kCoral, 3.4);
      drawArrow(canvas, box.center, Offset(fEnd.dx, box.center.dy), kGreen, 2.4);
      final work = force * math.cos(-rad) * (travel / 35);
      _drawBar(canvas, Offset(24, size.height - 26), 110, (work / 350).clamp(0, 1), kGreen, 'W');

    case 'PHY_GravityOrbit':
      final r = numVal(v, 'orbitRadius', 68).clamp(36.0, 92.0).toDouble();
      final m = numVal(v, 'centralMass', 5).clamp(1.0, 10.0).toDouble();
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..color = ink.withValues(alpha: .25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawCircle(Offset(cx, cy), 12 + m * 1.1, Paint()..color = kAmber);
      final th = t * 2 * math.pi;
      final sat = Offset(cx + r * math.cos(th), cy + r * math.sin(th));
      canvas.drawCircle(sat, 7, Paint()..color = kBlue);
      if (boolVal(v, 'showVectors', true)) {
        drawArrow(canvas, sat, sat + Offset(-math.cos(th) * 34, -math.sin(th) * 34), kCoral, 2.8);
        drawArrow(canvas, sat, sat + Offset(-math.sin(th) * 38, math.cos(th) * 38), kGreen, 2.6);
      }

    case 'PHY_OscillationSHM':
      final len = numVal(v, 'lengthM', 1.6).clamp(0.5, 4.0);
      final amp = numVal(v, 'amplitudeDeg', 22) * math.pi / 180;
      final mode = numVal(v, 'mode', 0).round();
      final omega = 2 * math.pi / math.sqrt(len);
      final phase = omega * t;
      if (mode == 1) {
        final eqX = cx;
        final dx = math.sin(phase) * (amp * 90);
        final bob = Offset(eqX + dx, cy + 16);
        final spring = Path()..moveTo(28, cy + 16);
        for (int i = 1; i <= 10; i++) {
          final sx = 28 + (bob.dx - 28) * (i / 10);
          final sy = cy + 16 + (i == 10 ? 0 : (i.isOdd ? -10 : 10));
          spring.lineTo(sx, sy);
        }
        canvas.drawPath(
          spring,
          Paint()
            ..color = ink.withValues(alpha: .6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: bob, width: 32, height: 32),
            const Radius.circular(6),
          ),
          Paint()..color = kCoral,
        );
      } else {
        final pivot = Offset(cx, 44);
        final pxLen = 58 + len * 26;
        final ang = amp * math.sin(phase);
        final bob = Offset(pivot.dx + pxLen * math.sin(ang), pivot.dy + pxLen * math.cos(ang));
        canvas.drawLine(
          pivot,
          bob,
          Paint()
            ..color = ink
            ..strokeWidth = 2.2,
        );
        canvas.drawCircle(pivot, 4, Paint()..color = ink);
        canvas.drawCircle(bob, 13, Paint()..color = kCoral);
      }

    case 'PHY_WaveSound':
      final freq = numVal(v, 'frequencyHz', 2.5).clamp(1, 6);
      final amp = numVal(v, 'amplitude', 30).clamp(10, 50);
      final standing = numVal(v, 'waveMode', 0).round() == 1;
      canvas.drawLine(
        Offset(18, cy),
        Offset(size.width - 18, cy),
        Paint()
          ..color = ink.withValues(alpha: .3)
          ..strokeWidth = 1.4,
      );
      final path = Path();
      for (double x = 18; x <= size.width - 18; x += 3) {
        final norm = (x - 18) / (size.width - 36);
        final y = standing
            ? cy - amp * math.sin(norm * freq * math.pi) * math.cos(t * 2 * math.pi * 2)
            : cy - amp * math.sin(norm * freq * 2 * math.pi - t * 2 * math.pi * 2);
        if (x == 18) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = kBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

    case 'PHY_ThermoGas':
      final temp = numVal(v, 'temperatureK', 320).clamp(200, 600);
      final vol = numVal(v, 'volumePct', 65).clamp(30, 100);
      final boxW = 110 + vol * 1.4;
      final left = cx - boxW / 2;
      final box = Rect.fromLTWH(left, cy - 48, boxW, 96);
      canvas.drawRect(box, Paint()..color = kCoral.withValues(alpha: .08 + (temp - 200) / 2000));
      canvas.drawRect(
        box,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      canvas.drawLine(
        Offset(box.right, box.top - 6),
        Offset(box.right, box.bottom + 6),
        Paint()
          ..color = kCoral
          ..strokeWidth = 5,
      );
      final speed = temp / 180;
      for (int i = 0; i < 14; i++) {
        final px =
            box.left +
            12 +
            ((i * 37 + t * 140 * speed * (i.isEven ? 1 : -1)).abs() % (box.width - 24));
        final py =
            box.top +
            12 +
            ((i * 53 + t * 110 * speed * (i % 3 == 0 ? 1 : -1)).abs() % (box.height - 24));
        canvas.drawCircle(Offset(px, py), 4, Paint()..color = temp > 400 ? kCoral : kBlue);
      }

    case 'PHY_OpticsRay':
      final inc = numVal(v, 'incidentDeg', 42) * math.pi / 180;
      final n = numVal(v, 'refractiveIndex', 1.5).clamp(1.1, 2.4);
      final lens = numVal(v, 'opticsMode', 0).round() == 1;
      if (lens) {
        canvas.drawLine(
          Offset(18, cy),
          Offset(size.width - 18, cy),
          Paint()
            ..color = ink.withValues(alpha: .35)
            ..strokeWidth = 1.4,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 18, height: 110),
          Paint()..color = kBlue.withValues(alpha: .22),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 18, height: 110),
          Paint()
            ..color = kBlue
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        final focal = 115 / n;
        for (final dy in [-34.0, 0.0, 34.0]) {
          drawArrow(canvas, Offset(24, cy + dy), Offset(cx, cy + dy), kAmber, 2.3);
          drawArrow(
            canvas,
            Offset(cx, cy + dy),
            Offset(cx + focal * 1.4, cy - dy * 0.4),
            kCoral,
            2.3,
          );
        }
      } else {
        canvas.drawRect(
          Rect.fromLTWH(16, cy, size.width - 32, size.height - cy - 10),
          Paint()..color = kBlue.withValues(alpha: .12),
        );
        canvas.drawLine(
          Offset(16, cy),
          Offset(size.width - 16, cy),
          Paint()
            ..color = ink
            ..strokeWidth = 2,
        );
        final rAng = math.asin((math.sin(inc) / n).clamp(-0.99, 0.99));
        drawArrow(
          canvas,
          Offset(cx - 85 * math.sin(inc), cy - 85 * math.cos(inc)),
          Offset(cx, cy),
          kAmber,
          3,
        );
        drawArrow(
          canvas,
          Offset(cx, cy),
          Offset(cx + 85 * math.sin(rAng), cy + 85 * math.cos(rAng)),
          kCoral,
          3,
        );
      }

    case 'PHY_ElectroField':
      final q1 = numVal(v, 'chargeQ1', 5);
      final dist = numVal(v, 'distanceR', 75).clamp(30, 120);
      final opp = boolVal(v, 'oppositeSign', true);
      final p1 = Offset(cx - dist * 0.65, cy);
      final p2 = Offset(cx + dist * 0.65, cy);
      for (int i = -2; i <= 2; i++) {
        final ctrl = Offset(cx, cy + i * 24.0);
        final path = Path()
          ..moveTo(p1.dx, p1.dy)
          ..quadraticBezierTo(
            ctrl.dx,
            ctrl.dy,
            opp ? p2.dx : cx + i * 40,
            opp ? p2.dy : cy + i * 50,
          );
        canvas.drawPath(
          path,
          Paint()
            ..color = kGreen.withValues(alpha: .45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
      canvas.drawCircle(p1, 12 + q1 * 0.7, Paint()..color = kCoral);
      canvas.drawCircle(p2, 14, Paint()..color = opp ? kBlue : kCoral);

    case 'PHY_CircuitOhm':
      final volt = numVal(v, 'voltageV', 12);
      final res = numVal(v, 'resistanceOhm', 6).clamp(1, 20);
      final current = volt / res;
      final loop = Rect.fromCenter(center: Offset(cx, cy), width: 190, height: 100);
      canvas.drawRect(
        loop,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cx, loop.top), width: 46, height: 14),
        Paint()..color = kAmber,
      );
      final speed = (current * 0.35).clamp(0.3, 4.0);
      for (int i = 0; i < 6; i++) {
        final u = (t * speed + i / 6) % 1.0;
        final pos = _rectPoint(loop, u);
        canvas.drawCircle(pos, 4.5, Paint()..color = kBlue);
      }
      _drawLabel(canvas, 'I = ${current.toStringAsFixed(2)} A', Offset(cx - 32, cy - 6), ink);

    case 'PHY_ModernAtom':
      final n = numVal(v, 'energyLevel', 2).round().clamp(1, 4);
      final freq = numVal(v, 'frequencyFactor', 3);
      canvas.drawCircle(Offset(cx, cy), 9, Paint()..color = kCoral);
      for (int i = 1; i <= 4; i++) {
        final r = 18.0 * i;
        canvas.drawCircle(
          Offset(cx, cy),
          r,
          Paint()
            ..color = i == n ? kBlue : ink.withValues(alpha: .25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = i == n ? 2.2 : 1.2,
        );
      }
      final er = 18.0 * n;
      final th = t * 2 * math.pi * (freq * 0.5);
      canvas.drawCircle(
        Offset(cx + er * math.cos(th), cy + er * math.sin(th)),
        5.5,
        Paint()..color = kGreen,
      );

    default:
      final a = numVal(v, 'paramA', 5);
      final b = numVal(v, 'paramB', 4);
      final prog = (numVal(v, 'stepProgress', 100) / 100).clamp(0.1, 1.0);
      _drawBar(canvas, Offset(32, cy - 18), 110, (a / 10) * prog, kGreen, 'A');
      _drawBar(canvas, Offset(32, cy + 16), 110, (b / 10) * prog, kBlue, 'B');
      _drawBar(canvas, Offset(cx + 20, cy), 110, ((a * b) / 100).clamp(0, 1) * prog, kCoral, 'R');
  }

  if (boolVal(v, 'showFormulaSteps', true) && formula.isNotEmpty) {
    final revealLen = math.max(
      1,
      (formula.length * (0.35 + 0.65 * ((t * 1.4).clamp(0.0, 1.0)))).round(),
    );
    final shown = formula.substring(0, revealLen.clamp(1, formula.length));
    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(12, 8, size.width - 24, 28),
      const Radius.circular(14),
    );
    canvas.drawRRect(pill, Paint()..color = kGreen.withValues(alpha: .14));
    _drawLabel(canvas, shown, const Offset(22, 14), ink);
  }
}

Offset _rectPoint(Rect r, double u) {
  final p = u * 4;
  if (p < 1) return Offset(r.left + r.width * p, r.top);
  if (p < 2) return Offset(r.right, r.top + r.height * (p - 1));
  if (p < 3) return Offset(r.right - r.width * (p - 2), r.bottom);
  return Offset(r.left, r.bottom - r.height * (p - 3));
}

void _drawBar(Canvas canvas, Offset origin, double maxW, double frac, Color color, String label) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy, maxW, 14),
      const Radius.circular(7),
    ),
    Paint()..color = color.withValues(alpha: .16),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy, maxW * frac.clamp(0, 1), 14),
      const Radius.circular(7),
    ),
    Paint()..color = color,
  );
  _drawLabel(canvas, label, Offset(origin.dx - 16, origin.dy - 1), color);
}

void _drawLabel(Canvas canvas, String text, Offset pos, Color color) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 260);
  tp.paint(canvas, pos);
}
