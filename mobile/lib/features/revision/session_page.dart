// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/icons.dart';
import '../../widgets/localized_text.dart';
import '../../widgets/primitives.dart';
import '../../widgets/motion/answer_transition.dart';
import 'session_controller.dart';
import 'session_question.dart';

class SessionPage extends GetView<SessionController> {
  const SessionPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const LText('ছোট রিভিশন সেশন')),
    body: Obx(
      () => PageFrame(
        children: [
          if (controller.complete.value) ...[
            const SizedBox(height: 48),
            Icon(SutroIcons.checkCircle, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 24),
            LText('আজকের চেষ্টাটা রাখা থাকল।', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            LText(
              '${controller.topics.length}টি কার্ডে মনে করার চেষ্টা করেছ। পরের রিভিশনের সময় আপডেট হয়েছে।',
            ),
            const SizedBox(height: 32),
            BusyButton(label: 'ফিরে যাও', onPressed: () => Get.back()),
          ] else ...[
            TweenAnimationBuilder<double>(
              tween: Tween(end: controller.index.value / controller.topics.length),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              builder: (context, value, _) => LinearProgressIndicator(value: value),
            ),
            const SizedBox(height: 18),
            LText(
              '${controller.index.value + 1} / ${controller.topics.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            if (isEnglish)
              const Padding(padding: EdgeInsets.only(top: 12), child: LText('বইয়ের নোট বাংলায়')),
            const SizedBox(height: 28),
            AnswerTransition(
              child: SessionQuestion(
                key: ValueKey(controller.current.id),
                controller: controller,
                topic: controller.current,
              ),
            ),
            const SizedBox(height: 24),
            if (controller.revealed.value) ...[
              const LText('কতটা মনে ছিল?'),
              const SizedBox(height: 14),
              for (final v in const [
                ('again', 'পারিনি'),
                ('hint', 'ইঙ্গিত লেগেছে'),
                ('recalled', 'নিজে পেরেছি'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: controller.busy.value ? null : () => controller.rate(v.$1),
                    child: LText(v.$2),
                  ),
                ),
            ],
          ],
        ],
      ),
    ),
  );
}
