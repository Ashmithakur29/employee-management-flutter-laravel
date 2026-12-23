// The sun / moon button in the app bar that switches light and dark theme.

import 'package:flutter/material.dart';

import 'package:employee_management/core/theme/theme_controller.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // What the user sees right now (light or dark).
    final Brightness shown = Theme.of(context).brightness;
    final bool isDark = shown == Brightness.dark;

    return IconButton(
      // The tooltip is also what screen readers announce for this button.
      tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () => ThemeScope.of(context).toggle(shown),
    );
  }
}
