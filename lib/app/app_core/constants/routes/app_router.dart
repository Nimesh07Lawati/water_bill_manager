import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart'
    hide Consumer;
import 'package:water_bill_manager/app/comitee/core/application_shell/main_shell_comitee.dart';
import 'package:water_bill_manager/app/comitee/presentation/add_pages/add_water_payment_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/add_pages/admin_add_water_receipt.dart';
import 'package:water_bill_manager/app/comitee/presentation/add_pages/admin_add_consumer_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/admIn_shell_pages/admin_profile_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/admIn_shell_pages/admin_reports_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/admin_consumers_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/admIn_shell_pages/admin_finance_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/bill_history_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/admIn_shell_pages/admin_home_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/water_billing_page.dart';
import 'package:water_bill_manager/app/comitee/presentation/water_receipt_page.dart';
import 'package:water_bill_manager/app/comitee/staff_management/presentation/screens/admin_add_staff_page.dart';
import 'package:water_bill_manager/app/comitee/staff_management/presentation/screens/staff_list_page.dart';
import 'package:water_bill_manager/app/employee/core/application_shell/main_shell_employee.dart';
import 'package:water_bill_manager/app/employee/data/model/consumer_model.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/add_house_hold_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/add_meter_reading.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/args/meter_reading_prefill.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/consumer_detail_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/see_meter_reading.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/shell_pages/employe_billing_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/shell_pages/employee_payment_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/shell_pages/employee_profile_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/view_households.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/create_bill_args.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/create_bill_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/shell_pages/employee_home_page.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/screens/login_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/consumer_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/qr_scanner_page.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/screens/splash_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();
  static final _adminShellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),

      // ── Root-level full-screen routes ──────────────────────
      GoRoute(
        path: AppRoutes.employeeQrscanner,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const QrScannerPage(),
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
        // 👈moved outside ShellRoute
        path: AppRoutes.adminAddConsumer,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const AdminAddConsumerPage(),
      ),
      GoRoute(
        // 👈moved outside ShellRoute
        path: AppRoutes.adminWaterBilling,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const WaterBillingPage(),
      ),
      GoRoute(
        // 👈moved outside ShellRoute
        path: AppRoutes.adminAddWaterPayment,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const AdminAddWaterPaymentPage(),
      ),
      GoRoute(
        // 👈moved outside ShellRoute
        path: AppRoutes.adminAddWaterReceipt,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const AdminAddWaterReceiptPage(),
      ),
      GoRoute(
        path: AppRoutes.adminBillHistory,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const BillHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.adminAddStaff,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const AddStaffScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminWaterReceipt,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const WaterReceiptPage(),
      ),
      GoRoute(
        path: AppRoutes.adminStaffList,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const StaffListScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminProfile,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const AdminProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.employeeProfile,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const EmployeeProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.employeeViewHousehold,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const ViewHouseholdsPage(),
      ),
      GoRoute(
        path: AppRoutes.employeeMeterReadingList,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final householdId = state.extra as String? ?? '';
          return MeterReadingList(householdId: householdId);
        },
      ),
      GoRoute(
        path: AppRoutes.employeeAddMeterReading,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final prefill = state.extra as MeterReadingPrefill?;
          return AddMeterReadingPage(prefill: prefill);
        },
      ),
      GoRoute(
        path: AppRoutes.employeeAddHousehold,
        parentNavigatorKey:
            _rootNavigatorKey, // ← this is the key, keeps it outside the shell
        builder: (_, _) => const AddHouseholdPage(),
      ),

      // ── Employee Shell ─────────────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShellEmployee(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.employeeHome,
            builder: (_, _) => const EmployeeHomePage(),
          ),
          GoRoute(
            path: AppRoutes.employeeConsumer,
            builder: (_, _) => const ConsumersPage(),
          ),
          GoRoute(
            path: AppRoutes.employeeConsumerDetails,
            builder: (context, state) {
              final consumer = state.extra as Consumer;
              return ConsumerDetailPage(consumer: consumer);
            },
          ),
          GoRoute(
            path: AppRoutes.employeeBilling,
            builder: (_, _) => const EmployeeBillingPage(),
          ),
          GoRoute(
            path: AppRoutes.employeePayment,
            builder: (_, _) => const EmployeePaymentPage(),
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
            builder: (_, _) => const AdminHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminConsumer,
            builder: (_, _) => const AdminConsumersScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminFinance,
            builder: (_, _) => const AdminFinanceScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (_, _) => const AdminReportScreen(),
          ),
          //  adminAddConsumer removed from here
        ],
      ),
    ],
  );
}
