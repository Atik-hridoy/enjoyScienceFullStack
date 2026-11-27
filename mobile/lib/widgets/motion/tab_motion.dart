// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class TabMotion extends StatefulWidget {
  const TabMotion({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override
  State<TabMotion> createState() => _TabMotionState();
}

class _TabMotionState extends State<TabMotion> with SingleTickerProviderStateMixin {
  late final AnimationController motion;
  int? previous;
  @override
  void initState() {
    super.initState();
    motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant TabMotion old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      previous = old.index;
      if (MediaQuery.disableAnimationsOf(context)) {
        motion.value = 1;
      } else {
        motion.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: motion,
      builder: (context, _) {
        final t = reduced ? 1.0 : Curves.easeOutCubic.transform(motion.value);
        final direction = previous == null || widget.index >= previous! ? 1.0 : -1.0;
        return Stack(
          fit: StackFit.expand,
          children: List.generate(widget.children.length, (i) {
            final active = i == widget.index, exiting = i == previous && t < 1;
            return Offstage(
              offstage: !(active || exiting),
              child: HeroMode(
                enabled: active && !reduced,
                child: TickerMode(
                  enabled: active,
                  child: ExcludeSemantics(
                    excluding: !active,
                    child: IgnorePointer(
                      ignoring: !active,
                      child: Opacity(
                        opacity: active
                            ? t
                            : exiting
                            ? 1 - t
                            : 1,
                        child: Transform.translate(
                          key: ValueKey('tab-enter-$i'),
                          offset: Offset(direction * 22 * (active ? 1 - t : -t), 0),
                          child: widget.children[i],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
