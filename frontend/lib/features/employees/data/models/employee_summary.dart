// The team overview numbers from GET /api/employees/summary
// (SPEC.md, section 5.2). They always count the WHOLE team, not the
// filtered list.

class EmployeeSummary {
  const EmployeeSummary({
    required this.total,
    required this.active,
    required this.inactive,
    required this.highlighted,
    required this.highlightAfterYears,
    required this.departments,
  });

  final int total;
  final int active;
  final int inactive;

  /// How many employees are green (active and more than 5 years).
  final int highlighted;

  /// The "5" of the rule, sent by the backend.
  final int highlightAfterYears;

  /// Every department once, A to Z. Fills the department dropdown.
  final List<String> departments;

  factory EmployeeSummary.fromJson(Map<String, dynamic> json) {
    return EmployeeSummary(
      total: json['total'] as int,
      active: json['active'] as int,
      inactive: json['inactive'] as int,
      highlighted: json['highlighted'] as int,
      highlightAfterYears: json['highlight_after_years'] as int,
      // JSON gives a list of "anything"; List<String>.from checks that
      // every item really is a String.
      departments: List<String>.from(json['departments'] as List<dynamic>),
    );
  }
}
