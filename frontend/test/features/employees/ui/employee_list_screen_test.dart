// Tests for the Team screen with a fake repository (no server needed).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/features/employees/data/models/employee_filters.dart';
import 'package:employee_management/features/employees/ui/employee_list_screen.dart';
import 'package:employee_management/features/employees/ui/widgets/employee_card.dart';

import '../../../helpers/fake_employee_repository.dart';
import '../../../helpers/test_app.dart';

/// Opens the Team screen on a tall window, so all five cards are built.
Future<FakeEmployeeRepository> openTeamScreen(
  WidgetTester tester, {
  FakeEmployeeRepository? repository,
}) async {
  setScreenSize(tester, const Size(1000, 2200));
  final repo = repository ?? FakeEmployeeRepository();
  await tester.pumpWidget(testApp(EmployeeListScreen(repository: repo)));
  await tester.pumpAndSettle(); // wait for data and the count-up animation
  return repo;
}

Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

void main() {
  testWidgets('shows the overview numbers and every employee', (tester) async {
    // Turn on the screen-reader tree, so labels can be searched.
    final semantics = tester.ensureSemantics();
    await openTeamScreen(tester);

    expect(find.bySemanticsLabel('Team size: 5'), findsOneWidget);
    expect(find.bySemanticsLabel('5+ years: 2'), findsOneWidget);
    semantics.dispose();
    expect(find.byType(EmployeeCard), findsNWidgets(5));
    expect(find.text('Showing 5 of 5 employees'), findsOneWidget);
    // No filter is on yet, so there is nothing to clear.
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('the 5+ years chip shows only the green employees', (
    tester,
  ) async {
    final repo = await openTeamScreen(tester);

    await tester.tap(chip('5+ years'));
    await tester.pumpAndSettle();

    expect(repo.requestedFilters.last.status, StatusFilter.highlighted);
    expect(find.byType(EmployeeCard), findsNWidgets(2));
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Ananya Iyer'), findsOneWidget);
    expect(find.text('Showing 2 of 5 employees'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
  });
}
