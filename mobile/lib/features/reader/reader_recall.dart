// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/localized_text.dart';
import '../../widgets/primitives.dart';
import '../../widgets/motion/answer_transition.dart';
import 'reader_controller.dart';

class ReaderRecall extends StatelessWidget {
  const ReaderRecall(this.c, {super.key});
  final ReaderController c;
  @override
  Widget build(BuildContext context) {
    if (c.topic.questions.isEmpty) {
      return const SizedBox.shrink();
    }
    return SurfaceCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LText(
            c.topic.questions.first['question'].toString(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          AnswerTransition(
            child: !c.answerShown.value
                ? BusyButton(
                    key: const ValueKey('hidden'),
                    label: 'উত্তর দেখাও',
                    onPressed: () => c.answerShown.value = true,
                  )
                : Column(
                    key: const ValueKey('shown'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LText(
                        c.topic.questions.first['answer'].toString(),
                        style: const TextStyle(height: 1.8),
                      ),
                      const Divider(height: 32),
                      const LText('কতটা মনে ছিল?'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            const [
                                  ('again', 'পারিনি'),
                                  ('hint', 'ইঙ্গিত লেগেছে'),
                                  ('recalled', 'নিজে পেরেছি'),
                                ]
                                .map(
                                  (v) => OutlinedButton(
                                    onPressed: c.busy.value || c.rated.value
                                        ? null
                                        : () => c.rate(v.$1),
                                    child: LText(v.$2),
                                  ),
                                )
                                .toList(),
                      ),
                      if (c.rated.value)
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: LText('পরের রিভিশনের সময় রাখা হয়েছে।'),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    ),
  );
  }
}
