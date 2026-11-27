import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/icons.dart';
import 'package:get/get.dart';

import '../../widgets/formula_card.dart';
import '../../widgets/primitives.dart';
import 'formulas_controller.dart';

class FormulasPage extends GetView<FormulasController> {
  const FormulasPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const LText('সূত্র ও শর্ত')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: TextField(
            onChanged: (v) => controller.query.value = v,
            decoration: InputDecoration(
              prefixIcon: Icon(SutroIcons.magnifyingGlass),
              hintText: tr('সূত্রের নাম খুঁজো'),
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.loading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.error.isNotEmpty) {
              return InlineMessage(controller.error.value);
            }
            final items = controller.filtered;
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.isEmpty ? 1 : items.length,
              itemBuilder: (_, i) => items.isEmpty
                  ? const EmptyPanel(
                      title: 'কোনো সূত্র পাওয়া যায়নি',
                      body: 'নামের ছোট অংশ দিয়ে চেষ্টা করো।',
                    )
                  : FormulaCard(items[i]),
            );
          }),
        ),
      ],
    ),
  );
}
