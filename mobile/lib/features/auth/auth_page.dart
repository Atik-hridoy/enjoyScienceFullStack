import '../../widgets/language_menu.dart';
import '../../widgets/localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/icons.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../widgets/auth_art.dart';
import '../../widgets/primitives.dart';
import 'auth_controller.dart';

class AuthPage extends GetView<AuthController> {
  const AuthPage(this.mode, {super.key});
  final String mode;
  @override
  String get tag => mode;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(actions: const [LanguageMenu()]),
    body: SafeArea(
      top: false,
      child: PageFrame(
        children: [
          AuthArt(mode: mode),
          const SizedBox(height: 24),
          const SizedBox(height: 10),
          LText(
            controller.title,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          LText(
            mode == 'verify'
                ? '${controller.email.text}-এ পাঠানো ৬ সংখ্যার কোড দাও।'
                : 'ইমেইল দিয়ে তোমার রিভিশনের জায়গাটি নিজের করে নাও।',
          ),
          const SizedBox(height: 30),
          Form(
            key: controller.form,
            child: Column(
              children: [
                if (mode == 'register') ...[
                  _field(
                    'তোমার নাম',
                    controller.name,
                    validator: AuthController.required,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode != 'verify') ...[
                  _field(
                    'ইমেইল',
                    controller.email,
                    validator: AuthController.emailError,
                    keyboard: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode == 'verify') ...[
                  _field(
                    'যাচাই কোড',
                    controller.code,
                    validator: (v) =>
                        RegExp(r'^\d{6}$').hasMatch(v ?? '') ? null : tr('৬ সংখ্যার কোড দাও'),
                    keyboard: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    digits: true,
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode == 'login' || mode == 'register' || controller.resetting) ...[
                  Obx(
                    () => TextFormField(
                      controller: controller.password,
                      obscureText: controller.hidden.value,
                      validator: controller.passwordError,
                      autofillHints: [
                        mode == 'login' ? AutofillHints.password : AutofillHints.newPassword,
                      ],
                      decoration: InputDecoration(
                        labelText: tr(controller.resetting ? 'নতুন পাসওয়ার্ড' : 'পাসওয়ার্ড'),
                        suffixIcon: IconButton(
                          tooltip: tr(
                            controller.hidden.value ? 'পাসওয়ার্ড দেখাও' : 'পাসওয়ার্ড লুকাও',
                          ),
                          onPressed: () => controller.hidden.toggle(),
                          icon: Icon(
                            controller.hidden.value ? SutroIcons.eye : SutroIcons.eyeSlash,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode == 'register' || controller.resetting) ...[
                  Obx(
                    () => TextFormField(
                      controller: controller.confirm,
                      obscureText: controller.hidden.value,
                      validator: (v) =>
                          v == controller.password.text ? null : tr('পাসওয়ার্ড দুটি মেলেনি'),
                      decoration: InputDecoration(labelText: tr('পাসওয়ার্ড আবার দাও')),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode == 'login')
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Get.toNamed('/forgot'),
                      child: const LText('পাসওয়ার্ড ভুলে গেছ?'),
                    ),
                  ),
                Obx(() => InlineMessage(controller.error.value)),
                const SizedBox(height: 8),
                Obx(
                  () => BusyButton(
                    label: controller.action,
                    busy: controller.busy.value,
                    onPressed: controller.submit,
                    icon: SutroIcons.arrowRight,
                  ),
                ),
                if (mode == 'verify')
                  Obx(
                    () => TextButton(
                      onPressed: controller.seconds.value == 0 ? controller.resend : null,
                      child: LText(
                        controller.seconds.value == 0
                            ? 'কোড আবার পাঠাও'
                            : 'আবার পাঠাতে ${controller.seconds.value} সেকেন্ড',
                      ),
                    ),
                  ),
                if (mode == 'login')
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: TextButton(
                      onPressed: () => Get.offNamed('/register'),
                      child: const LText('নতুন এখানে? অ্যাকাউন্ট তৈরি করো'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    ),
  );
  Widget _field(
    String label,
    TextEditingController input, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    List<String>? autofillHints,
    bool digits = false,
  }) => TextFormField(
    controller: input,
    validator: validator,
    keyboardType: keyboard,
    textInputAction: TextInputAction.next,
    autofillHints: autofillHints,
    inputFormatters: digits
        ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)]
        : null,
    decoration: InputDecoration(labelText: tr(label)),
  );
}
