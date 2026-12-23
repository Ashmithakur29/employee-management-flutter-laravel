// The "contract" for getting employee data.
//
// Why an abstract class?
// The rest of the app (controller, screens) only knows THIS interface, not
// HTTP, URLs or JSON. That gives two big benefits:
// 1. Tests can use a fake repository that answers instantly, with no server.
// 2. The data source could change later (cache, offline storage, GraphQL)
//    without touching a single screen.
// The real implementation is ApiEmployeeRepository.

import 'package:employee_management/features/employees/data/models/employee_filters.dart';
import 'package:employee_management/features/employees/data/models/employee_page.dart';
import 'package:employee_management/features/employees/data/models/employee_summary.dart';

abstract class EmployeeRepository {
  /// One page (10 employees) of those that match [filters], in the order
  /// the server sorted them. [page] starts at 1.
  /// Throws [EmployeeApiException] when something goes wrong.
  Future<EmployeePage> fetchEmployees(EmployeeFilters filters, {int page = 1});

  /// Team overview numbers (always for the whole team).
  /// Throws [EmployeeApiException] when something goes wrong.
  Future<EmployeeSummary> fetchSummary();
}

/// The only error type the rest of the app has to handle.
/// It carries a readable message that can be shown to the user directly.
class EmployeeApiException implements Exception {
  const EmployeeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
