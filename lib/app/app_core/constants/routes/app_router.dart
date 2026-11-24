import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/notification_settings_page.dart';
import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/help_support_page.dart';
import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/admin_edit_profile_page.dart';
import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/admin_change_password_page.dart';
import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/screens/sign_up_screen.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/presentation/admin_add_water_expense.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/presentation/admin_add_water_income.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_page.dart';
import 'package:water_bill_manager/app/employee/features/billing/employe_billing_page.dart';
import 'package:water_bill_manager/app/employee/features/home/presentation/employee_activity_list_page.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/household_location_page.dart';
import 'package:water_bill_manager/app/employee/features/payment/employee_payment_page.dart';

/// Provider that builds the GoRouter instance. Referenced from
/// MaterialApp.router(routerConfig: ref.watch(appRouterProvider)).
final appRouterProvider = Provider<GoRouter>(
  (ref) => AppRouter.buildRouter(ref),
);

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();
  static final _adminShellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter buildRouter(Ref ref) {
    final authListenable = _AuthChangeNotifier(ref);

    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,
      refreshListenable: authListenable,
      redirect: (context, state) {
        final authState = ref.read(authNotifierProvider);
        final location = state.matchedLocation;

        final isAuthed = authState is AuthAuthenticated;
        final goingToLogin = location == AppRoutes.login;
        final goingToSplash = location == AppRoutes.splash;
        final goingToSignUp = location == AppRoutes.signUp;

        // Not authenticated and trying to reach a protected route → login.
        if (!isAuthed && !goingToLogin && !goingToSplash && !goingToSignUp) {
          return AppRoutes.login;
        }

        // Already authenticated but sitting on login/sign-up → send
        // them to the right home based on role.
        if (isAuthed && (goingToLogin || goingToSignUp)) {
          final role = authState.session.claims.role;
          return role == 'khaneypaniadmin'
              ? AppRoutes.adminHome
              : AppRoutes.employeeHome;
        }

        return null;
      },

      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, _) => const SplashScreen(),
        ),
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: AppRoutes.signUp,

          builder: (_, _) => const SignUpScreen(),
        ),

        // ── Chat (both roles) ──────────────────────────────────
        GoRoute(
          path: AppRoutes.chat,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const ChatListPage(),
        ),
        GoRoute(
          path: AppRoutes.chatConversation,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) =>
              ChatConversationPage(contact: state.extra! as ChatUser),
        ),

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
          path: AppRoutes.adminAddWaterIncome,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const AdminAddWaterIncomePage(),
        ),
        GoRoute(
          path: AppRoutes.adminAddWaterExpense,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const AdminAddWaterExpensePage(),
        ),
        GoRoute(
          path: AppRoutes.employeeWaterReceipt,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const WaterReceiptPage(),
        ),
        GoRoute(
          path: AppRoutes.employeeActivityList,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const EmployeeActivityListPage(),
        ),
        GoRoute(
          path: AppRoutes.adminBillHistory,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const BillHistoryPage(),
        ),
        GoRoute(
          path: AppRoutes.adminAddStaff,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const AddStaffScreen(),
        ),
        GoRoute(
          path: AppRoutes.adminStaffList,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const StaffListScreen(),
        ),
        GoRoute(
          path: AppRoutes.adminEditProfile,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const AdminEditProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.adminChangePassword,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const AdminChangePasswordPage(),
        ),
        GoRoute(
          path: AppRoutes.adminNotificationSettings,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const NotificationSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.helpAndSupport,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const HelpSupportPage(),
        ),
        GoRoute(
          path: AppRoutes.employeeProfile,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const EmployeeProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.employeeViewHousehold,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const ViewHouseholdsPage(),
        ),
        GoRoute(
          path: AppRoutes.employeeHouseholdLocation,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final household = state.extra as HouseholdItem;
            return HouseholdLocationPage(household: household);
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
          parentNavigatorKey: _rootNavigatorKey,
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
            // Inside the shell, not at root level: Profile is a bottom-nav
            // destination now, so it has to keep the nav bar and FAB on
            // screen. A root-level route would replace the whole shell.
            GoRoute(
              path: AppRoutes.adminProfile,
              builder: (_, _) => const AdminProfilePage(),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bridges Riverpod's authNotifierProvider into a Listenable GoRouter can
/// watch. Every auth-state change (login, logout, or the 401 interceptor
/// calling `.reset()`) triggers GoRouter to re-run `redirect` for the
/// current location — this is what actually sends the user to /login
/// when their token expires, instead of leaving them stuck on screen
/// with a raw 401 error.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(this._ref) {
    _ref.listen(authNotifierProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
}
