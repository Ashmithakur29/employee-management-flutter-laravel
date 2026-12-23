// Tests for ApiEmployeeRepository, the class that talks to Laravel.
//
// MockClient (from the http package) replaces the real internet: it
// returns ready-made answers, so these tests need no running backend.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:employee_management/features/employees/data/api_employee_repository.dart';
import 'package:employee_management/features/employees/data/employee_repository.dart';
import 'package:employee_management/features/employees/data/models/employee_filters.dart';

import '../../../helpers/sample_data.dart';

/// A JSON answer, encoded as UTF-8 bytes like a real server sends it.
http.Response jsonResponse(Object body, {int status = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

/// The "meta" part of a one-page answer.
Map<String, dynamic> metaFor(int total) => {
  'current_page': 1,
  'last_page': 1,
  'total': total,
};

void main() {
  test('sends the filters as query parameters and reads the list', () async {
    late http.Request sentRequest;
    final repository = ApiEmployeeRepository(
      client: MockClient((request) async {
        sentRequest = request;
        return jsonResponse({
          'data': [employeeJson()],
          'meta': metaFor(1),
        });
      }),
    );

    final page = await repository.fetchEmployees(
      const EmployeeFilters(search: 'priya', status: StatusFilter.active),
    );

    expect(sentRequest.url.path, '/api/employees');
    expect(sentRequest.url.queryParameters, {
      'search': 'priya',
      'status': 'active',
    });
    expect(sentRequest.headers['Accept'], 'application/json');
    expect(page.employees.single.name, 'Priya Sharma');
    expect(page.total, 1);
    expect(page.hasMore, isFalse);
  });

  test('no connection becomes a readable message', () async {
    final repository = ApiEmployeeRepository(
      client: MockClient(
        (_) => throw http.ClientException('Connection refused'),
      ),
    );

    expect(
      repository.fetchSummary(),
      throwsA(
        isA<EmployeeApiException>().having(
          (e) => e.message,
          'message',
          contains('Could not reach the server'),
        ),
      ),
    );
  });
}
