// The real EmployeeRepository: talks to the Laravel backend over HTTP.
//
// All network code of the app lives here. If the API changes, this is the
// file to update; the screens do not change.

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:employee_management/core/config/api_config.dart';
import 'package:employee_management/features/employees/data/employee_repository.dart';
import 'package:employee_management/features/employees/data/models/employee_filters.dart';
import 'package:employee_management/features/employees/data/models/employee_page.dart';
import 'package:employee_management/features/employees/data/models/employee_summary.dart';

class ApiEmployeeRepository implements EmployeeRepository {
  // The HTTP client is passed in instead of being created inside, so a test
  // can pass a fake client that returns ready-made answers.
  // In the real app nothing is passed, so a normal client is used.
  ApiEmployeeRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// How long to wait for the backend before giving up.
  static const Duration _timeout = Duration(seconds: 10);

  static const String _unexpectedFormat =
      'The server sent data in an unexpected format.';

  @override
  Future<EmployeePage> fetchEmployees(
    EmployeeFilters filters, {
    int page = 1,
  }) async {
    final body = await _getJson(
      ApiConfig.employeesUrl({
        ...filters.toQueryParameters(),
        // Page 1 is the server's default, so it is not sent.
        if (page > 1) 'page': '$page',
      }),
    );

    // The body looks like:
    // { "data": [ { ...employee... }, ... ], "meta": { "current_page": 1, ... } }
    try {
      return EmployeePage.fromJson(body);
    } catch (_) {
      throw const EmployeeApiException(_unexpectedFormat);
    }
  }

  @override
  Future<EmployeeSummary> fetchSummary() async {
    final body = await _getJson(ApiConfig.summaryUrl);

    // The body looks like: { "data": { "total": 30, ... } }
    try {
      return EmployeeSummary.fromJson(body['data'] as Map<String, dynamic>);
    } catch (_) {
      throw const EmployeeApiException(_unexpectedFormat);
    }
  }

  /// Sends a GET request and returns the JSON body as a Map.
  /// Shared by both methods above, so error handling is written only once.
  Future<Map<String, dynamic>> _getJson(Uri url) async {
    // Step 1: send the request.
    final http.Response response;
    try {
      response = await _client
          .get(
            url,
            // Ask Laravel to always answer in JSON (also for errors).
            headers: {'Accept': 'application/json'},
          )
          .timeout(_timeout);
    } catch (_) {
      // No answer at all: backend not running, wrong address,
      // no network, or it took too long.
      throw EmployeeApiException(
        'Could not reach the server at ${ApiConfig.baseUrl}. '
        'Please check that the backend is running.',
      );
    }

    // Step 2: check the status code. 200 means "OK".
    if (response.statusCode != 200) {
      throw EmployeeApiException(
        'The server returned an error (status ${response.statusCode}).',
      );
    }

    // Step 3: turn the JSON text into a Dart Map.
    try {
      // Read the raw bytes as UTF-8 so names with special characters
      // (é, ñ, हिंदी, ...) are shown correctly.
      final text = utf8.decode(response.bodyBytes);
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      throw const EmployeeApiException(_unexpectedFormat);
    }
  }
}
