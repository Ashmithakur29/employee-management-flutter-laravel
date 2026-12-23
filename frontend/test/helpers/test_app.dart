// Helpers to put a single screen on the test "screen" with the real themes.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/theme/app_theme.dart';
import 'package:employee_management/core/theme/theme_controller.dart';

/// Wraps [child] in what every screen needs: MaterialApp with the real
/// light and dark themes, and the ThemeScope used by the theme button.
Widget testApp(Widget child, {ThemeMode themeMode = ThemeMode.light}) {
  return ThemeScope(
    controller: ThemeController(themeMode),
    child: MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: child,
    ),
  );
}

/// Makes the test screen a given size in logical pixels, e.g. a phone
/// (390 x 844) or a tall window that shows every card at once.
void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  // Put the default size back after the test.
  addTearDown(tester.view.reset);
}
