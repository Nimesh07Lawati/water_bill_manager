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
      // HomeTopBar and its SafeArea now live in the shell, so every nav
      // destination carries the same header instead of only this page.
      body: RefreshIndicator(
        onRefresh: () => _refreshAll(ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            DashboardProfileCard(
              name: claims?.name ?? '',
              roleLabel: claims?.role ?? '',
              info: [
                DashboardInfo(icon: Icons.badge_outlined, text: s.meterReader),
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
                  label: s.households,
                  value: householdAsync.value == null
                      ? null
                      : s.formatNumber(householdAsync.value!.totalItems),
                  icon: Icons.home_work_rounded,
                  color: const Color(0xFF5B4BE0),
                ),
                DashboardStat(
                  label: s.readings,
                  value: readingTotalAsync.value == null
                      ? null
                      : s.formatNumber(readingTotalAsync.value!),
                  asset: 'assets/app_icons/meter.webp',
                  color: const Color(0xFF1E9C86),
                ),
                DashboardStat(
                  label: s.bills,
                  value: counts == null ? null : s.formatNumber(counts.total),
                  asset: 'assets/app_icons/water_bill.webp',
                  color: const Color(0xFF2563EB),
                ),
                DashboardStat(
                  label: s.collection,
                  value: collected == null ? null : s.formatAmount(collected),
                  asset: 'assets/app_icons/collection.webp',
                  color: AppColors.success,
                ),
                DashboardStat(
                  label: s.overdue,
                  value: counts == null ? null : s.formatNumber(counts.overdue),
                  asset: 'assets/app_icons/overdue.webp',
                  color: const Color(0xFFE11D48),
                ),
                DashboardStat(
                  label: s.pending,
                  value: counts == null
                      ? null
                      : s.formatNumber(counts.outstanding),
                  asset: 'assets/app_icons/pending.webp',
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
                  // Same glyph as the Readings stat above: both are about the
                  // meter, and two different drawings of it on one screen
                  // read as two different things.
                  asset: 'assets/app_icons/meter.webp',
                  label: s.actionAddReading,
                  // Prefill is optional — the form opens empty when
                  // it isn't reached via a QR scan.
                  onTap: () => context.push(AppRoutes.employeeAddMeterReading),
                ),
                DashboardQuickAction(
                  asset: 'assets/app_icons/add_payment.webp',
                  label: s.actionAddPayment,
                  onTap: () => context.push(AppRoutes.employeeAddWaterPayment),
                ),
                DashboardQuickAction(
                  // The nav bar's house glyph with a "+" badge: there is no
                  // add-a-household drawing to be had, and a person-plus icon
                  // names a different thing than the action does.
                  asset: 'assets/app_icons/home_icon.webp',
                  showAddBadge: true,
                  label: s.actionAddHousehold,
                  onTap: () => context.push(AppRoutes.employeeAddHousehold),
                ),
              ],
            ),

            const SizedBox(height: 26),

            DashboardSectionCard(
              asset: 'assets/app_icons/home_icon.webp',
              title: s.households,
              subtitle: s.householdsSubtitle,
              onTap: () => context.push(AppRoutes.employeeViewHousehold),
            ),
            const SizedBox(height: 12),
            DashboardSectionCard(
              // Same glyph as the Bills stat above — one word, one drawing.
              asset: 'assets/app_icons/water_bill.webp',
              title: s.bills,
              subtitle: s.billsSubtitle,
              // Shell branch — go() so the bottom nav follows along.
              onTap: () => context.go(AppRoutes.adminWaterBilling),
            ),
            const SizedBox(height: 12),
            DashboardSectionCard(
              // Matches the Payments tab in the nav bar, which this card
              // navigates to.
              asset: 'assets/app_icons/credit-card.webp',
              title: s.payments,
              subtitle: s.paymentsSubtitle,
              onTap: () => context.go(AppRoutes.adminWaterPayment),
            ),
            const SizedBox(height: 12),
            DashboardSectionCard(
              asset: 'assets/app_icons/invoice.webp',
              title: s.receipts,
              subtitle: s.receiptsSubtitle,
              onTap: () => context.push(AppRoutes.employeeWaterReceipt),
            ),

            const SizedBox(height: 26),
            RecentActivitySection(
              onViewAll: () => context.push(AppRoutes.employeeActivityList),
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
