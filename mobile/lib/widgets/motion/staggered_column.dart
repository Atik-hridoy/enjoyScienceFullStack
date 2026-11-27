// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class StaggeredColumn extends StatefulWidget {
  const StaggeredColumn({super.key, required this.children});
  final List<Widget> children;
  @override
  State<StaggeredColumn> createState() => _StaggeredColumnState();
}

class _StaggeredColumnState extends State<StaggeredColumn> with SingleTickerProviderStateMixin {
  late final AnimationController motion;
  @override
  void initState() {
    super.initState();
    motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 440))
      ..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.stop();
      motion.value = 1;
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return Column(children: widget.children);
    return AnimatedBuilder(
      animation: motion,
      builder: (context, _) => Column(
        children: [
          for (var i = 0; i < widget.children.length; i++)
            if (i < 4)
              Builder(
                builder: (context) {
                  final t = Interval(
                    i * .09,
                    1,
                    curve: Curves.easeOutCubic,
                  ).transform(motion.value);
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - t)),
                      child: widget.children[i],
                    ),
                  );
                },
              )
            else
              widget.children[i],
        ],
      ),
    );
  }
}
