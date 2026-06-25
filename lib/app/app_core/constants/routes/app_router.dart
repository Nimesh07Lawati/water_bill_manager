import 'package:water_bill_manager/app/app_core/extension/import_extension.dart'
    hide Consumer;
import 'package:water_bill_manager/app/comitee/core/application_shell/main_shell_comitee.dart';
import 'package:water_bill_manager/app/comitee/presentation/admin_add_consumer_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/admin_reports_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/consumers_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/finance_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/home_page.dart';
import 'package:water_bill_manager/app/employee/core/application_shell/main_shell_employee.dart';
import 'package:water_bill_manager/app/employee/data/model/consumer_model.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/consumer_detail_page.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/create_bill_args.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/create_bill_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/home_page.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/login_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/consumer_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/qr_scanner_page.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/splash_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();
  static final _adminShellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),

      // ── Root-level full-screen routes ──────────────────────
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
      GoRoute(
        // 👈 moved outside ShellRoute
        path: AppRoutes.adminAddConsumer,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AdminAddConsumerPage(),
      ),

      // ── Employee Shell ─────────────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShellEmployee(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.employeeHome,
            builder: (_, __) => const HomePage(),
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

      // ── Admin Shell ────────────────────────────────────────
      ShellRoute(
        navigatorKey: _adminShellNavigatorKey,
        builder: (context, state, child) => MainShellAdmin(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.adminHome,
            builder: (_, __) => const AdminHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminConsumer,
            builder: (_, __) => const AdminConsumersScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminFinance,
            builder: (_, __) => const AdminFinanceScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (_, __) => const AdminReportsScreen(),
          ),
          // 👆 adminAddConsumer removed from here
        ],
      ),
    ],
  );
}
