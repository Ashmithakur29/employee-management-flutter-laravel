// The line above the list: "Showing 8 of 30 employees" and a Clear filters
// button.

import 'package:flutter/material.dart';

class ResultsHeader extends StatelessWidget {
  const ResultsHeader({
    super.key,
    required this.shownCount,
    required this.totalCount,
    required this.isFiltering,
    required this.onClearFilters,
  });

  final int shownCount;
  final int totalCount;
  final bool isFiltering;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String noun = totalCount == 1 ? 'employee' : 'employees';

    return Row(
      children: [
        Expanded(
          // liveRegion: screen readers announce this text every time it
          // changes, so a blind user hears the result of a search.
          child: Semantics(
            liveRegion: true,
            child: Text(
              'Showing $shownCount of $totalCount $noun',
              style: theme.textTheme.titleSmall,
            ),
          ),
        ),
        if (isFiltering)
          TextButton.icon(
            onPressed: onClearFilters,
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: const Text('Clear filters'),
          ),
      ],
    );
  }
}
