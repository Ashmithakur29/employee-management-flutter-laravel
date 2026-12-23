// Tests for EmployeeCard: the main requirement of the exercise.
// Green (with a badge) ONLY when the API says is_highlighted = true.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/theme/staffboard_colors.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/ui/widgets/employee_card.dart';

import '../../../helpers/sample_data.dart';
import '../../../helpers/test_app.dart';

Future<void> pumpCard(
  WidgetTester tester,
  Employee employee, {
  ThemeMode themeMode = ThemeMode.light,
  VoidCallback? onTap,
}) {
  return tester.pumpWidget(
    testApp(
      Scaffold(
        body: EmployeeCard(employee: employee, onTap: onTap),
      ),
      themeMode: themeMode,
    ),
  );
}

Color? cardColor(WidgetTester tester) =>
    tester.widget<Card>(find.byType(Card)).color;

void main() {
  testWidgets('a highlighted employee gets the green card and the badge', (
    tester,
  ) async {
    await pumpCard(tester, priya);

    expect(cardColor(tester), StaffBoardColors.light.highlightBackground);
    expect(find.text('5+ years'), findsOneWidget);
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Salon Manager · Management'), findsOneWidget);
    expect(find.text('Joined 22 Oct 2017 · 9 years'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('a non-highlighted employee gets a normal card, no badge', (
    tester,
  ) async {
    await pumpCard(tester, karan);

    expect(cardColor(tester), StaffBoardColors.light.cardBackground);
    expect(find.text('5+ years'), findsNothing);
  });

  testWidgets('inactive with more than 5 years is NOT green (case C)', (
    tester,
  ) async {
    await pumpCard(tester, vikram);

    expect(cardColor(tester), StaffBoardColors.light.cardBackground);
    expect(find.text('Inactive'), findsOneWidget);
  });
}
