// The root widget of StaffBoard.
//
// This is the "composition root": the ONE place where the app's objects are
// created and connected:
//   - the repository (where data comes from)
//   - the theme controller (light / dark)
//   - the first screen (Welcome -> Team)
// Tests can pass their own repository and theme controller here, so the
// whole app can be tested without a server.

import 'package:flutter/material.dart';

import 'package:employee_management/core/constants/app_strings.dart';
import 'package:employee_management/core/theme/app_theme.dart';
import 'package:employee_management/core/theme/theme_controller.dart';
import 'package:employee_management/features/employees/data/api_employee_repository.dart';
import 'package:employee_management/features/employees/data/employee_repository.dart';
import 'package:employee_management/features/employees/ui/employee_list_screen.dart';
import 'package:employee_management/features/welcome/welcome_screen.dart';

class StaffBoardApp extends StatefulWidget {
  const StaffBoardApp({super.key, this.repository, this.themeController});

  /// Leave empty in the real app (uses the Laravel API).
  final EmployeeRepository? repository;

  /// Leave empty in the real app (starts with the device's theme).
  final ThemeController? themeController;

  @override
  State<StaffBoardApp> createState() => _StaffBoardAppState();
}

class _StaffBoardAppState extends State<StaffBoardApp> {
  late final EmployeeRepository _repository =
      widget.repository ?? ApiEmployeeRepository();

  late final ThemeController _themeController =
      widget.themeController ?? ThemeController();

  @override
  void dispose() {
    // Only dispose what this widget created itself.
    if (widget.themeController == null) _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ThemeScope makes the theme controller reachable from every screen
    // (used by the light/dark button).
    return ThemeScope(
      controller: _themeController,
      // Rebuild the MaterialApp when the theme mode changes.
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          return MaterialApp(
            title: AppStrings.appName,
            // Hides the red "DEBUG" ribbon in the top-right corner.
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _themeController.value,
            home: WelcomeScreen(
              nextScreen: EmployeeListScreen(repository: _repository),
            ),
          );
        },
      ),
    );
  }
}
