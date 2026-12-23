// Search box, status chips, department dropdown and sort dropdown.
//
// This widget holds NO state of its own: it shows the current filters it is
// given and reports every user action through the callbacks. The controller
// decides what happens. (This is called a "stateless, controlled" widget.)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:employee_management/features/employees/data/models/employee_filters.dart';

class FilterPanel extends StatelessWidget {
  const FilterPanel({
    super.key,
    required this.searchController,
    required this.filters,
    required this.departments,
    required this.onSearchChanged,
    required this.onStatusSelected,
    required this.onDepartmentSelected,
    required this.onSortSelected,
  });

  /// Holds the text of the search box. Owned by the screen, so the screen
  /// can empty it when "Clear filters" is pressed.
  final TextEditingController searchController;

  final EmployeeFilters filters;
  final List<String> departments;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<StatusFilter> onStatusSelected;
  final ValueChanged<String?> onDepartmentSelected;
  final ValueChanged<SortOption> onSortSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SearchField(controller: searchController, onChanged: onSearchChanged),
        const SizedBox(height: 12),
        // Wrap puts the chips on a new line when they do not fit
        // (small phones, large text).
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in StatusFilter.values)
              ChoiceChip(
                label: Text(status.label),
                selected: filters.status == status,
                onSelected: (_) => onStatusSelected(status),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // Two dropdowns side by side when there is room, else stacked.
        LayoutBuilder(
          builder: (context, constraints) {
            final department = _LabeledDropdown<String?>(
              label: 'Department',
              icon: Icons.apartment,
              value: filters.department,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All departments'),
                ),
                for (final name in departments)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: onDepartmentSelected,
            );
            final sort = _LabeledDropdown<SortOption>(
              label: 'Sort by',
              icon: Icons.sort,
              value: filters.sort,
              items: [
                for (final option in SortOption.values)
                  DropdownMenuItem(value: option, child: Text(option.label)),
              ],
              // A dropdown reports null only when nothing is chosen, which
              // cannot happen here; the check keeps the types happy.
              onChanged: (option) {
                if (option != null) onSortSelected(option);
              },
            );

            if (constraints.maxWidth >= 520) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: department),
                  const SizedBox(width: 12),
                  Expanded(child: sort),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [department, const SizedBox(height: 12), sort],
            );
          },
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the text changes, to show or hide the clear (x) button.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          // The API accepts at most 100 characters (SPEC.md, section 5.1).
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          decoration: InputDecoration(
            labelText: 'Search employees',
            hintText: 'Name, email, job title or department',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        );
      },
    );
  }
}

/// A dropdown that looks like a text field with a label above it.
class _LabeledDropdown<T> extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    // The InputDecorator's label is also read by screen readers, so they
    // say "Department, All departments". (An extra Semantics label here
    // made them say "Department" twice; found while testing on web.)
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
