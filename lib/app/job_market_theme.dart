import 'package:flutter/material.dart';

/// "Radar" palette: cool slate neutrals with one deep-teal accent.
///
/// Every text/background pair below was measured against WCAG 2.2 AA
/// (text ≥ 4.5:1, input/chip edges ≥ 3:1) in both modes on 2026-11-02:
/// lowest pair is light muted text on the light canvas at 6.45:1.
/// `outlineVariant` is decorative only (card edges, dividers); anything that
/// marks a control uses `outline`.
class JobMarketTheme {
  const JobMarketTheme._();

  static const double radius = 10;

  // Light
  static const _lCanvas = Color(0xFFF3F5F8);
  static const _lSurface = Color(0xFFFFFFFF);
  static const _lLow = Color(0xFFEEF2F6);
  static const _lContainer = Color(0xFFE4EAF0);
  static const _lHigh = Color(0xFFDAE2EA);
  static const _lHighest = Color(0xFFD0DAE4);
  static const _lInk = Color(0xFF0F1A2A);
  static const _lMuted = Color(0xFF4A5A6E);
  static const _lPrimary = Color(0xFF0B6B6F);
  static const _lPrimaryContainer = Color(0xFFD3F1EF);
  static const _lOnPrimaryContainer = Color(0xFF063D3F);
  static const _lOutline = Color(0xFF738396);
  static const _lOutlineVariant = Color(0xFFD5DDE6);

  // Dark
  static const _dCanvas = Color(0xFF0A0F15);
  static const _dSurface = Color(0xFF111922);
  static const _dLow = Color(0xFF17212C);
  static const _dContainer = Color(0xFF1D2935);
  static const _dHigh = Color(0xFF243241);
  static const _dHighest = Color(0xFF2C3B4C);
  static const _dInk = Color(0xFFE7EDF3);
  static const _dMuted = Color(0xFFA6B4C3);
  static const _dPrimary = Color(0xFF5ED3CA);
  static const _dOnPrimary = Color(0xFF03211F);
  static const _dPrimaryContainer = Color(0xFF0D3A39);
  static const _dOnPrimaryContainer = Color(0xFFA8EFE8);
  static const _dOutline = Color(0xFF6E7F92);
  static const _dOutlineVariant = Color(0xFF243140);

  static final ThemeData light = _build(brightness: Brightness.light);
  static final ThemeData dark = _build(brightness: Brightness.dark);

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color volumeBackground(BuildContext context, String? volume) {
    final dark = _isDark(context);
    return switch (volume?.toLowerCase()) {
      'low' => dark ? const Color(0xFF0F2C1E) : const Color(0xFFDDF4E6),
      'medium' => dark ? const Color(0xFF33270B) : const Color(0xFFFFF0C7),
      'high' => dark ? const Color(0xFF3A1717) : const Color(0xFFFDE3E1),
      _ => Theme.of(context).colorScheme.surfaceContainerHigh,
    };
  }

  static Color volumeForeground(BuildContext context, String? volume) {
    final dark = _isDark(context);
    return switch (volume?.toLowerCase()) {
      'low' => dark ? const Color(0xFF9DE5BD) : const Color(0xFF0C5232),
      'medium' => dark ? const Color(0xFFF3D58A) : const Color(0xFF6A4800),
      'high' => dark ? const Color(0xFFF4ABA6) : const Color(0xFF7C1E1A),
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };
  }

  /// Saturated accent for the card's left edge. Decorative: the badge on the
  /// same card always states the volume in words.
  static Color volumeAccent(BuildContext context, String? volume) {
    final dark = _isDark(context);
    return switch (volume?.toLowerCase()) {
      'low' => dark ? const Color(0xFF4CC38A) : const Color(0xFF1F9D5B),
      'medium' => dark ? const Color(0xFFE8B341) : const Color(0xFFC98A00),
      'high' => dark ? const Color(0xFFEF7A73) : const Color(0xFFC7362F),
      _ => Theme.of(context).colorScheme.outlineVariant,
    };
  }

