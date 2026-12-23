// App entry point: Flutter starts running from main().
//
// Kept to one line on purpose. Everything the app is made of is created in
// app.dart, which tests can also start with fake data.

import 'package:flutter/material.dart';

import 'package:employee_management/app.dart';

void main() {
  runApp(const StaffBoardApp());
}
