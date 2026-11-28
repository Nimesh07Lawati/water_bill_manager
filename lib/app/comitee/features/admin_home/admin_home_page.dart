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
      // HomeTopBar and its SafeArea now live in the shell, so every nav
      // destination carries the same header instead of only this page.
      body: RefreshIndicator(
        onRefresh: () => _refreshAll(ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 38),
          children: [
            DashboardProfileCard(
              name: claims?.name ?? '',
              roleLabel: claims?.role ?? '',
              // Address and phone only. The admin's email ran to two lines
              // on a phone, which made this card noticeably taller than the
              // employee one for no information anybody needed here.
              info: [
                const DashboardInfo(
                  icon: Icons.location_on_outlined,
                  text: committeeAddress,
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
                  label: s.households,
                  value: households == null
                      ? null
                      : s.formatNumber(households.totalItems),
                  icon: Icons.home_work_rounded,
                  color: const Color(0xFF5B4BE0),
                ),
                DashboardStat(
                  label: s.thisMonth,
                  value: newThisMonth == null
                      ? null
                      : s.formatNumber(newThisMonth),
                  icon: Icons.add_home_rounded,
                  color: const Color(0xFF1E9C86),
                ),
                DashboardStat(
                  label: s.payment,
                  value: totalPayment == null
                      ? null
                      : s.formatAmount(totalPayment),
                  icon: Icons.payments_rounded,
                  color: const Color(0xFF2563EB),
                ),
                DashboardStat(
                  label: s.income,
                  value: totalIncome == null
                      ? null
                      : s.formatAmount(totalIncome),
                  icon: Icons.trending_up_rounded,
                  color: AppColors.success,
                ),
                DashboardStat(
                  label: s.expense,
                  value: totalExpense == null
                      ? null
                      : s.formatAmount(totalExpense),
                  icon: Icons.trending_down_rounded,
                  color: const Color(0xFFE11D48),
                ),
                DashboardStat(
                  label: s.oldDues,
                  value: oldDues == null ? null : s.formatAmount(oldDues),
                  icon: Icons.history_rounded,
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
                  asset: 'assets/app_icons/chat.webp',
                  label: s.actionChat,
                  badgeCount: unreadChats,
                  onTap: () => context.push(AppRoutes.chat),
                ),
                DashboardQuickAction(
                  asset: 'assets/app_icons/income.webp',
                  label: s.actionAddIncome,
                  onTap: () => context.push(AppRoutes.adminAddWaterIncome),
                ),
                DashboardQuickAction(
                  asset: 'assets/app_icons/expense.webp',
                  label: s.actionAddExpense,
                  onTap: () => context.push(AppRoutes.adminAddWaterExpense),
                ),
                DashboardQuickAction(
                  icon: Icons.receipt_outlined,
                  label: s.actionAddPayment,
                  // Shared add-payment screen — the admin shell has
                  // no separate route of its own for it.
                  onTap: () => context.push(AppRoutes.employeeAddWaterPayment),
                ),
              ],
            ),

            const SizedBox(height: 26),

            DashboardSectionCard(
              icon: Icons.checklist_rounded,
              title: s.consumers,
              subtitle: s.consumersSubtitle,
              // Full-screen push, not a shell branch: Consumers has no
              // bottom-nav slot of its own to highlight.
              onTap: () => context.push(AppRoutes.adminConsumer),
            ),
            const SizedBox(height: 12),
            DashboardSectionCard(
              icon: Icons.account_balance_wallet_rounded,
              title: s.finance,
              subtitle: s.financeSubtitle,
              onTap: () => context.go(AppRoutes.adminFinance),
            ),
            const SizedBox(height: 12),
            DashboardSectionCard(
              icon: Icons.bar_chart_rounded,
              title: s.reports,
              subtitle: s.reportsSubtitle,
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
