import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/presentation/admin_add_water_expense.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/presentation/admin_add_water_income.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_page.dart';
import 'package:water_bill_manager/app/employee/features/billing/employe_billing_page.dart';
import 'package:water_bill_manager/app/employee/features/home/presentation/employee_activity_list_page.dart';
import 'package:water_bill_manager/app/employee/features/payment/employee_payment_page.dart';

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
        path: AppRoutes.employeeAddWaterPayment,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const EmployeeAddWaterPayemntPage(),
      ),
      GoRoute(
        // 👈moved outside ShellRoute
        path: AppRoutes.adminAddWaterIncome,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const AdminAddWaterIncomePage(),
      ),
      GoRoute(
        // 👈moved outside ShellRoute
        path: AppRoutes.adminAddWaterExpense,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const AdminAddWaterExpensePage(),
      ),
      GoRoute(
        // 👈moved outside ShellRoute
        path: AppRoutes.employeeAddWaterReceipt,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const EmployeeAddWaterReceiptPage(),
      ),
      GoRoute(
        path: AppRoutes.employeeActivityList,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const EmployeeActivityListPage(),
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
            path: AppRoutes.adminWaterBilling,

            builder: (_, _) => const WaterBillingPage(),
          ),
          GoRoute(
            path: AppRoutes.adminWaterPayment,

            builder: (_, _) => const WaterPaymentPage(),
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
