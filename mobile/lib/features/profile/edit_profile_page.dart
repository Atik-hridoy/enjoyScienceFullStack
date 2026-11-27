import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/primitives.dart';
import 'profile_controller.dart';

class EditProfilePage extends GetView<ProfileController> {
  const EditProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const LText('প্রোফাইল')),
    body: PageFrame(
      children: [
        const SizedBox(height: 12),
        TextField(
          controller: controller.name,
          decoration: InputDecoration(labelText: tr('তোমার নাম')),
        ),
        const SizedBox(height: 20),
        LText(controller.account.user.value?['email']?.toString() ?? ''),
        const SizedBox(height: 16),
        const LText('স্তর প্রোফাইলের পড়ার পছন্দ থেকে বদলাতে পারবে।'),
        const SizedBox(height: 24),
        Obx(() => InlineMessage(controller.message.value)),
        Obx(
          () => BusyButton(
            label: 'পরিবর্তন রাখো',
            onPressed: controller.saveProfile,
            busy: controller.busy.value,
          ),
        ),
      ],
    ),
  );
}
