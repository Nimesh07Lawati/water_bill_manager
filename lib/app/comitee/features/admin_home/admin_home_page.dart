// lib/app/comitee/features/admin_home/admin_home_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/features/chat/presentation/chat_providers.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);

    final unreadChats = ref.watch(unreadChatCountProvider);

    final authState = ref.watch(authNotifierProvider);
    final claims = switch (authState) {
      AuthAuthenticated(:final session) => session.claims,
      _ => null,
    };

    final householdAsync = ref.watch(householdListProvider);
    final paymentAsync = ref.watch(waterPaymentNotifierProvider);
    final billingAsync = ref.watch(waterBillingNotifierProvider);
    final incomeAsync = ref.watch(waterIncomeNotifierProvider);
    final expenseAsync = ref.watch(waterExpenseNotifierProvider);

    // NOTE: every money total below folds over the *loaded page* of a
    // paginated list, not the whole dataset — there's no server-side
    // aggregate endpoint yet, so past one page these under-report. Swap
    // each for a dashboard-summary API call once one exists.
    // (Total Households is exact — it reads the server's totalItems.)
    final totalIncome = incomeAsync.value?.items.fold<double>(
      0,
      (sum, i) => sum + i.amount,
    );
    final totalExpense = expenseAsync.value?.items.fold<double>(
      0,
      (sum, e) => sum + e.amount,
    );
    final totalPayment = paymentAsync.value?.items.fold<double>(
      0,
      (sum, p) => sum + p.paidAmount,
    );
    final oldDues = billingAsync.value?.items.fold<double>(
      0,
      (sum, b) => sum + b.outstandingAmount,
    );

    final households = householdAsync.value;
    final newThisMonth = households == null
        ? null
        : _countRegisteredThisBsMonth(households.items);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const HomeTopBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refreshAll(ref),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 38),
                  children: [
                    DashboardProfileCard(
                      name: claims?.name ?? '',
                      roleLabel: claims?.role ?? '',
                      info: [
                        const DashboardInfo(
                          icon: Icons.location_on_outlined,
                          text: committeeAddress,
                        ),
                        DashboardInfo(
                          icon: Icons.mail_outline_rounded,
                          text: claims?.email ?? '',
                        ),
                        const DashboardInfo(
                          icon: Icons.call_outlined,
                          text: committeePhone,
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    DashboardStatGrid(
                      stats: [
                        DashboardStat(
                          label: 'Households',
                          value: households?.totalItems.toString(),
                          icon: Icons.checklist_rounded,
                          color: const Color(0xFF5B4BE0),
                        ),
                        DashboardStat(
                          label: 'This Month',
                          value: newThisMonth?.toString(),
                          icon: Icons.event_available_rounded,
                          color: const Color(0xFF1E9C86),
                        ),
                        DashboardStat(
                          label: 'Payment',
                          value: totalPayment == null
                              ? null
                              : s.formatAmount(totalPayment),
                          icon: Icons.receipt_rounded,
                          color: const Color(0xFF2563EB),
                        ),
                        DashboardStat(
                          label: 'Income',
                          value: totalIncome == null
                              ? null
                              : s.formatAmount(totalIncome),
                          icon: Icons.arrow_circle_up_rounded,
                          color: AppColors.success,
                        ),
                        DashboardStat(
                          label: 'Expenses',
                          value: totalExpense == null
                              ? null
                              : s.formatAmount(totalExpense),
                          icon: Icons.trending_down_rounded,
                          color: const Color(0xFFE11D48),
                        ),
                        DashboardStat(
                          label: 'Old Dues',
                          value: oldDues == null
                              ? null
                              : s.formatAmount(oldDues),
                          icon: Icons.schedule_rounded,
                          color: const Color(0xFFDD7B14),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    DashboardSectionTitle(s.quickActions),
                    const SizedBox(height: 12),
                    DashboardQuickActions(
                      actions: [
                        DashboardQuickAction(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Chat',
                          badgeCount: unreadChats,
                          onTap: () => context.push(AppRoutes.chat),
                        ),
                        DashboardQuickAction(
                          icon: Icons.arrow_circle_up_outlined,
                          label: 'Add\nIncome',
                          onTap: () =>
                              context.push(AppRoutes.adminAddWaterIncome),
                        ),
                        DashboardQuickAction(
                          icon: Icons.arrow_circle_down_outlined,
                          label: 'Add\nExpense',
                          onTap: () =>
                              context.push(AppRoutes.adminAddWaterExpense),
                        ),
                        DashboardQuickAction(
                          icon: Icons.receipt_outlined,
                          label: 'Add\nPayment',
                          // Shared add-payment screen — the admin shell has
                          // no separate route of its own for it.
                          onTap: () =>
                              context.push(AppRoutes.employeeAddWaterPayment),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    DashboardSectionCard(
                      icon: Icons.checklist_rounded,
                      title: 'Consumers',
                      subtitle: 'View and manage all household customers',
                      // Shell branch — go() so the bottom nav follows along.
                      onTap: () => context.go(AppRoutes.adminConsumer),
                    ),
                    const SizedBox(height: 12),
                    DashboardSectionCard(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Finance',
                      subtitle: 'Track income, expenses and net balance',
                      onTap: () => context.go(AppRoutes.adminFinance),
                    ),
                    const SizedBox(height: 12),
                    DashboardSectionCard(
                      icon: Icons.bar_chart_rounded,
                      title: s.reports,
                      subtitle: 'Bills, collections and due reports',
                      onTap: () => context.go(AppRoutes.adminReports),
                    ),
                    const SizedBox(height: 12),
                    DashboardSectionCard(
                      icon: Icons.groups_rounded,
                      title: s.employees,
                      subtitle: s.viewAndManageEmployees,
                      onTap: () => context.push(AppRoutes.adminStaffList),
                    ),

                    const SizedBox(height: 26),
                    const RecentActivitySection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _refreshAll(WidgetRef ref) async {
  await Future.wait([
    ref.read(householdListProvider.notifier).refresh(),
    ref.read(waterPaymentNotifierProvider.notifier).refresh(),
    ref.read(waterBillingNotifierProvider.notifier).refresh(),
    ref.read(waterIncomeNotifierProvider.notifier).refresh(),
    ref.read(waterExpenseNotifierProvider.notifier).refresh(),
    ref.read(activityNotifierProvider.notifier).refresh(),
  ]);
}

/// Counts households whose BS `registrationDate` falls in the current BS
/// month. The API hands this back as a BS string with either a dot or a
/// dash separator (e.g. "2083.07.08"), so the parts are split by hand —
/// DateTime.parse would throw on a BS year.
int _countRegisteredThisBsMonth(List<HouseholdItem> items) {
  final now = NepaliDateTime.now();
  var count = 0;
  for (final item in items) {
    final parts = item.registrationDate.split(RegExp(r'[.\-/]'));
    if (parts.length < 2) continue;
    if (int.tryParse(parts[0]) == now.year &&
        int.tryParse(parts[1]) == now.month) {
      count++;
    }
  }
  return count;
}
