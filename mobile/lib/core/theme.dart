// Stable GetX 4 uses Flutter's Material compatibility types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class SutroTheme {
  static const ink = Color(0xFF18181B);
  static const paper = Color(0xFFF6F3EC);
  static const lavender = Color(0xFFCEC0F1);
  static const lime = Color(0xFFD1E38E);
  static const yellow = Color(0xFFFFD16D);
  static const coral = Color(0xFFF0AB96);
  static ThemeData build(Brightness brightness, {String language = 'bn'}) {
    final english = language == 'en';
    final dark = brightness == Brightness.dark;
    final colors = ColorScheme.fromSeed(seedColor: ink, brightness: brightness).copyWith(
      primary: dark ? lavender : ink,
      onPrimary: dark ? ink : Colors.white,
      surface: dark ? const Color(0xFF17171B) : paper,
      onSurface: dark ? const Color(0xFFF4F1EB) : ink,
      onSurfaceVariant: dark ? const Color(0xFFB9B7C2) : const Color(0xFF6C6B70),
      surfaceContainerLowest: dark ? const Color(0xFF232329) : Colors.white,
      surfaceContainerHighest: dark ? const Color(0xFF34343D) : const Color(0xFFEAE7DF),
      outlineVariant: dark ? const Color(0xFF42424B) : const Color(0xFFE4E1D9),
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      brightness: brightness,
      fontFamily: english ? 'Manrope' : 'Bangla',
    );
    TextStyle heading(double size) => TextStyle(
      fontFamily: english ? 'Manrope' : 'Heading',
      fontFamilyFallback: const ['Bangla', 'Manrope'],
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.18,
      letterSpacing: -.5,
      color: colors.onSurface,
    );
    final text = base.textTheme.apply(
      fontFamily: english ? 'Manrope' : 'Bangla',
      fontFamilyFallback: ['Bangla', 'Manrope'],
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );
    final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(32));
    final input = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: text.copyWith(
        displaySmall: heading(english ? 36 : 40),
        headlineLarge: heading(english ? 32 : 34),
        headlineMedium: heading(30),
        headlineSmall: heading(26),
        titleLarge: heading(22),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.65),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 14, height: 1.6),
        bodySmall: text.bodySmall?.copyWith(fontSize: 12, height: 1.6),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: heading(19),
        toolbarHeight: 68,
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.all(18),
        border: input,
        enabledBorder: input,
        focusedBorder: input.copyWith(borderSide: BorderSide(color: colors.primary, width: 1.5)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: pill,
          textStyle: TextStyle(
            fontFamily: english ? 'Manrope' : 'Bangla',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: pill,
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: colors.onSurface,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.outlineVariant,
        linearMinHeight: 5,
        borderRadius: BorderRadius.circular(20),
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: colors.onSurface,
        collapsedIconColor: colors.onSurface,
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
