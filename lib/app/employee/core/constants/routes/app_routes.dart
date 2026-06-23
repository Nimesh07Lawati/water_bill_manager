// lib/core/router/app_routes.dart
abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/home';
  static const kids = '/home/kids';
  static const parent = '/home/parent';
  static const profile = '/profile/:id';

  // Employee shell
  static const employeeShell = '/employee';
  static const employeeHome = '/employee/home';
  static const employeeReports = '/employee/reports';
  static const employeeProfile = '/employee/profile';
}
