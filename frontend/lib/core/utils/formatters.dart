// Small helper functions that turn data into readable text.
//
// Why a separate file: these are plain functions with no UI, so they are
// easy to reuse and easy to test on their own.
// We avoid adding a date package (like intl) because we only need one format.

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a date like "12 Apr 2018".
String formatDate(DateTime date) {
  // DateTime months go from 1 to 12, but list positions start at 0.
  final month = _monthNames[date.month - 1];
  return '${date.day} $month ${date.year}';
}

/// Formats years of service like "Less than 1 year", "1 year" or "8 years".
String formatYearsOfService(int years) {
  if (years < 1) return 'Less than 1 year';
  if (years == 1) return '1 year';
  return '$years years';
}

/// The initials shown in an avatar: "Priya Sharma" -> "PS",
/// "Mohammed Al Farsi" -> "MF" (first and last name), "Madonna" -> "M".
String initialsOf(String name) {
  // Split on any amount of spaces and drop empty pieces.
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  if (words.length == 1) return words.first[0].toUpperCase();
  return '${words.first[0]}${words.last[0]}'.toUpperCase();
}
