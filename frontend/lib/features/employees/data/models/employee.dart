// The Employee model: the Dart version of one employee sent by the API.
//
// Why a model class instead of using the raw JSON map everywhere?
// - Type safety: name is a String, isActive is a bool, and so on.
// - Typos in field names are caught by the compiler, not at run time.
// - If the API format changes, only this file needs to change.

class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.jobTitle,
    required this.department,
    required this.joiningDate,
    required this.isActive,
    required this.yearsOfService,
    required this.isHighlighted,
  });

  final int id;
  final String name;
  final String email;
  final String jobTitle;
  final String department;
  final DateTime joiningDate;
  final bool isActive;

  /// Completed full years with the organization (calculated by the backend).
  final int yearsOfService;

  /// True when the employee is active AND has more than 5 years of service.
  /// The backend decides this (SPEC.md, section 4). The app only shows it,
  /// so Web, Android and the API can never disagree about the rule.
  final bool isHighlighted;

  /// Builds an Employee from one item of the API's "data" list.
  ///
  /// The API uses snake_case keys (job_title) because that is the PHP and
  /// database style; Dart uses camelCase (jobTitle). This is where the two
  /// styles are translated.
  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      jobTitle: json['job_title'] as String,
      department: json['department'] as String,
      // The API sends dates as text, e.g. "2018-04-12".
      joiningDate: DateTime.parse(json['joining_date'] as String),
      isActive: json['is_active'] as bool,
      yearsOfService: json['years_of_service'] as int,
      isHighlighted: json['is_highlighted'] as bool,
    );
  }
}
