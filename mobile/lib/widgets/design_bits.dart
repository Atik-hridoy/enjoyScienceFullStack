import 'localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

class RoundAction extends StatelessWidget {
  const RoundAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: tr(label),
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
      foregroundColor: color != null ? SutroTheme.ink : Theme.of(context).colorScheme.onSurface,
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    icon: Icon(icon, size: 23),
  );
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => LText(
    text,
    style: TextStyle(
      fontFamily: 'Manrope',
      fontFamilyFallback: const ['Bangla'],
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
      color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key, this.color, this.icon});
  final String text;
  final Color? color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: color ?? Colors.white.withValues(alpha: .6),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: SutroTheme.ink),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: LText(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: SutroTheme.ink,
            ),
          ),
        ),
      ],
    ),
  );
}
