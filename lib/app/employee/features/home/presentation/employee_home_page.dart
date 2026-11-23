// lib/app/employee/features/home/presentation/employee_home_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/features/chat/presentation/chat_providers.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';
import 'package:water_bill_manager/app/employee/features/home/presentation/water_billing_stats_provider.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart';

class EmployeeHomePage extends ConsumerWidget {
  const EmployeeHomePage({super.key});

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
    final readingTotalAsync = ref.watch(meterReadingTotalProvider);
    final billingCountsAsync = ref.watch(waterBillingCountsProvider);
    final paymentAsync = ref.watch(waterPaymentNotifierProvider);

    // waterBillingCountsProvider keeps the failure on the Left rather than
    // throwing, so unwrap it to null and let the tiles show an em dash.
    final counts = billingCountsAsync.value?.fold(
      (failure) => null,
      (counts) => counts,
    );

    // NOTE: `total` on the counts is the server's own figure, but the
    // per-status breakdown (paid / overdue / outstanding) and the payment
    // sum below are both folded over a single loaded page — there's no
    // aggregate endpoint yet, so past one page they under-report. Same
    // caveat as the admin dashboard; swap both for a summary API call
    // when one exists.
    final collected = paymentAsync.value?.items.fold<double>(
      0,
      (sum, p) => sum + p.paidAmount,
    );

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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    DashboardProfileCard(
                      name: claims?.name ?? '',
                      roleLabel: claims?.role ?? '',
                      info: [
                        DashboardInfo(
                          icon: Icons.badge_outlined,
                          text: s.meterReader,
                        ),
                        DashboardInfo(
                          icon: Icons.mail_outline_rounded,
                          text: claims?.email ?? '',
                        ),
                        // The committee's branch, not the reader's own
                        // address — there's no personal address on the JWT.
                        const DashboardInfo(
                          icon: Icons.location_on_outlined,
                          text: committeeAddress,
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    DashboardStatGrid(
                      stats: [
                        DashboardStat(
                          label: 'Households',
                          value: householdAsync.value?.totalItems.toString(),
                          icon: Icons.home_work_rounded,
                          color: const Color(0xFF5B4BE0),
                        ),
                        DashboardStat(
                          label: s.readings,
                          value: readingTotalAsync.value?.toString(),
                          icon: Icons.speed_rounded,
                          color: const Color(0xFF1E9C86),
                        ),
                        DashboardStat(
                          label: s.bills,
                          value: counts?.total.toString(),
                          icon: Icons.receipt_long_rounded,
                          color: const Color(0xFF2563EB),
                        ),
                        DashboardStat(
                          label: s.collection,
                          value: collected == null
                              ? null
                              : s.formatAmount(collected),
                          icon: Icons.payments_rounded,
                          color: AppColors.success,
                        ),
                        DashboardStat(
                          label: 'Overdue',
                          value: counts?.overdue.toString(),
                          icon: Icons.assignment_late_rounded,
                          color: const Color(0xFFE11D48),
                        ),
                        DashboardStat(
                          label: s.pending,
                          value: counts?.outstanding.toString(),
                          icon: Icons.pending_actions_rounded,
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
                          icon: Icons.speed_outlined,
                          label: 'Add\nReading',
                          // Prefill is optional — the form opens empty when
                          // it isn't reached via a QR scan.
                          onTap: () =>
                              context.push(AppRoutes.employeeAddMeterReading),
                        ),
                        DashboardQuickAction(
                          icon: Icons.receipt_outlined,
                          label: 'Add\nPayment',
                          onTap: () =>
                              context.push(AppRoutes.employeeAddWaterPayment),
                        ),
                        DashboardQuickAction(
                          icon: Icons.person_add_alt_1_outlined,
                          label: 'Add\nHousehold',
                          onTap: () =>
                              context.push(AppRoutes.employeeAddHousehold),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    DashboardSectionCard(
                      icon: Icons.groups_rounded,
                      title: 'Households',
                      subtitle: 'View and manage registered households',
                      onTap: () =>
                          context.push(AppRoutes.employeeViewHousehold),
                    ),
                    const SizedBox(height: 12),
                    DashboardSectionCard(
                      icon: Icons.receipt_long_rounded,
                      title: s.bills,
                      subtitle: 'Generate and review water bills',
                      // Shell branch — go() so the bottom nav follows along.
                      onTap: () => context.go(AppRoutes.adminWaterBilling),
                    ),
                    const SizedBox(height: 12),
                    DashboardSectionCard(
                      icon: Icons.payments_rounded,
                      title: 'Payments',
                      subtitle: 'Record and track collections',
                      onTap: () => context.go(AppRoutes.adminWaterPayment),
                    ),
                    const SizedBox(height: 12),
                    DashboardSectionCard(
                      icon: Icons.description_rounded,
                      title: 'Receipts',
                      subtitle: 'View receipts issued to households',
                      onTap: () => context.push(AppRoutes.employeeWaterReceipt),
                    ),

                    const SizedBox(height: 26),
                    RecentActivitySection(
                      onViewAll: () =>
                          context.push(AppRoutes.employeeActivityList),
                    ),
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
  ref.invalidate(meterReadingTotalProvider);
  ref.invalidate(waterBillingCountsProvider);
  await Future.wait([
    ref.read(householdListProvider.notifier).refresh(),
    ref.read(waterPaymentNotifierProvider.notifier).refresh(),
    ref.read(activityNotifierProvider.notifier).refresh(),
  ]);
}
