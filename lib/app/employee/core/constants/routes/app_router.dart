// lib/core/router/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/employee/core/application_shell/main_shell_employee.dart';
import 'package:water_bill_manager/app/employee/core/constants/routes/app_routes.dart';
import 'package:water_bill_manager/app/employee/data/model/consumer_model.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/consumer_detail_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/create_bill_args.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/create_bill_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/home_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/login_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/consumer_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/reports_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/qr_scanner_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/splash_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.employeeQrscanner,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const QrScannerPage(),
      ),
      GoRoute(
        path: AppRoutes.employeeCreateBill,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final prefilled = state.extra as CreateBillArgs?;
          return CreateBillPage(args: prefilled);
        },
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShellEmployee(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.employeeHome,
            builder: (_, __) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.employeeReports,
            builder: (_, __) => const ReportPage(),
          ),
          GoRoute(
            path: AppRoutes.employeeConsumer,
            builder: (_, __) => const ConsumersPage(),
          ),
          GoRoute(
            path: AppRoutes.employeeConsumerDetails,
            builder: (context, state) {
              final consumer = state.extra as Consumer;
              return ConsumerDetailPage(consumer: consumer);
            },
          ),
        ],
      ),
    ],
  );
}
