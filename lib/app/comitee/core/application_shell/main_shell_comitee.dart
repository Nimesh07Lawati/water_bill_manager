// lib/core/router/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/employee/core/application_shell/main_shell_employee.dart';
import 'package:water_bill_manager/app/employee/core/constants/routes/app_routes.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/home_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/login_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/profile_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/reports_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/scan_bill_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/splash_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true, // remove in production

    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShellEmployee(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.employeeHome,
            builder: (_, _) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.employeeReports,
            builder: (_, _) => const ReportPage(),
          ),
          GoRoute(
            path: AppRoutes.employeeProfile,
            builder: (_, _) => const ProfilePage(),
          ),
          GoRoute(
            path: AppRoutes.employeeQrscanner,
            builder: (_, _) => const QrScannerPage(),
          ),
        ],
      ),
    ],
  );
}
