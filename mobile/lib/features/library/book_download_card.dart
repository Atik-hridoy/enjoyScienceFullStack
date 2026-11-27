import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/primitives.dart';
import 'book_controller.dart';

class BookDownloadCard extends StatelessWidget {
  const BookDownloadCard(this.c, {super.key});
  final BookController c;
  @override
  Widget build(BuildContext context) => Obx(() {
    final active = c.packs.progress[c.book.id],
        installed = c.packs.installed.containsKey(c.book.id),
        error = c.packs.errors[c.book.id];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LText(
            installed ? 'মূল বই ফোনে আছে' : 'চিত্রসহ মূল PDF',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const LText('রিভিশনের নোট এখনই পড়তে পারো। মূল বই ও চিত্র দেখতে প্যাকটি নামিয়ে নাও।'),
          if (error != null) InlineMessage(error),
          const SizedBox(height: 16),
          if (active != null) ...[
            LinearProgressIndicator(value: active),
            TextButton(
              onPressed: () => c.packs.cancel(c.book.id),
              child: const LText('ডাউনলোড বাতিল করো'),
            ),
          ] else
            OutlinedButton(
              onPressed: installed
                  ? () => Get.toNamed(
                      '/pdf',
                      arguments: {
                        'path': c.packs.pdfPath(c.book.id),
                        'page': 1,
                        'title': c.book.title,
                      },
                    )
                  : c.download,
              child: LText(installed ? 'মূল বই খোলো' : 'বইটি ডাউনলোড করো'),
            ),
        ],
      ),
    );
  });
}
