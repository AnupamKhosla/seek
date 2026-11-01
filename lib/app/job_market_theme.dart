import 'package:flutter/material.dart';

class JobMarketTheme {
  const JobMarketTheme._();

  // Bootstrap 5.3 semantic colors, adapted to Flutter Material components.
  static const Color _blue = Color(0xFF0D6EFD);
  static const Color _lightInk = Color(0xFF080A0C);
  static const Color _darkInk = Color(0xFFF8F9FA);
  static const Color _lightCanvas = Color(0xFFF8F9FA);
  static const Color _darkCanvas = Color(0xFF171A1D);
  static const Color _darkSurface = Color(0xFF212529);
  static const Color _lightOutline = Color(0xFF6C757D);
  static const Color _darkOutline = Color(0xFF87919B);

  static final ThemeData light = _build(brightness: Brightness.light);
  static final ThemeData dark = _build(brightness: Brightness.dark);

  static Color volumeBackground(BuildContext context, String? volume) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (volume?.toLowerCase()) {
      'low' => dark ? const Color(0xFF051B11) : const Color(0xFFD1E7DD),
      'medium' => dark ? const Color(0xFF332701) : const Color(0xFFFFF3CD),
      'high' => dark ? const Color(0xFF2C0B0E) : const Color(0xFFF8D7DA),
      _ => Theme.of(context).colorScheme.surfaceContainerHighest,
    };
  }

  static Color volumeForeground(BuildContext context, String? volume) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (volume?.toLowerCase()) {
      'low' => dark ? const Color(0xFFD1E7DD) : const Color(0xFF0A3622),
      'medium' => dark ? const Color(0xFFFFF3CD) : const Color(0xFF664D03),
      'high' => dark ? const Color(0xFFF8D7DA) : const Color(0xFF58151C),
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };
  }

  static Color requirementBackground(
    BuildContext context, {
    required bool required,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (required) {
      return dark ? const Color(0xFF332701) : const Color(0xFFFFF3CD);
    }
    return Theme.of(context).colorScheme.surfaceContainerLow;
  }

  static Color requirementForeground(
    BuildContext context, {
    required bool required,
  }) => required
      ? volumeForeground(context, 'medium')
      : Theme.of(context).colorScheme.onSurfaceVariant;

  static ThemeData _build({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final canvas = isDark ? _darkCanvas : _lightCanvas;
    final surface = isDark ? _darkSurface : Colors.white;
    final ink = isDark ? _darkInk : _lightInk;
    final muted = isDark ? const Color(0xFFDEE2E6) : const Color(0xFF495057);
    final primary = isDark ? const Color(0xFF6EA8FE) : const Color(0xFF0B5ED7);
    final outline = isDark ? _darkOutline : _lightOutline;

    final colors =
        ColorScheme.fromSeed(
          seedColor: _blue,
          brightness: brightness,
          surface: surface,
        ).copyWith(
          primary: primary,
          onPrimary: isDark ? const Color(0xFF031633) : Colors.white,
          primaryContainer: isDark
              ? const Color(0xFF031633)
              : const Color(0xFFCFE2FF),
          onPrimaryContainer: isDark
              ? const Color(0xFF9EC5FE)
              : const Color(0xFF084298),
          secondary: muted,
          onSecondary: isDark ? _lightInk : Colors.white,
          secondaryContainer: isDark
              ? const Color(0xFF343A40)
              : const Color(0xFFE9ECEF),
          onSecondaryContainer: ink,
          surface: surface,
          onSurface: ink,
          surfaceContainerLowest: isDark
              ? const Color(0xFF1B1F22)
              : const Color(0xFFFFFFFF),
          surfaceContainerLow: isDark
              ? const Color(0xFF2B3035)
              : const Color(0xFFF8F9FA),
          surfaceContainer: isDark
              ? const Color(0xFF343A40)
              : const Color(0xFFE9ECEF),
          surfaceContainerHigh: isDark
              ? const Color(0xFF3D4349)
              : const Color(0xFFE2E6EA),
          surfaceContainerHighest: isDark
              ? const Color(0xFF454C53)
              : const Color(0xFFDEE2E6),
          onSurfaceVariant: muted,
          outline: outline,
          outlineVariant: isDark
              ? const Color(0xFF87919B)
              : const Color(0xFF6C757D),
          error: isDark ? const Color(0xFFEA868F) : const Color(0xFFB02A37),
          onError: isDark ? _lightInk : _darkInk,
          errorContainer: isDark
              ? const Color(0xFF2C0B0E)
              : const Color(0xFFF8D7DA),
          onErrorContainer: isDark
              ? const Color(0xFFEA868F)
              : const Color(0xFF58151C),
        );

    final textTheme = ThemeData(brightness: brightness, useMaterial3: true)
        .textTheme
        .copyWith(
          bodySmall: TextStyle(fontSize: 14, height: 1.45, color: muted),
          bodyMedium: TextStyle(fontSize: 16, height: 1.45, color: ink),
          bodyLarge: TextStyle(fontSize: 18, height: 1.5, color: ink),
          labelSmall: TextStyle(fontSize: 14, height: 1.35, color: muted),
          labelMedium: TextStyle(fontSize: 15, height: 1.35, color: muted),
          labelLarge: TextStyle(fontSize: 16, height: 1.3, color: ink),
          titleSmall: TextStyle(fontSize: 18, height: 1.3, color: ink),
          titleMedium: TextStyle(fontSize: 20, height: 1.3, color: ink),
          titleLarge: TextStyle(fontSize: 25, height: 1.25, color: ink),
          headlineMedium: TextStyle(fontSize: 30, height: 1.15, color: ink),
          headlineLarge: TextStyle(fontSize: 40, height: 1.1, color: ink),
        )
        .apply(fontFamily: 'Arial');

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Arial',
      colorScheme: colors,
      scaffoldBackgroundColor: canvas,
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: surface,
        toolbarHeight: 68,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: muted, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: primary, width: 2.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerLow,
        selectedColor: colors.primaryContainer,
        disabledColor: colors.surfaceContainerHigh,
        checkmarkColor: colors.onPrimaryContainer,
        labelStyle: TextStyle(color: ink, fontSize: 14),
        secondaryLabelStyle: TextStyle(
          color: colors.onPrimaryContainer,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      ),
      iconTheme: IconThemeData(color: muted),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.24),
        selectionHandleColor: primary,
      ),
      focusColor: primary.withValues(alpha: 0.16),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
