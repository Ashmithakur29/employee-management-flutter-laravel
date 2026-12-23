// The four overview tiles at the top of the Team screen:
// Team size, Active now, 5+ years (green) and Departments.
//
// They show the WHOLE team (from the summary endpoint), so they stay the
// same while the user filters the list below.

import 'package:flutter/material.dart';

import 'package:employee_management/core/theme/staffboard_colors.dart';
import 'package:employee_management/features/employees/data/models/employee_summary.dart';

class OverviewTiles extends StatelessWidget {
  const OverviewTiles({super.key, required this.summary});

  final EmployeeSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = StaffBoardColors.of(context);

    final tiles = [
      _OverviewTile(
        label: 'Team size',
        value: summary.total,
        icon: Icons.groups_outlined,
      ),
      _OverviewTile(
        label: 'Active now',
        value: summary.active,
        icon: Icons.person_outline,
      ),
      _OverviewTile(
        label: '${summary.highlightAfterYears}+ years',
        value: summary.highlighted,
        icon: Icons.verified,
        // The green tile uses exactly the colours of a highlighted card.
        background: colors.highlightBackground,
        accent: colors.highlightAccent,
      ),
      _OverviewTile(
        label: 'Departments',
        value: summary.departments.length,
        icon: Icons.apartment,
      ),
    ];

    // LayoutBuilder tells us how much width we have:
    // wide (tablet, web) -> 4 tiles in one row; narrow (phone) -> 2 x 2.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return _TileRow(tiles: tiles);
        }
        return Column(
          children: [
            _TileRow(tiles: tiles.sublist(0, 2)),
            const SizedBox(height: 12),
            _TileRow(tiles: tiles.sublist(2)),
          ],
        );
      },
    );
  }
}

/// Puts tiles side by side with equal width AND equal height.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight + stretch makes every tile as tall as the tallest one,
    // even when a label wraps onto two lines with large text.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );
  }
}

class _OverviewTile extends StatelessWidget {
  const _OverviewTile({
    required this.label,
    required this.value,
    required this.icon,
    this.background,
    this.accent,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color? background;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = StaffBoardColors.of(context);
    final Color iconColor = accent ?? theme.colorScheme.primary;

    // Screen readers hear "Team size: 30" once, not the icon and two texts.
    // container: true makes each tile its own stop for screen readers,
    // instead of being merged with its neighbours into one long sentence.
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background ?? colors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: accent?.withValues(alpha: 0.45) ?? colors.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(height: 8),
            _CountUpText(
              value: value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Shows a number that counts up from 0 the first time it appears.
/// With "reduce motion" switched on, the final number is shown at once.
class _CountUpText extends StatelessWidget {
  const _CountUpText({required this.value, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, shownValue, _) => Text('$shownValue', style: style),
    );
  }
}
