import 'package:flutter/material.dart';

/// Only for the name of the app: it has no other letters. Its T is the one of
/// the icon.
const String logoFont = 'TappitasLogo';
const String titleFont = 'InterTight';
const String textFont = 'Inter';

const _textTheme = TextTheme(
  headlineSmall: TextStyle(
      fontFamily: titleFont, fontWeight: FontWeight.w700, letterSpacing: -.4),
  titleLarge: TextStyle(
      fontFamily: titleFont, fontWeight: FontWeight.w600, letterSpacing: -.3),
  titleMedium: TextStyle(
      fontFamily: titleFont, fontWeight: FontWeight.w600, letterSpacing: -.2),
  titleSmall: TextStyle(
      fontFamily: titleFont, fontWeight: FontWeight.w600, letterSpacing: 0),
  // Material spaces the letters more than this font needs.
  bodyLarge: TextStyle(fontFamily: textFont, letterSpacing: 0),
  bodyMedium: TextStyle(fontFamily: textFont, letterSpacing: 0),
  bodySmall: TextStyle(fontFamily: textFont, letterSpacing: 0),
  labelLarge: TextStyle(fontFamily: textFont, letterSpacing: 0),
);

ThemeData buildTheme(Brightness brightness) {
  final light = brightness == Brightness.light;

  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFB4690E),
    brightness: brightness,
  ).copyWith(
    primary: light ? const Color(0xFF9A5308) : const Color(0xFFE5A84B),
    onPrimary: light ? Colors.white : const Color(0xFF2B1A08),
    primaryContainer: light ? const Color(0xFFF6DDB5) : const Color(0xFF5A3A12),
    onPrimaryContainer:
        light ? const Color(0xFF40240A) : const Color(0xFFFBE3BE),
    secondaryContainer:
        light ? const Color(0xFFF1E1C6) : const Color(0xFF46341F),
    onSecondaryContainer:
        light ? const Color(0xFF40240A) : const Color(0xFFF3E3CB),
    surface: light ? const Color(0xFFFCF7EE) : const Color(0xFF1C1611),
    onSurface: light ? const Color(0xFF33241A) : const Color(0xFFF1E7DA),
    onSurfaceVariant: light ? const Color(0xFF6F5B4B) : const Color(0xFFC5B4A1),
    surfaceContainerLow:
        light ? const Color(0xFFF7EFE1) : const Color(0xFF251D16),
    surfaceContainer: light ? const Color(0xFFF4EADA) : const Color(0xFF2A2119),
    surfaceContainerHigh:
        light ? const Color(0xFFF1E6D3) : const Color(0xFF32281F),
    surfaceContainerHighest:
        light ? const Color(0xFFEBDDC7) : const Color(0xFF3C3026),
    outline: light ? const Color(0xFF8F7965) : const Color(0xFF9C8976),
    outlineVariant: light ? const Color(0xFFE2D3BD) : const Color(0xFF483A2D),
    surfaceTint: Colors.transparent,
  );

  // Underline, so that the label stays inside the filled field.
  final fieldBorder = UnderlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );

  return ThemeData(
    fontFamily: textFont,
    textTheme: _textTheme,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: titleFont,
        fontSize: 21,
        fontWeight: FontWeight.w600,
        letterSpacing: -.3,
        color: scheme.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surface,
      selectedColor: scheme.primaryContainer,
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
