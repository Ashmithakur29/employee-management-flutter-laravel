// Two small rounded labels used on cards and on the detail screen:
//   StatusLabel:    "Active" or "Inactive"
//   HighlightBadge: "5+ years" (only on highlighted employees)

import 'package:flutter/material.dart';

import 'package:employee_management/core/constants/app_strings.dart';
import 'package:employee_management/core/theme/staffboard_colors.dart';

class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = StaffBoardColors.of(context);

    // "Active" uses the brand colour, not green, so it is never confused
    // with the green highlight.
    return _Pill(
      background: isActive
          ? colorScheme.primaryContainer
          : colors.inactiveBackground,
      foreground: isActive
          ? colorScheme.onPrimaryContainer
          : colors.inactiveForeground,
      text: isActive ? 'Active' : 'Inactive',
    );
  }
}

/// Colour is never the ONLY signal (accessibility): highlighted cards are
/// green AND carry this badge with an icon and text.
class HighlightBadge extends StatelessWidget {
  const HighlightBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = StaffBoardColors.of(context);

    return _Pill(
      background: colors.highlightAccent,
      foreground: colors.onHighlightAccent,
      icon: Icons.verified,
      text: AppStrings.highlightBadge,
    );
  }
}

/// The shared rounded shape of both labels.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.background,
    required this.foreground,
    required this.text,
    this.icon,
  });

  final Color background;
  final Color foreground;
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
