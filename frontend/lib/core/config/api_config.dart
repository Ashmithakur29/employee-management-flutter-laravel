// API settings: where the Flutter app finds the Laravel backend.
//
// Why this file exists:
// The backend address is different depending on where the app runs
// (Chrome, Android emulator, real phone). Keeping it in ONE place means
// screens and repositories never hard-code an address.

import 'package:flutter/foundation.dart';

class ApiConfig {
  // Private constructor: this class only holds settings,
  // so nobody needs to create an object of it.
  ApiConfig._();

  // A value given when starting the app, for example:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000
  // If nothing is given, this is an empty string.
  static const String _baseUrlFromCommandLine = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Address of the Laravel backend, without a trailing slash.
  static String get baseUrl {
    // 1. A value given on the command line always wins.
    //    (Needed for a real phone, which must use the laptop's Wi-Fi IP.)
    if (_baseUrlFromCommandLine.isNotEmpty) {
      return _baseUrlFromCommandLine;
    }

    // 2. Android emulator: inside the emulator, "localhost" means the
    //    emulator itself, not the laptop. 10.0.2.2 is the emulator's
    //    special address that points to the laptop.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    // 3. Web (Chrome) runs on the laptop itself, so localhost works.
    return 'http://127.0.0.1:8000';
  }

  /// GET /api/employees, with optional filters (SPEC.md, section 5.1).
  /// Example result: http://127.0.0.1:8000/api/employees?status=active
  static Uri employeesUrl([Map<String, String> queryParameters = const {}]) {
    final url = Uri.parse('$baseUrl/api/employees');
    // Only add "?..." when there is at least one filter, so the plain
    // URL stays clean.
    return queryParameters.isEmpty
        ? url
        : url.replace(queryParameters: queryParameters);
  }

  /// GET /api/employees/summary (SPEC.md, section 5.2).
  static Uri get summaryUrl => Uri.parse('$baseUrl/api/employees/summary');
}
