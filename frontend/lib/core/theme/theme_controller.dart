// Remembers whether the app shows the light or the dark theme, and lets
// any screen switch it.
//
// Two small pieces:
// 1. ThemeController holds the current ThemeMode (system, light or dark).
//    It is a ValueNotifier: when the value changes, everything listening
//    rebuilds (here: the MaterialApp, which then repaints every screen).
// 2. ThemeScope makes that one controller reachable from ANY widget below it
//    with ThemeScope.of(context), without passing it through every
//    constructor. (This is the same idea packages like Provider use.)

import 'package:flutter/material.dart';

class ThemeController extends ValueNotifier<ThemeMode> {
  // Start with ThemeMode.system: follow the device's light/dark setting.
  ThemeController([super.value = ThemeMode.system]);

  /// Switches to the opposite of what is shown right now.
  ///
  /// [shownBrightness] is what the user currently sees. We need it because
  /// in "system" mode the controller alone does not know whether the screen
  /// is light or dark.
  void toggle(Brightness shownBrightness) {
    value = shownBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Finds the ThemeController placed above [context] by StaffBoardApp.
  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'No ThemeScope found. Wrap the app in a ThemeScope.');
    return scope!.notifier!;
  }
}
