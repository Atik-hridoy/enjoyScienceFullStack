import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfPage extends StatelessWidget {
  const PdfPage({super.key});
  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map;
    return Scaffold(
      appBar: AppBar(
        title: LText(args['title'].toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: PdfViewer.file(args['path'] as String, initialPageNumber: args['page'] as int? ?? 1),
    );
  }
}
