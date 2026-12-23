// The app's own colours (the green highlight, card colours, ...) for the
// light theme AND the dark theme.
//
// Why a ThemeExtension?
// Flutter's ColorScheme has no slot for "highlighted employee green".
// A ThemeExtension adds our own colours to the theme, so a widget can ask
// for them like any other theme colour:
//
//   final colors = StaffBoardColors.of(context);
//   color: colors.highlightBackground
//
// and it automatically gets the light or the dark version. Every text/background
// pair here meets the WCAG AA contrast ratio of 4.5:1 (checked by a test).

import 'package:flutter/material.dart';

@immutable
class StaffBoardColors extends ThemeExtension<StaffBoardColors> {
  const StaffBoardColors({
    required this.highlightBackground,
    required this.highlightAccent,
    required this.onHighlightAccent,
    required this.cardBackground,
    required this.cardBorder,
    required this.inactiveBackground,
    required this.inactiveForeground,
  });

  /// Background of a highlighted card (active and more than 5 years).
  final Color highlightBackground;

  /// Left strip, icon and badge colour of a highlighted card.
  final Color highlightAccent;

  /// Text colour on top of [highlightAccent] (the "5+ years" badge).
  final Color onHighlightAccent;

  /// Background of a normal (not highlighted) card.
  final Color cardBackground;

  /// Border and left strip colour of a normal card.
  final Color cardBorder;

  /// Colours of the "Inactive" label.
  final Color inactiveBackground;
  final Color inactiveForeground;

  /// Colours used by the light theme.
  static const StaffBoardColors light = StaffBoardColors(
    highlightBackground: Color(0xFFC8E6C9), // light green
    highlightAccent: Color(0xFF2E7D32), // dark green
    onHighlightAccent: Colors.white,
    cardBackground: Colors.white,
    cardBorder: Color(0xFFEAEAEC), // light grey
    inactiveBackground: Color(0xFFEEEEEE),
    inactiveForeground: Color(0xFF545454),
  );

  /// Colours used by the dark theme: a deep green background with a light
  /// green accent, so the highlight is still clear on a dark screen.
  static const StaffBoardColors dark = StaffBoardColors(
    highlightBackground: Color(0xFF1E3B24), // deep green
    highlightAccent: Color(0xFF81C784), // light green
    onHighlightAccent: Color(0xFF0B2910), // almost black green
    cardBackground: Color(0xFF1E1E1E),
    cardBorder: Color(0xFF3A3A3A),
    inactiveBackground: Color(0xFF333333),
    inactiveForeground: Color(0xFFD0D0D0),
  );

  /// Short way to read the colours from the current theme.
  static StaffBoardColors of(BuildContext context) {
    return Theme.of(context).extension<StaffBoardColors>()!;
  }

  // The two methods below are required by ThemeExtension.
  // copyWith: make a copy with some colours changed.
  // lerp: blend between two sets of colours, so switching between light and
  // dark theme animates smoothly instead of jumping.

  @override
  StaffBoardColors copyWith({
    Color? highlightBackground,
    Color? highlightAccent,
    Color? onHighlightAccent,
    Color? cardBackground,
    Color? cardBorder,
    Color? inactiveBackground,
    Color? inactiveForeground,
  }) {
    return StaffBoardColors(
      highlightBackground: highlightBackground ?? this.highlightBackground,
      highlightAccent: highlightAccent ?? this.highlightAccent,
      onHighlightAccent: onHighlightAccent ?? this.onHighlightAccent,
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      inactiveBackground: inactiveBackground ?? this.inactiveBackground,
      inactiveForeground: inactiveForeground ?? this.inactiveForeground,
    );
  }

  @override
  StaffBoardColors lerp(StaffBoardColors? other, double t) {
    if (other == null) return this;
    return StaffBoardColors(
      highlightBackground: Color.lerp(
        highlightBackground,
        other.highlightBackground,
        t,
      )!,
      highlightAccent: Color.lerp(highlightAccent, other.highlightAccent, t)!,
      onHighlightAccent: Color.lerp(
        onHighlightAccent,
        other.onHighlightAccent,
        t,
      )!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      inactiveBackground: Color.lerp(
        inactiveBackground,
        other.inactiveBackground,
        t,
      )!,
      inactiveForeground: Color.lerp(
        inactiveForeground,
        other.inactiveForeground,
        t,
      )!,
    );
  }
}
