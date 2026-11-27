import 'localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'science_art.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 54});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Sutro',
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: SutroTheme.ink,
        borderRadius: BorderRadius.circular(size * .34),
      ),
      child: LText(
        'সূ',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: 'Heading',
          fontSize: size * .61,
          height: 1.1,
          color: SutroTheme.lime,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class StudyArt extends StatelessWidget {
  const StudyArt({super.key, this.step = 0});
  final int step;
  @override
  Widget build(BuildContext context) => SizedBox(height: 250, child: ScienceArt(variant: step));
}
