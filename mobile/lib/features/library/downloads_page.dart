import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/icons.dart';
import 'package:get/get.dart';

import '../../widgets/primitives.dart';
import '../home/home_controller.dart';
import 'downloads_controller.dart';

class DownloadsPage extends GetView<DownloadsController> {
  const DownloadsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const LText('ডাউনলোড করা বই')),
    body: PageFrame(
      children: [
        const LText('মূল বই ও চিত্র ফোনে রাখো। পড়ার নোট অ্যাপে আগে থেকেই আছে।'),
        const SizedBox(height: 20),
        Obx(
          () => BusyButton(
            label: 'প্যাক ফাইল থেকে যোগ করো',
            icon: SutroIcons.folderOpen,
            busy: controller.busy.value,
            onPressed: controller.importLocal,
          ),
        ),
        Obx(
          () => Column(
            children: [
              InlineMessage(controller.error.value),
              ...controller.packs.errors.values.map(InlineMessage.new),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Obx(
          () => controller.packs.installed.isEmpty && controller.packs.progress.isEmpty
              ? const EmptyPanel(
                  title: 'এখনও কোনো মূল বই নামাওনি',
                  body:
                      'লাইব্রেরি থেকে বই বেছে ডাউনলোড করো, অথবা প্রস্তুত বইয়ের ZIP প্যাক যোগ করো।',
                  icon: SutroIcons.downloadSimple,
                )
              : Column(
                  children: Get.find<HomeController>().books
                      .where(
                        (b) =>
                            controller.packs.installed.containsKey(b.id) ||
                            controller.packs.progress.containsKey(b.id),
                      )
                      .map(
                        (b) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LText(
                                  b.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 16),
                                if (controller.packs.progress.containsKey(b.id)) ...[
                                  LinearProgressIndicator(value: controller.packs.progress[b.id]),
                                  TextButton(
                                    onPressed: () => controller.packs.cancel(b.id),
                                    child: const LText('বাতিল করো'),
                                  ),
                                ] else
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () => Get.toNamed(
                                          '/pdf',
                                          arguments: {
                                            'path': controller.packs.pdfPath(b.id),
                                            'page': 1,
                                            'title': b.title,
                                          },
                                        ),
                                        child: const LText('মূল বই খোলো'),
                                      ),
                                      TextButton(
                                        onPressed: () => controller.packs.download(b.id),
                                        child: const LText('আপডেট দেখো'),
                                      ),
                                      TextButton(
                                        onPressed: () => _remove(context, b.id),
                                        child: const LText('ফোন থেকে সরাও'),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    ),
  );
  Future<void> _remove(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const LText('মূল বইটি সরাবে?'),
        content: const LText(
          'রিভিশনের নোট, বুকমার্ক ও ব্যক্তিগত নোট থাকবে। শুধু ডাউনলোড করা PDF ও চিত্র সরবে।',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const LText('বাতিল')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const LText('সরাও')),
        ],
      ),
    );
    if (ok == true) {
      await controller.packs.remove(id);
    }
  }
}
