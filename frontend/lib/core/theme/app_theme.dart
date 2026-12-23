// The light and dark themes of the whole app, built in one place.
//
// Why: every screen gets the same fonts, shapes and colours from here, so a
// design change (for example rounder corners) is made once, not on every
// screen.

import 'package:flutter/material.dart';

import 'package:employee_management/core/theme/staffboard_colors.dart';

class AppTheme {
  AppTheme._();

  // Brand colours of StaffBoard: black and white, like the Zylu website.
  // Green is NOT a brand colour on purpose: green always means
  // "highlighted employee", so it must never be used for anything else.
  static const Color brandDeep = Color(0xFF111111); // almost black
  static const Color brand = Color(0xFF1B1B1B); // Zylu's main black
  static const Color brandBright = Color(0xFF3A3A3A); // dark grey

  /// The gradient used by the welcome screen and the logo.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandDeep, brand, brandBright],
  );

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  /// Builds one theme. Both themes share this code; only the colours differ.
  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    // One seed colour; Flutter creates a full, matching palette from it
    // (Material 3). "monochrome" keeps it pure black, white and greys, with
    // good contrast in both light and dark mode.
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
    );
    final StaffBoardColors appColors = isDark
        ? StaffBoardColors.dark
        : StaffBoardColors.light;

    // A light grey page in light mode, so the white cards stand out.
    final Color pageBackground = isDark
        ? colorScheme.surface
        : const Color(0xFFF3F3F5);

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBackground,
      // Our own colours (see staffboard_colors.dart).
      extensions: [appColors],
      appBarTheme: AppBarTheme(
        backgroundColor: pageBackground,
        centerTitle: false,
        // A thin shadow appears only when the list scrolls under the bar.
        scrolledUnderElevation: 2,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: appColors.cardBackground,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: appColors.cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(shape: roundedShape),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: roundedShape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: roundedShape),
      ),
    );
  }
}
