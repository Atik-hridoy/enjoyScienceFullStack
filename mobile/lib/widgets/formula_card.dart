import 'formula_figure.dart';
import 'localized_text.dart';
// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../core/models.dart';
import '../core/theme.dart';
import 'primitives.dart';

class FormulaCard extends StatelessWidget {
  const FormulaCard(this.formula, {super.key});
  final Json formula;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LText(
            formula['title'].toString(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: SutroTheme.lavender.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Math.tex(
                formula['latex'].toString(),
                textStyle: TextStyle(fontSize: 22, color: Theme.of(context).colorScheme.onSurface),
                onErrorFallback: (e) => SelectableText(formula['latex'].toString()),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FormulaFigure(
            title: formula['title'].toString(),
            latex: formula['latex'].toString(),
            figureKind: formula['figure']?.toString(),
          ),
          const SizedBox(height: 16),
          ...maps(formula['symbols']).map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 68,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Math.tex(
                        s['symbol'].toString(),
                        textStyle: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        onErrorFallback: (_) => LText(s['symbol'].toString()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LText(
                      (s['unit']?.toString().isNotEmpty ?? false)
                          ? '${s['meaning']} · ${s['unit']}'
                          : '${s['meaning']}',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (strings(formula['conditions']).isNotEmpty) ...[
            const Divider(height: 24),
            LText(
              'কখন ব্যবহার করবে',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            ...strings(formula['conditions']).map(Text.new),
          ],
        ],
      ),
    ),
  );
}
