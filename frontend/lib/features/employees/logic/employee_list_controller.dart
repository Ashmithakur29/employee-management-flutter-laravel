// The "brain" of the Team screen.
//
// It holds everything the screen shows (filters, employees, summary,
// loading, error) and does everything the user asks for (search, filter,
// sort, refresh, load the next page). The screen only draws this state and
// calls these methods.
//
// Paging: the server sends 10 employees at a time. The first 10 appear
// quickly; when the user scrolls near the end, loadMore() fetches the next
// 10 and adds them to the list.
//
// Why a separate controller instead of setState in the screen?
// - The screen file stays about LAYOUT only.
// - The logic can be tested without drawing any widget (see
//   test/features/employees/logic/employee_list_controller_test.dart).
//
// It is a ChangeNotifier: after every change it calls notifyListeners(),
// and the screen (a ListenableBuilder) rebuilds. This is built into Flutter,
// so no state-management package is needed.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:employee_management/features/employees/data/employee_repository.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/data/models/employee_filters.dart';
import 'package:employee_management/features/employees/data/models/employee_page.dart';
import 'package:employee_management/features/employees/data/models/employee_summary.dart';

class EmployeeListController extends ChangeNotifier {
  EmployeeListController({
    required EmployeeRepository repository,
    this.searchDelay = const Duration(milliseconds: 350),
  }) : _repository = repository;

  final EmployeeRepository _repository;

  /// How long to wait after the last key press before searching.
  /// (Debounce: typing "priya" sends ONE request, not five.)
  final Duration searchDelay;

  // ---- State shown by the screen ----------------------------------------

  EmployeeFilters _filters = const EmployeeFilters();
  List<Employee> _employees = const [];
  EmployeeSummary? _summary;
  bool _isLoading = false;
  String? _errorMessage;

  // Paging state.
  int _currentPage = 0;
  int _lastPage = 0;
  int _matchingCount = 0;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;

  EmployeeFilters get filters => _filters;

  /// Every employee loaded so far (page 1 + page 2 + ...).
  List<Employee> get employees => _employees;
  EmployeeSummary? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// How many employees match the filters on the server, over ALL pages.
  int get matchingCount => _matchingCount;

  /// True while the next page is being fetched (a small spinner at the end).
  bool get isLoadingMore => _isLoadingMore;

  /// True when the last "load more" failed (a Try again button at the end).
  bool get loadMoreFailed => _loadMoreFailed;

  /// True when the server has more pages than were loaded.
  bool get hasMore => _currentPage < _lastPage;

  /// False until the first successful load. Before that, the screen shows a
  /// full-page spinner or a full-page error.
  bool get hasData => _summary != null;

  // ---- Internal helpers ---------------------------------------------------

  Timer? _searchTimer;

  /// Every request gets a number. Only the answer to the NEWEST request is
  /// used. Example: the user types "pri" (request 1) and then "priya"
  /// (request 2). If request 1 answers last, its old results are ignored,
  /// so the list never jumps back to an outdated result.
  int _latestRequestId = 0;

  bool _isDisposed = false;

  // ---- Actions ------------------------------------------------------------

  /// Loads the summary AND the employee list together.
  /// Used when the screen opens, on pull-to-refresh, and by Retry.
  Future<void> loadAll() async {
    final int requestId = ++_latestRequestId;
    _setLoading();

    try {
      // Future.wait runs both requests AT THE SAME TIME and waits for both.
      final results = await Future.wait<Object>([
        _repository.fetchSummary(),
        _repository.fetchEmployees(_filters),
      ]);
      if (requestId != _latestRequestId) return; // outdated answer
      _summary = results[0] as EmployeeSummary;
      _showFirstPage(results[1] as EmployeePage);
    } on EmployeeApiException catch (error) {
      if (requestId != _latestRequestId) return;
      _errorMessage = error.message;
    }

    _isLoading = false;
    _notify();
  }

  /// Same as [loadAll]; the name reads better for pull-to-refresh and Retry.
  Future<void> refresh() => loadAll();

  /// Fetches the next page and adds it to the end of the list.
  /// Called by the screen when the user scrolls near the last card.
  /// Does nothing if there is no next page or a load is already running,
  /// so calling it many times while scrolling is safe.
  Future<void> loadMore() async {
    if (!hasMore || _isLoading || _isLoadingMore) return;

    final int requestId = ++_latestRequestId;
    _isLoadingMore = true;
    _loadMoreFailed = false;
    _notify();

    try {
      final page = await _repository.fetchEmployees(
        _filters,
        page: _currentPage + 1,
      );
      // Outdated: the filters changed while this page was loading.
      if (requestId != _latestRequestId) return;
      _employees = [..._employees, ...page.employees];
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      _matchingCount = page.total;
    } on EmployeeApiException {
      if (requestId != _latestRequestId) return;
      // The cards already shown stay; only a Try again button is added.
      _loadMoreFailed = true;
    }

    _isLoadingMore = false;
    _notify();
  }

  /// Called on every key press in the search box.
  /// Waits [searchDelay] after the LAST key press, then searches.
  void updateSearch(String text) {
    _searchTimer?.cancel(); // forget the previous key press
    _searchTimer = Timer(searchDelay, () {
      // Nothing changed (e.g. only a space was added): no need to reload.
      if (text.trim() == _filters.search.trim()) return;
      _applyFilters(_filters.copyWith(search: text));
    });
  }

  void selectStatus(StatusFilter status) {
    if (status == _filters.status) return;
    _applyFilters(_filters.copyWith(status: status));
  }

  void selectDepartment(String? department) {
    if (department == _filters.department) return;
    _applyFilters(_filters.withDepartment(department));
  }

  void selectSort(SortOption sort) {
    if (sort == _filters.sort) return;
    _applyFilters(_filters.copyWith(sort: sort));
  }

  /// Removes search, status and department. The sort order is kept,
  /// because sorting does not hide anyone.
  void clearFilters() {
    _searchTimer?.cancel();
    _applyFilters(EmployeeFilters(sort: _filters.sort));
  }

  // ---- Private ------------------------------------------------------------

  void _applyFilters(EmployeeFilters filters) {
    _filters = filters;
    _loadEmployees();
  }

  /// Reloads only the list from page 1 (the summary does not change when
  /// filtering).
  Future<void> _loadEmployees() async {
    final int requestId = ++_latestRequestId;
    _setLoading();

    try {
      final page = await _repository.fetchEmployees(_filters);
      if (requestId != _latestRequestId) return; // outdated answer
      _showFirstPage(page);
    } on EmployeeApiException catch (error) {
      if (requestId != _latestRequestId) return;
      _errorMessage = error.message;
    }

    _isLoading = false;
    _notify();
  }

  /// Replaces the list with page 1 (after opening, refreshing or filtering).
  void _showFirstPage(EmployeePage page) {
    _employees = page.employees;
    _currentPage = page.currentPage;
    _lastPage = page.lastPage;
    _matchingCount = page.total;
  }

  void _setLoading() {
    _isLoading = true;
    _errorMessage = null;
    // A page that was still loading belongs to the old filters: forget it.
    _isLoadingMore = false;
    _loadMoreFailed = false;
    _notify();
  }

  /// notifyListeners(), but never after dispose(). An answer can arrive
  /// after the user has left the screen; notifying then would crash.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
