// One page of the employee list, as sent by GET /api/employees?page=N.
//
// The server sends 10 employees at a time, plus "meta" numbers that tell the
// app which page this is, how many pages there are, and how many employees
// match the filters in total.

import 'package:employee_management/features/employees/data/models/employee.dart';

class EmployeePage {
  const EmployeePage({
    required this.employees,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  /// The employees on this page (10 at most).
  final List<Employee> employees;

  /// The number of this page (1 = first page).
  final int currentPage;

  /// The number of the last page.
  final int lastPage;

  /// How many employees match the filters, over ALL pages.
  final int total;

  /// True when there is at least one more page to load.
  bool get hasMore => currentPage < lastPage;

  /// Reads { "data": [ ... ], "meta": { "current_page": 1, ... } }.
  factory EmployeePage.fromJson(Map<String, dynamic> json) {
    final items = json['data'] as List<dynamic>;
    final meta = json['meta'] as Map<String, dynamic>;

    return EmployeePage(
      employees: items
          .map((item) => Employee.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: meta['current_page'] as int,
      lastPage: meta['last_page'] as int,
      total: meta['total'] as int,
    );
  }
}
