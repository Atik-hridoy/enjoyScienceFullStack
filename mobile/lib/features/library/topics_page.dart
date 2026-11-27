import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/icons.dart';
import 'package:get/get.dart';

import '../../core/models.dart';
import '../../widgets/primitives.dart';
import '../../widgets/topic_tile.dart';
import '../home/home_controller.dart';

class TopicsPage extends StatelessWidget {
  const TopicsPage({super.key, this.saved = false});
  final bool saved;
  @override
  Widget build(BuildContext context) {
    if (saved) {
      final home = Get.find<HomeController>();
      return Scaffold(
        appBar: AppBar(title: const LText('রাখা পাঠ')),
        body: Obx(
          () => home.saved.isEmpty
              ? const PageFrame(
                  children: [
                    EmptyPanel(
                      title: 'পছন্দের পাঠ এখানে রাখো',
                      body: 'পাঠ পড়ার সময় বুকমার্ক আইকনে চাপ দিলে পরে সহজে পাবে।',
                      icon: SutroIcons.bookmarkSimple,
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: home.saved.length,
                  itemBuilder: (_, i) => TopicTile(home.saved[i]),
                ),
        ),
      );
    }
    final args = Get.arguments as Map;
    final topics = (args['topics'] as List).cast<Topic>();
    return Scaffold(
      appBar: AppBar(title: LText(args['title'].toString())),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: topics.length,
        itemBuilder: (_, i) => TopicTile(topics[i]),
      ),
    );
  }
}
