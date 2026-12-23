// One employee shown as a card in the list.
//
// The main requirement of the exercise lives here:
// if the employee is highlighted (active AND more than 5 years), the card
// gets a GREEN background, a green strip on the left and a "5+ years" badge.

import 'package:flutter/material.dart';

import 'package:employee_management/core/constants/app_strings.dart';
import 'package:employee_management/core/theme/staffboard_colors.dart';
import 'package:employee_management/core/utils/formatters.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/ui/widgets/employee_avatar.dart';
import 'package:employee_management/features/employees/ui/widgets/status_badges.dart';

/// What a screen reader says for one card, as ONE clear sentence, e.g.
/// "Priya Sharma, Salon Manager, Management. Active. Joined 22 Oct 2017,
/// 9 years. Highlighted: active and more than 5 years with the organization."
String employeeSemanticLabel(Employee employee) {
  final buffer = StringBuffer()
    ..write('${employee.name}, ${employee.jobTitle}, ${employee.department}. ')
    ..write(employee.isActive ? 'Active. ' : 'Inactive. ')
    ..write('Joined ${formatDate(employee.joiningDate)}, ')
    ..write('${formatYearsOfService(employee.yearsOfService)}.');
  if (employee.isHighlighted) {
    buffer.write(' Highlighted: ${AppStrings.highlightMeaning.toLowerCase()}.');
  }
  return buffer.toString();
}

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({super.key, required this.employee, this.onTap});

  final Employee employee;

  /// What happens when the card is tapped (opens the detail screen).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = StaffBoardColors.of(context);
    final bool highlighted = employee.isHighlighted;

    // Without this, a screen reader would read the card as many small
    // pieces ("PS", "Priya Sharma", "Salon Manager", ...). excludeSemantics
    // hides those pieces and the label reads it as one sentence instead.
    return Semantics(
      // Each card is its own stop for screen readers.
      container: true,
      button: onTap != null,
      label: employeeSemanticLabel(employee),
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        // Green for highlighted employees, the normal card colour otherwise.
        color: highlighted ? colors.highlightBackground : colors.cardBackground,
        // Material 3 adds a slight tint to card colours. Turning it off keeps
        // the colours exactly as defined in StaffBoardColors.
        surfaceTintColor: Colors.transparent,
        // Cuts the coloured left strip so it follows the rounded corners.
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: highlighted
                ? colors.highlightAccent.withValues(alpha: 0.45)
                : colors.cardBorder,
          ),
        ),
        // InkWell gives the ripple on tap, the hover colour on web and a
        // focus highlight for keyboard users.
        child: InkWell(
          onTap: onTap,
          child: Container(
            // The coloured strip on the left edge of the card.
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: highlighted
                      ? colors.highlightAccent
                      : colors.cardBorder,
                  width: 6,
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EmployeeAvatar(employee: employee),
                const SizedBox(width: 14),
                // Middle: name, job and dates. Expanded = take the free space.
                Expanded(child: _EmployeeDetails(employee: employee)),
                const SizedBox(width: 12),
                // Right: status label, plus the badge when highlighted.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusLabel(isActive: employee.isActive),
                    if (highlighted) ...[
                      const SizedBox(height: 6),
                      const HighlightBadge(),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The text part of the card: name, job title, department and dates.
class _EmployeeDetails extends StatelessWidget {
  const _EmployeeDetails({required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          employee.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${employee.jobTitle} · ${employee.department}',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Joined ${formatDate(employee.joiningDate)} · '
          '${formatYearsOfService(employee.yearsOfService)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
