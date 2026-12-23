// Texts that appear in more than one place, kept together.
//
// Why: the app name and the meaning of "green" are shown on several screens.
// Writing them once means they can never disagree, and this is the first
// file to change if the app is ever translated into another language.

class AppStrings {
  AppStrings._();

  static const String appName = 'StaffBoard';
  static const String welcomeDescription =
      'See your whole team in one place and spot the people who have been '
      'with you for more than 5 years.';

  /// Text of the badge on every highlighted (green) card.
  static const String highlightBadge = '5+ years';

  /// What green means (SPEC.md, section 4).
  static const String highlightMeaning =
      'Active and more than 5 years with the organization';
}
