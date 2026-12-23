// A round avatar with the employee's initials, e.g. "PS" for Priya Sharma.
//
// The same avatar appears on the card and on the detail screen. A Hero
// widget with the same tag on both screens makes Flutter "fly" the avatar
// from the card to the detail screen when it opens.

import 'package:flutter/material.dart';

import 'package:employee_management/core/utils/formatters.dart';
import 'package:employee_management/features/employees/data/models/employee.dart';

class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({super.key, required this.employee, this.size = 48});

  final Employee employee;
  final double size;

  // Soft background + dark text pairs. No green on purpose: green is
  // reserved for the highlight. Every pair has a contrast above 4.5:1.
  static const List<(Color background, Color text)> _palette = [
    (Color(0xFFE0E7FF), Color(0xFF3730A3)), // indigo
    (Color(0xFFFCE7F3), Color(0xFF9D174D)), // pink
    (Color(0xFFFEF3C7), Color(0xFF92400E)), // amber
    (Color(0xFFE0F2FE), Color(0xFF075985)), // sky blue
    (Color(0xFFF3E8FF), Color(0xFF6B21A8)), // purple
    (Color(0xFFFFE4E6), Color(0xFF9F1239)), // rose
  ];

  /// Tag shared by the card and the detail screen for the Hero animation.
  static String heroTag(Employee employee) => 'employee-avatar-${employee.id}';

  @override
  Widget build(BuildContext context) {
    // Pick a colour from the name, so the same person always gets the same
    // colour (adding up the character codes is simple and stable).
    final int index =
        employee.name.codeUnits.fold(0, (sum, code) => sum + code) %
        _palette.length;
    final (Color background, Color textColor) = _palette[index];

    return Hero(
      tag: heroTag(employee),
      // The name is always written next to the avatar, so screen readers
      // do not need to read the initials too.
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Text(
            initialsOf(employee.name),
            style: TextStyle(
              color: textColor,
              fontSize: size * 0.36,
              fontWeight: FontWeight.w700,
            ),
            // Initials must fit the fixed-size circle, so they do not grow
            // with the user's text size (the readable name next to it does).
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );
  }
}
