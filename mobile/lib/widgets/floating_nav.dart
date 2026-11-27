// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import 'localized_text.dart';

class FloatingNav extends StatelessWidget {
  const FloatingNav({super.key, required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;
  static const labels = ['আজ', 'বই', 'রিভিশন', 'প্রোফাইল'];
  static const icons = [
    SutroIcons.house,
    SutroIcons.books,
    SutroIcons.arrowCounterClockwise,
    SutroIcons.user,
  ];
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme, reduced = MediaQuery.disableAnimationsOf(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 440),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: c.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            AnimatedPositioned(
              duration: reduced ? Duration.zero : const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              left: selected * box.maxWidth / 4,
              top: 0,
              bottom: 0,
              width: box.maxWidth / 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SutroTheme.ink,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
            Row(
              children: List.generate(
                4,
                (i) => Expanded(
                  child: _Destination(
                    label: labels[i],
                    icon: icons[i],
                    selected: selected == i,
                    onSelect: () {
                      if (i != selected) HapticFeedback.selectionClick();
                      onSelect(i);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelect,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelect;
  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Theme.of(context).colorScheme.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      label: tr(label),
      child: Tooltip(
        message: tr(label),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onSelect,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.05 : 1,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: Icon(icon, size: 22, color: color),
                    ),
                    const SizedBox(height: 5),
                    LText(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
