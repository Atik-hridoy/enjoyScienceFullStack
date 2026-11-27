import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('render Sutro platform icons from the brand glyph', (tester) async {
    await tester.runAsync(() async {
      await (FontLoader(
        'Heading',
      )..addFont(rootBundle.load('assets/fonts/HindSiliguri-Bold.ttf'))).load();
    });
    final iconDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    final info = jsonDecode(
      await tester.runAsync(() => File('${iconDir.path}/Contents.json').readAsString()) as String,
    ) as Map;
    final outputs = <int, List<String>>{};
    for (final entry in info['images'] as List) {
      final m = entry as Map;
      if (m['filename'] == null) {
        continue;
      }
      final size =
          (double.parse((m['size'] as String).split('x').first) *
                  double.parse((m['scale'] as String).replaceAll('x', '')))
              .round();
      outputs.putIfAbsent(size, () => []).add('${iconDir.path}/${m['filename']}');
    }
    for (final e in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.entries) {
      outputs
          .putIfAbsent(e.value, () => [])
          .add('android/app/src/main/res/mipmap-${e.key}/ic_launcher.png');
    }
    final key = GlobalKey();
    for (final entry in outputs.entries) {
      final s = entry.key.toDouble();
      tester.view.physicalSize = Size(s, s);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ColoredBox(
              color: const Color(0xFF18181B),
              child: Center(
                child: Text(
                  'সূ',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: 'Heading',
                    fontSize: s * .58,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFD1E38E),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        for (final path in entry.value) {
          await File(path).writeAsBytes(data.buffer.asUint8List());
        }
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
