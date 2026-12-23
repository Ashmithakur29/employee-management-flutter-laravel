// Tests for EmployeeListController: the logic of the Team screen, tested
// without drawing any widget.
//
// Some tests use testWidgets only for its fake clock: tester.pump(duration)
// moves time forward instantly, so the 350 ms search delay can be tested
// without really waiting.

import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/features/employees/logic/employee_list_controller.dart';

import '../../../helpers/fake_employee_repository.dart';

void main() {
  test('loadAll gets the summary and the employees', () async {
    final controller = EmployeeListController(
      repository: FakeEmployeeRepository(),
    );

    await controller.loadAll();

    expect(controller.hasData, isTrue);
    expect(controller.summary!.total, 5);
    expect(controller.employees, hasLength(5));
    expect(controller.isLoading, isFalse);
    expect(controller.errorMessage, isNull);
  });

  test('a failed load shows the error, and refresh can recover', () async {
    final repository = FakeEmployeeRepository()..failWith = 'Server is down';
    final controller = EmployeeListController(repository: repository);

    await controller.loadAll();
    expect(controller.hasData, isFalse);
    expect(controller.errorMessage, 'Server is down');

    repository.failWith = null; // the server is back
    await controller.refresh();

    expect(controller.hasData, isTrue);
    expect(controller.errorMessage, isNull);
  });
}
