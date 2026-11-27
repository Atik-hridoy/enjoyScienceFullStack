// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:sutro/core/theme.dart';

import 'ui_support.dart';

void main() {
  testWidgets('every bundled formula parses in the mobile math renderer', (tester) async {
    final fixture = UiFixture();
    await tester.runAsync(fixture.init);
    final formulas = await tester.runAsync(fixture.content.formulas);
    final errors = <String>[];
    for (final formula in formulas!) {
      await tester.pumpWidget(
        MaterialApp(
          theme: SutroTheme.build(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Math.tex(
                formula['latex'].toString(),
                onErrorFallback: (e) {
                  errors.add('${formula['formula_id']}: $e');
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: formula['formula_id'].toString());
    }
    expect(errors, isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(fixture.close);
  });
}
