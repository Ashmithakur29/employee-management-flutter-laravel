// Shown when the list is empty: either nobody matches the filters, or the
// database has no employees at all.

import 'package:flutter/material.dart';

class EmptyResultsView extends StatelessWidget {
  const EmptyResultsView({
    super.key,
    required this.isFiltering,
    required this.onClearFilters,
  });

  /// True when filters are on, so clearing them could bring results back.
  final bool isFiltering;

  /// Called when the user presses "Clear filters".
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // A different icon and text for "no match" and "no data".
            Icon(
              isFiltering ? Icons.search_off : Icons.people_outline,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              isFiltering
                  ? 'No employees match your filters'
                  : 'No employees found',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            // A way out is shown only when filters are on: clearing them
            // brings the full list back.
            if (isFiltering) ...[
              const SizedBox(height: 8),
              const Text(
                'Try a different search, or clear the filters.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
