import 'dart:io';
import 'dart:ui' as ui;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sutro/features/library/book_controller.dart';
import 'package:sutro/features/reader/reader_controller.dart';
import 'package:sutro/widgets/book_card.dart';
import 'package:sutro/widgets/topic_tile.dart';
import '../test/ui_support.dart';
import '../test/motion_support.dart';

class FrameRecorder {
  FrameRecorder(this.key);
  final GlobalKey key;
  int index = 0;
  final dir = Directory('../../build_tools/motion_frames');
  Future<void> snap() async {
    await dir.create(recursive: true);
    final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await b.toImage(pixelRatio: 1);
    final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    await File(
      '${dir.path}/frame_${index.toString().padLeft(4, '0')}.png',
    ).writeAsBytes(data.buffer.asUint8List());
    image.dispose();
    index++;
  }
}

void main() {
  testWidgets('record actual language, tabs, shared book, bookmark and recall motion', (
    tester,
  ) async {
    final f = UiFixture();
    await tester.runAsync(f.init);
    await phone(tester);
    final key = GlobalKey();
    final capture = FrameRecorder(key);
    await tester.pumpWidget(RepaintBoundary(key: key, child: motionHarness()));
    await tester.pumpAndSettle();
    Future<void> frames(int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 33));
        expect(tester.takeException(), isNull);
        await tester.runAsync(capture.snap);
      }
    }

    await frames(18);
    await tester.tap(find.byKey(const Key('language-switch')));
    await frames(16);
    await frames(8);
    await tester.tap(find.byKey(const Key('choose-en')));
    await frames(18);
    await frames(14);
    expect(find.text('Your study today'), findsOneWidget);
    await tester.tap(find.byTooltip('Library').last);
    await frames(16);
    await frames(12);
    await tester.tap(find.byType(BookCard).first);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(() => Get.find<BookController>().load());
    await frames(16);
    await frames(10);
    await tester.ensureVisible(find.byType(ExpansionTile).first);
    await tester.tap(find.byType(ExpansionTile).first);
    await frames(14);
    await tester.ensureVisible(find.byType(TopicTile).first);
    await tester.tap(find.byType(TopicTile).first);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(() => Get.find<ReaderController>().load());
    await frames(16);
    await frames(12);
    await tester.tap(find.byTooltip('Save lesson'));
    await frames(14);
    await tester.scrollUntilVisible(
      find.text('Show answer'),
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await frames(8);
    await tester.tap(find.text('Show answer'));
    await frames(14);
    await frames(12);
    await tester.ensureVisible(find.text('Recalled it'));
    await tester.tap(find.text('Recalled it'));
    await frames(14);
    Get.back<void>();
    await frames(14);
    Get.back<void>();
    await frames(14);
    await tester.tap(find.byTooltip('Today').last);
    await frames(16);
    await frames(30);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(f.close);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    expect(capture.index, greaterThan(250));
    // Deterministic Flutter renders; this is not a physical-device performance benchmark.
  });
}
