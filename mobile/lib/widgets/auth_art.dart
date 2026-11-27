import 'localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/icons.dart';

import '../core/theme.dart';
import 'brand.dart';

class AuthArt extends StatelessWidget {
  const AuthArt({super.key, required this.mode});
  final String mode;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: mode == 'register' ? SutroTheme.lime : SutroTheme.lavender,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Row(
      children: [
        const BrandMark(size: 52),
        const SizedBox(width: 16),
        const Expanded(
          child: LText(
            'পড়ি। ভাবি। মনে রাখি।',
            style: TextStyle(
              fontFamily: 'Heading',
              fontWeight: FontWeight.w700,
              fontSize: 22,
              color: SutroTheme.ink,
            ),
          ),
        ),
        Icon(
          mode == 'verify' ? SutroIcons.envelopeOpen : SutroIcons.sparkle,
          size: 32,
          color: SutroTheme.ink,
        ),
      ],
    ),
  );
}
