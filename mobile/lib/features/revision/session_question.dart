// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/models.dart';
import '../../widgets/localized_text.dart';
import '../../widgets/primitives.dart';
import '../../widgets/motion/answer_transition.dart';
import 'session_controller.dart';

class SessionQuestion extends StatelessWidget {
  const SessionQuestion({super.key, required this.controller, required this.topic});
  final SessionController controller;
  final Topic topic;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LText(topic.title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 24),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LText('বই না দেখে বলো'),
            const SizedBox(height: 18),
            LText(
              topic.questions.first['question'].toString(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 24),
            Obx(
              () => AnswerTransition(
                child: controller.revealed.value
                    ? Column(
                        key: const ValueKey('answer'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(),
                          const SizedBox(height: 16),
                          LText(
                            topic.questions.first['answer'].toString(),
                            style: const TextStyle(fontSize: 17, height: 1.8),
                          ),
                          const SizedBox(height: 16),
                          LText(topic.cue),
                        ],
                      )
                    : BusyButton(
                        key: const ValueKey('question'),
                        label: 'উত্তর দেখাও',
                        onPressed: () => controller.revealed.value = true,
                      ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
