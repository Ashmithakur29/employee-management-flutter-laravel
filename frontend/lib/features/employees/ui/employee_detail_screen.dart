// The Employee detail screen (SPEC.md, section 6.3): a big avatar, the
// name, status labels, and every detail of one employee.

import 'package:flutter/material.dart';

import 'package:employee_management/core/theme/staffboard_colors.dart';
import 'package:employee_management/core/utils/formatters.dart';
import 'package:employee_management/core/widgets/theme_toggle_button.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';
import 'package:employee_management/features/employees/ui/widgets/employee_avatar.dart';
import 'package:employee_management/features/employees/ui/widgets/status_badges.dart';

// StatelessWidget: this screen only SHOWS data it is given. The employee
// was already loaded by the Team screen, so no new API call is needed.
class EmployeeDetailScreen extends StatelessWidget {
  const EmployeeDetailScreen({super.key, required this.employee});

  /// The employee whose card was tapped on the Team screen.
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The back arrow is added by Flutter automatically.
      appBar: AppBar(
        title: const Text('Employee details'),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      // Scrolls on small phones or with large text, so nothing is cut off.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          // On wide screens (web), keep the content at a readable width.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(employee: employee),
                const SizedBox(height: 24),
                _DetailsCard(employee: employee),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Big avatar, name, job and labels.
class _Header extends StatelessWidget {
  const _Header({required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // The same avatar as on the card, only bigger.
        EmployeeAvatar(employee: employee, size: 96),
        const SizedBox(height: 16),
        Text(
          employee.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          '${employee.jobTitle} · ${employee.department}',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        // "Active"/"Inactive" label, plus the "5+ years" badge when green.
        // Wrap moves them to a new line if they do not fit side by side.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusLabel(isActive: employee.isActive),
            if (employee.isHighlighted) const HighlightBadge(),
          ],
        ),
      ],
    );
  }
}

/// The list of facts: email, department, job title, dates.
class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final colors = StaffBoardColors.of(context);

    // Each row is (icon, label, value). Keeping them in one list means the
    // layout below is written once, not five times.
    final rows = [
      (Icons.mail_outline, 'Email', employee.email),
      (Icons.apartment, 'Department', employee.department),
      (Icons.badge_outlined, 'Job title', employee.jobTitle),
      (Icons.event_outlined, 'Joined', formatDate(employee.joiningDate)),
      (
        Icons.timelapse,
        'Years of service',
        formatYearsOfService(employee.yearsOfService),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          // One ListTile per row: icon on the left, label and value as text.
          for (final (icon, label, value) in rows)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              subtitle: Text(value),
            ),
        ],
      ),
    );
  }
}
