// A fake EmployeeRepository for tests: answers instantly from a list in
// memory, without any server. Possible because the app depends on the
// EmployeeRepository interface, not on HTTP.

import 'package:employee_management/features/employees/data/employee_repository.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/data/models/employee_filters.dart';
import 'package:employee_management/features/employees/data/models/employee_page.dart';
import 'package:employee_management/features/employees/data/models/employee_summary.dart';

import 'sample_data.dart';

class FakeEmployeeRepository implements EmployeeRepository {
  FakeEmployeeRepository({List<Employee>? employees, EmployeeSummary? summary})
    : employees = employees ?? sampleEmployees,
      summary = summary ?? sampleSummary;

  List<Employee> employees;
  EmployeeSummary summary;

  /// When set, every call fails with this message (like a server that is down).
  String? failWith;

  /// Every filter the app asked for, in order. Tests check this list to see
  /// what the app would have sent to the real API.
  final List<EmployeeFilters> requestedFilters = [];

  @override
  Future<EmployeePage> fetchEmployees(
    EmployeeFilters filters, {
    int page = 1,
  }) async {
    requestedFilters.add(filters);
    if (failWith != null) throw EmployeeApiException(failWith!);

    // A tiny copy of the server's filtering, so screen tests behave like
    // the real app. (Sorting is checked through requestedFilters instead.)
    final String search = filters.search.trim().toLowerCase();
    final matching = employees.where((employee) {
      final bool matchesSearch =
          search.isEmpty ||
          employee.name.toLowerCase().contains(search) ||
          employee.jobTitle.toLowerCase().contains(search);
      final bool matchesStatus = switch (filters.status) {
        StatusFilter.all => true,
        StatusFilter.active => employee.isActive,
        StatusFilter.inactive => !employee.isActive,
        StatusFilter.highlighted => employee.isHighlighted,
      };
      final bool matchesDepartment =
          filters.department == null ||
          employee.department == filters.department;
      return matchesSearch && matchesStatus && matchesDepartment;
    }).toList();

    // The test data is small, so everything fits on one page.
    return EmployeePage(
      employees: matching,
      currentPage: 1,
      lastPage: 1,
      total: matching.length,
    );
  }

  @override
  Future<EmployeeSummary> fetchSummary() async {
    if (failWith != null) throw EmployeeApiException(failWith!);
    return summary;
  }
}
