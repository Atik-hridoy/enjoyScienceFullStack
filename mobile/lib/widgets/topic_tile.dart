import 'localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/models.dart';

import '../core/icons.dart';

class TopicTile extends StatelessWidget {
  const TopicTile(this.topic, {super.key, this.subtitle});
  final Topic topic;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    onTap: () => Get.toNamed('/reader', arguments: topic),
    leading: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Icon(SutroIcons.textAlignLeft, color: Theme.of(context).colorScheme.primary),
    ),
    title: LText(
      topic.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
    subtitle: subtitle == null
        ? null
        : LText(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: const Icon(SutroIcons.arrowUpRight),
  );
}
