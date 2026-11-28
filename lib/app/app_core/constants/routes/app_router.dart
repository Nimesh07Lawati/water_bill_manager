import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/notification_settings_page.dart';
import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/help_support_page.dart';
import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/admin_edit_profile_page.dart';
import 'package:water_bill_manager/app/comitee/features/admin_profile/screens/admin_change_password_page.dart';
import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/screens/sign_up_screen.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/screens/forgot_password_screen.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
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
      // Off deliberately: this flag reprints the entire forty-route tree
      // on every boot and then logs bare `going to /x` lines. _NavLogger
      // below reports the same navigations one readable line at a time.
      debugLogDiagnostics: false,
      observers: [_NavLogger()],
      refreshListenable: authListenable,
      redirect: (context, state) {
        final authState = ref.read(authNotifierProvider);
        final location = state.matchedLocation;

        final isAuthed = authState is AuthAuthenticated;
        final goingToLogin = location == AppRoutes.login;
        final goingToSplash = location == AppRoutes.splash;
        final goingToSignUp = location == AppRoutes.signUp;
        final goingToForgotPassword = location == AppRoutes.forgotPassword;

        // Not authenticated and trying to reach a protected route → login.
        if (!isAuthed &&
            !goingToLogin &&
            !goingToSplash &&
            !goingToSignUp &&
            !goingToForgotPassword) {
          AppLog.nav(
            AppRoutes.login,
            detail: 'redirect: not signed in · wanted $location',
          );
          return AppRoutes.login;
        }

        // Already authenticated but sitting on one of the pre-login
        // screens → send them to the right home based on role.
        if (isAuthed &&
            (goingToLogin || goingToSignUp || goingToForgotPassword)) {
          final role = authState.session.claims.role;
          final home = role == 'khaneypaniadmin'
              ? AppRoutes.adminHome
              : AppRoutes.employeeHome;
          AppLog.nav(home, detail: 'redirect: signed in as $role');
          return home;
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
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (_, _) => const ForgotPasswordScreen(),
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
          // `extra` is the household to edit; absent means add a new one.
          builder: (_, state) =>
              AddHouseholdPage(household: state.extra as HouseholdItem?),
        ),

        // Root level rather than inside the admin shell: Consumers has no
        // bottom-nav slot, so showing it under the shell left the nav bar on
        // screen with nothing selected and no way back. Pushed full-screen,
        // it gets a back arrow instead.
        GoRoute(
          path: AppRoutes.adminConsumer,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const AdminConsumersScreen(),
        ),

        // ── Employee Shell ─────────────────────────────────────
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          observers: [_NavLogger()],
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
          observers: [_NavLogger()],
          builder: (context, state, child) => MainShellAdmin(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.adminHome,
              builder: (_, _) => const AdminHomeScreen(),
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

/// Reports navigation to the console, one line per transition.
///
/// go_router names each page after its path (`state.name ?? state.path`), so
/// `settings.name` is the route the reader is looking for.
///
/// A separate instance is attached to each Navigator: the root one and the
/// two shells. An observer tracks a single navigator, so sharing one instance
/// across all three would leave two of them reporting against the wrong one.
/// Observing three navigators does mean the same transition can surface more
/// than once, which is what [_log] filters.
class _NavLogger extends NavigatorObserver {
  /// Last entry printed, shared across all three instances — which is the
  /// point, since the duplicates come from different navigators.
  static String? _lastEntry;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log(
      route,
      previousRoute == null ? null : 'from ${_nameOf(previousRoute)}',
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // previousRoute is the one being revealed, which is where the user now
    // actually is — so that, not the popped route, is the destination.
    _log(previousRoute, 'popped ${_nameOf(route)}');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _log(newRoute, 'replaced ${_nameOf(oldRoute)}');
  }

  /// Two kinds of entry are dropped, both of which are artifacts of watching
  /// three navigators rather than things that happened:
  ///
  /// Unnamed routes are the shell wrappers go_router builds around a
  /// ShellRoute's children. They are structure, not destinations, and the
  /// child route that follows names the real one.
  ///
  /// An entry identical to the one just printed — same destination *and* same
  /// detail — is the root and shell navigators both reporting one transition.
  /// Comparing the detail too is what makes this safe: arriving at a route a
  /// second time always does so from somewhere, and a pop in between logs its
  /// own entry, so a genuine return trip never collapses into one of these.
  void _log(Route<dynamic>? route, String? detail) {
    final name = route?.settings.name;
    if (name == null) return;

    final entry = '$name|$detail';
    if (entry == _lastEntry) return;

    _lastEntry = entry;
    AppLog.nav(name, detail: detail);
  }

  static String _nameOf(Route<dynamic>? route) => route?.settings.name ?? '—';
}
