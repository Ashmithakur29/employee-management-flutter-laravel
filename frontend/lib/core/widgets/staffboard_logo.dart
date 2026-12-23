// The StaffBoard logo: a rounded square with a "team" icon (three people),
// because the app is about managing a team.
//
// It is built from a Flutter icon instead of an image file, so it is sharp at
// every size and needs no asset. The welcome screen animates the icon in by
// changing [iconProgress].

import 'package:flutter/material.dart';

class StaffBoardLogo extends StatelessWidget {
  const StaffBoardLogo({
    super.key,
    this.size = 40,
    this.iconProgress = 1,
    this.onDarkBackground = false,
  });

  /// Width and height in pixels.
  final double size;

  /// How far the icon has appeared: 0 = hidden, 1 = fully shown.
  final double iconProgress;

  /// On the black welcome screen the square is see-through white instead of
  /// black, so it does not disappear into the background.
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Black square with a white icon in the light theme, and the opposite in
    // the dark theme (primary is black in light mode, white in dark mode).
    final Color squareColor = onDarkBackground
        ? Colors.white.withValues(alpha: 0.16)
        : colors.primary;
    final Color iconColor = onDarkBackground ? Colors.white : colors.onPrimary;

    // The icon may overshoot a little while animating (easeOutBack), so the
    // value is limited for the opacity, which must stay between 0 and 1.
    final double progress = iconProgress.clamp(0.0, 1.2);

    // The logo is decoration: the app name is always written next to it,
    // so screen readers skip the logo itself.
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: squareColor,
          borderRadius: BorderRadius.circular(size * 0.28),
          border: onDarkBackground
              ? Border.all(color: Colors.white.withValues(alpha: 0.35))
              : null,
        ),
        child: Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: 0.5 + 0.5 * progress,
            child: Icon(
              Icons.groups_rounded,
              size: size * 0.62,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}
