// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PageMotion extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween(begin: const Offset(.055, 0), end: Offset.zero).animate(progress),
        child: child,
      ),
    );
  }
}
