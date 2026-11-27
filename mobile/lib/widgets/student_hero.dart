// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'design_bits.dart';

class StudentHero extends StatelessWidget {
  const StudentHero({super.key, this.height = 300});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/student.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(-.45, -.1),
          ),
          const Positioned(
            left: 18,
            bottom: 18,
            child: TagPill('SSC / HSC', color: SutroTheme.paper),
          ),
        ],
      ),
    ),
  );
}
