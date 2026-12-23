// What the user is searching for / filtering by / sorting by on the Team
// screen, and how that becomes the API's query parameters
// (SPEC.md, section 5.1).

/// The status chips: All, Active, Inactive, 5+ years.
enum StatusFilter {
  all('All', 'all'),
  active('Active', 'active'),
  inactive('Inactive', 'inactive'),
  highlighted('5+ years', 'highlighted');

  const StatusFilter(this.label, this.apiValue);

  /// Text on the chip.
  final String label;

  /// Value sent to the API as ?status=...
  final String apiValue;
}

/// The "Sort by" choices. Each one is a sort column + a direction.
enum SortOption {
  nameAsc('Name (A to Z)', 'name', 'asc'),
  nameDesc('Name (Z to A)', 'name', 'desc'),
  // The OLDEST joining date first means the longest serving people first.
  longestServing('Longest serving', 'joining_date', 'asc'),
  newestJoiners('Newest joiners', 'joining_date', 'desc');

  const SortOption(this.label, this.column, this.direction);

  final String label;
  final String column;
  final String direction;
}

/// All the user's choices together.
///
/// It is immutable (all fields are final): to change a filter we create a
/// NEW EmployeeFilters with copyWith(). This makes it easy to compare old
/// and new filters and avoids changes happening "behind our back".
class EmployeeFilters {
  const EmployeeFilters({
    this.search = '',
    this.status = StatusFilter.all,
    this.department,
    this.sort = SortOption.nameAsc,
  });

  final String search;
  final StatusFilter status;

  /// null means "All departments".
  final String? department;

  final SortOption sort;

  /// True when something hides part of the team. Sorting does not hide
  /// anyone, so it does not count.
  bool get isFiltering =>
      search.trim().isNotEmpty ||
      status != StatusFilter.all ||
      department != null;

  /// A copy with some values changed, e.g. filters.copyWith(status: ...).
  EmployeeFilters copyWith({
    String? search,
    StatusFilter? status,
    SortOption? sort,
  }) {
    return EmployeeFilters(
      search: search ?? this.search,
      status: status ?? this.status,
      department: department,
      sort: sort ?? this.sort,
    );
  }

  /// A copy with a different department.
  ///
  /// Separate from copyWith because null is a real choice here
  /// ("All departments"), and copyWith treats null as "keep the old value".
  EmployeeFilters withDepartment(String? department) {
    return EmployeeFilters(
      search: search,
      status: status,
      department: department,
      sort: sort,
    );
  }

  /// The query parameters for GET /api/employees.
  /// Default values are left out, so "no filters" gives a plain URL.
  Map<String, String> toQueryParameters() {
    final parameters = <String, String>{};

    final String text = search.trim();
    if (text.isNotEmpty) parameters['search'] = text;

    if (status != StatusFilter.all) parameters['status'] = status.apiValue;

    if (department != null) parameters['department'] = department!;

    if (sort != SortOption.nameAsc) {
      parameters['sort'] = sort.column;
      parameters['direction'] = sort.direction;
    }

    return parameters;
  }
}
