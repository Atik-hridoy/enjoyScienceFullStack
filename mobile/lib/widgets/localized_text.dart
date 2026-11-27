// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/localization.dart';
export '../core/localization.dart';

/// Interface copy is translated locally; unmatched textbook text keeps its language.
class LText extends StatelessWidget {
  const LText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.textScaler,
    this.softWrap,
    this.semanticsLabel,
  });
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final bool? softWrap;
  final String? semanticsLabel;
  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final resolved = isEnglish && style?.fontFamily == 'Heading'
        ? style?.copyWith(fontFamily: 'Manrope', fontFamilyFallback: ['Bangla'])
        : style;
    return Text(
      tr(data),
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textScaler: textScaler,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel == null ? null : tr(semanticsLabel!),
    );
  }
}