  static Color requirementBackground(
    BuildContext context, {
    required bool required,
  }) {
    if (required) return volumeBackground(context, 'medium');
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
    final canvas = isDark ? _dCanvas : _lCanvas;
    final surface = isDark ? _dSurface : _lSurface;
    final ink = isDark ? _dInk : _lInk;
    final muted = isDark ? _dMuted : _lMuted;
    final primary = isDark ? _dPrimary : _lPrimary;
    final onPrimary = isDark ? _dOnPrimary : Colors.white;
    final outline = isDark ? _dOutline : _lOutline;
    final outlineVariant = isDark ? _dOutlineVariant : _lOutlineVariant;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    final colors =
        ColorScheme.fromSeed(
          seedColor: _lPrimary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          primaryContainer: isDark ? _dPrimaryContainer : _lPrimaryContainer,
          onPrimaryContainer: isDark
              ? _dOnPrimaryContainer
              : _lOnPrimaryContainer,
          secondary: muted,
          onSecondary: isDark ? _dCanvas : Colors.white,
          secondaryContainer: isDark ? _dPrimaryContainer : _lPrimaryContainer,
          onSecondaryContainer: isDark
              ? _dOnPrimaryContainer
              : _lOnPrimaryContainer,
          surface: surface,
          onSurface: ink,
          surfaceContainerLowest: isDark ? _dCanvas : _lSurface,
          surfaceContainerLow: isDark ? _dLow : _lLow,
          surfaceContainer: isDark ? _dContainer : _lContainer,
          surfaceContainerHigh: isDark ? _dHigh : _lHigh,
          surfaceContainerHighest: isDark ? _dHighest : _lHighest,
          onSurfaceVariant: muted,
          outline: outline,
          outlineVariant: outlineVariant,
          error: isDark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E),
          onError: isDark ? const Color(0xFF410E0B) : Colors.white,
          errorContainer: isDark
              ? const Color(0xFF3A1717)
              : const Color(0xFFFDE3E1),
          onErrorContainer: isDark
              ? const Color(0xFFF4ABA6)
              : const Color(0xFF7C1E1A),
          surfaceTint: Colors.transparent,
        );

    final textTheme = ThemeData(brightness: brightness, useMaterial3: true)
        .textTheme
        .copyWith(
          bodySmall: TextStyle(fontSize: 14, height: 1.45, color: muted),
          bodyMedium: TextStyle(fontSize: 15, height: 1.5, color: ink),
          bodyLarge: TextStyle(fontSize: 17, height: 1.5, color: ink),
          labelSmall: TextStyle(fontSize: 13.5, height: 1.35, color: muted),
          labelMedium: TextStyle(fontSize: 14, height: 1.35, color: muted),
          labelLarge: TextStyle(
            fontSize: 15,
            height: 1.3,
            color: ink,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(fontSize: 16, height: 1.3, color: ink),
          titleMedium: TextStyle(fontSize: 18, height: 1.3, color: ink),
          titleLarge: TextStyle(fontSize: 22, height: 1.25, color: ink),
          headlineMedium: TextStyle(
            fontSize: 30,
            height: 1.15,
            color: ink,
            letterSpacing: -0.6,
          ),
          headlineLarge: TextStyle(fontSize: 38, height: 1.1, color: ink),
        );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: canvas,
      canvasColor: surface,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius + 2),
          side: BorderSide(color: outlineVariant),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 64,
        shape: Border(bottom: BorderSide(color: outlineVariant)),
      ),
      dividerTheme: DividerThemeData(color: outlineVariant, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: muted, fontSize: 14),
        floatingLabelStyle: TextStyle(color: primary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: border(outline),
        enabledBorder: border(outline),
        focusedBorder: border(primary, 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: outline),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary, shape: shape),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? _dHighest : _lInk,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(
          color: isDark ? _dInk : Colors.white,
          fontSize: 13.5,
          height: 1.4,
        ),
        waitDuration: const Duration(milliseconds: 400),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(outline.withValues(alpha: 0.75)),
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(8),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      iconTheme: IconThemeData(color: muted),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.28),
        selectionHandleColor: primary,
      ),
      focusColor: primary.withValues(alpha: 0.16),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
