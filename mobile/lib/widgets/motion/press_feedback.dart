// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class PressFeedback extends StatefulWidget {
  const PressFeedback({super.key, required this.child, this.enabled = true});
  final Widget child;
  final bool enabled;
  @override
  State<PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<PressFeedback> {
  bool pressed = false;
  void change(bool value) {
    if (mounted && pressed != value) setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) {
        if (widget.enabled) change(true);
      },
      onPointerUp: (_) => change(false),
      onPointerCancel: (_) => change(false),
      child: AnimatedScale(
        scale: !reduced && pressed && widget.enabled ? 0.98 : 1.0,
        duration: reduced ? Duration.zero : const Duration(milliseconds: 130),
        curve: pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
