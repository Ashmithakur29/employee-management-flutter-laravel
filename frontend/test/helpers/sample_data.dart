// Ready-made test data, shared by all tests.
//
// The five employees cover the cases of the rule (SPEC.md, section 4), with
// the same values the real API would send when "today" is 22 Dec 2026.

import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/data/models/employee_summary.dart';

/// One employee exactly as the API sends it (snake_case JSON).
/// Every value can be changed per test; the defaults are Priya (green).
Map<String, dynamic> employeeJson({
  int id = 1,
  String name = 'Priya Sharma',
  String email = 'priya.sharma@example.com',
  String jobTitle = 'Salon Manager',
  String department = 'Management',
  String joiningDate = '2017-10-22',
  bool isActive = true,
  int yearsOfService = 9,
  bool isHighlighted = true,
}) {
  return {
    'id': id,
    'name': name,
    'email': email,
    'job_title': jobTitle,
    'department': department,
    'joining_date': joiningDate,
    'is_active': isActive,
    'years_of_service': yearsOfService,
    'is_highlighted': isHighlighted,
  };
}

/// Case A: active, 9 years -> green.
final Employee priya = Employee.fromJson(employeeJson());

/// Case B: active, 4 years -> not green yet.
final Employee karan = Employee.fromJson(
  employeeJson(
    id: 2,
    name: 'Karan Malhotra',
    email: 'karan.malhotra@example.com',
    jobTitle: 'Stylist',
    department: 'Hair',
    joiningDate: '2022-01-22',
    yearsOfService: 4,
    isHighlighted: false,
  ),
);

/// Case C: inactive, 8 years -> not green.
final Employee vikram = Employee.fromJson(
  employeeJson(
    id: 3,
    name: 'Vikram Singh',
    email: 'vikram.singh@example.com',
    jobTitle: 'Senior Stylist',
    department: 'Hair',
    joiningDate: '2018-12-22',
    isActive: false,
    yearsOfService: 8,
    isHighlighted: false,
  ),
);

/// Case E: active, exactly 5 years today -> green from tomorrow.
final Employee neha = Employee.fromJson(
  employeeJson(
    id: 4,
    name: 'Neha Gupta',
    email: 'neha.gupta@example.com',
    jobTitle: 'Makeup Artist',
    department: 'Beauty',
    joiningDate: '2021-12-22',
    yearsOfService: 5,
    isHighlighted: false,
  ),
);

/// Case A: active, 6 years -> green.
final Employee ananya = Employee.fromJson(
  employeeJson(
    id: 5,
    name: 'Ananya Iyer',
    email: 'ananya.iyer@example.com',
    jobTitle: 'Spa Therapist',
    department: 'Spa',
    joiningDate: '2020-07-22',
    yearsOfService: 6,
    isHighlighted: true,
  ),
);

/// All five, sorted by name like the API's default.
List<Employee> get sampleEmployees => [ananya, karan, neha, priya, vikram];

/// The summary that matches [sampleEmployees].
const EmployeeSummary sampleSummary = EmployeeSummary(
  total: 5,
  active: 4,
  inactive: 1,
  highlighted: 2,
  highlightAfterYears: 5,
  departments: ['Beauty', 'Hair', 'Management', 'Spa'],
);
