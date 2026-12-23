// The Team screen: overview tiles, search and filters, and the employee list
// (SPEC.md, section 6.2).
//
// This file is about LAYOUT only. All data and decisions come from
// EmployeeListController; this screen draws its state and passes user
// actions back to it.
//
// What is shown, step by step:
//   - nothing loaded yet      -> full-page spinner
//   - first load failed       -> full-page error with Retry
//   - loaded                  -> tiles, filters, results header, then:
//       - reload failed       -> error with Retry (in the list area)
//       - no results          -> "No employees match your filters"
//       - results             -> one card per employee

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:employee_management/core/constants/app_strings.dart';
import 'package:employee_management/core/widgets/error_view.dart';
import 'package:employee_management/core/widgets/staffboard_logo.dart';
import 'package:employee_management/core/widgets/theme_toggle_button.dart';
import 'package:employee_management/features/employees/data/employee_repository.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/logic/employee_list_controller.dart';
import 'package:employee_management/features/employees/ui/employee_detail_screen.dart';
import 'package:employee_management/features/employees/ui/widgets/empty_results_view.dart';
import 'package:employee_management/features/employees/ui/widgets/employee_card.dart';
import 'package:employee_management/features/employees/ui/widgets/filter_panel.dart';
import 'package:employee_management/features/employees/ui/widgets/overview_tiles.dart';
import 'package:employee_management/features/employees/ui/widgets/results_header.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key, required this.repository});

  /// Where the data comes from. The real app passes ApiEmployeeRepository;
  /// tests pass a fake one.
  final EmployeeRepository repository;

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  /// On a wide web window, very wide cards are hard to read, so the content
  /// is limited to this width and centred.
  static const double _maxContentWidth = 880;

  late final EmployeeListController _controller = EmployeeListController(
    repository: widget.repository,
  );

  /// The text in the search box (needed to empty it on "Clear filters").
  final TextEditingController _searchText = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Start loading as soon as the screen opens.
    _controller.loadAll();
  }

  @override
  void dispose() {
    // Objects that hold timers or listeners must be disposed, or they keep
    // running after the screen is gone (a memory leak).
    _controller.dispose();
    _searchText.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchText.clear();
    _controller.clearFilters();
  }

  void _openDetails(Employee employee) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EmployeeDetailScreen(employee: employee),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StaffBoardLogo(size: 32),
            SizedBox(width: 10),
            // Flexible + ellipsis: with very large text on a small phone,
            // the name ends in "..." instead of overflowing the app bar
            // (found by the 200% text test).
            Flexible(
              child: Text(AppStrings.appName, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          // Pull-to-refresh is not natural with a mouse, so web users get
          // a button too.
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _controller.refresh,
          ),
          const ThemeToggleButton(),
          const SizedBox(width: 8),
        ],
      ),
      // ListenableBuilder rebuilds the body every time the controller calls
      // notifyListeners().
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final controller = _controller;

    // Nothing loaded yet: full-page spinner, or full-page error.
    if (!controller.hasData) {
      if (controller.errorMessage != null) {
        return ErrorView(
          message: controller.errorMessage!,
          onRetry: controller.refresh,
        );
      }
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading employees'),
      );
    }

    final summary = controller.summary!;

    // Pull down to refresh. It needs something scrollable.
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Side padding grows on wide screens to keep the content centred.
          final double side = math.max(
            16,
            (constraints.maxWidth - _maxContentWidth) / 2,
          );

          // CustomScrollView scrolls the header part and the list together.
          // "Slivers" are its scrollable pieces.
          return CustomScrollView(
            // Lets pull-to-refresh work even when the list is short.
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 16, side, 0),
                sliver: SliverList.list(
                  children: [
                    OverviewTiles(summary: summary),
                    const SizedBox(height: 20),
                    FilterPanel(
                      searchController: _searchText,
                      filters: controller.filters,
                      departments: summary.departments,
                      onSearchChanged: controller.updateSearch,
                      onStatusSelected: controller.selectStatus,
                      onDepartmentSelected: controller.selectDepartment,
                      onSortSelected: controller.selectSort,
                    ),
                    const SizedBox(height: 16),
                    ResultsHeader(
                      shownCount: controller.matchingCount,
                      totalCount: summary.total,
                      isFiltering: controller.filters.isFiltering,
                      onClearFilters: _clearFilters,
                    ),
                    const SizedBox(height: 8),
                    // A thin bar while filters reload. Its space is always
                    // kept, so the list does not jump up and down.
                    SizedBox(
                      height: 4,
                      child: controller.isLoading
                          ? const LinearProgressIndicator()
                          : null,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              _buildResults(side),
            ],
          );
        },
      ),
    );
  }

  /// The part under the header: error, empty message or the cards.
  Widget _buildResults(double side) {
    final controller = _controller;

    if (controller.errorMessage != null) {
      // SliverFillRemaining = take the rest of the screen height.
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorView(
          message: controller.errorMessage!,
          onRetry: controller.refresh,
        ),
      );
    }

    if (controller.employees.isEmpty && !controller.isLoading) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyResultsView(
          isFiltering: controller.filters.isFiltering,
          onClearFilters: _clearFilters,
        ),
      );
    }

    // SliverList.separated only builds the cards that are visible on
    // screen (plus a little extra), so the list stays fast.
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(side, 0, side, 24),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverList.separated(
            itemCount: controller.employees.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              // Infinite scroll: when the LAST loaded card is about to
              // appear, ask for the next 10. It runs after this frame,
              // because the controller may not change state during build.
              // loadMore() ignores repeated calls, so this is safe.
              if (index == controller.employees.length - 1) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => controller.loadMore(),
                );
              }
              final employee = controller.employees[index];
              return EmployeeCard(
                employee: employee,
                onTap: () => _openDetails(employee),
              );
            },
          ),
          SliverToBoxAdapter(child: _buildListFooter()),
        ],
      ),
    );
  }

  /// Under the last card: a small spinner while the next page loads, or a
  /// Try again button when it failed.
  Widget _buildListFooter() {
    final controller = _controller;

    if (controller.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Loading more employees',
          ),
        ),
      );
    }

    if (controller.loadMoreFailed) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: OutlinedButton.icon(
            onPressed: controller.loadMore,
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load more. Try again'),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
