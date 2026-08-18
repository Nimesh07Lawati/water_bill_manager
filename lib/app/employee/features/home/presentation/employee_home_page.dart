import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/comitee/features/activity/data/recent_activity.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';
import 'package:water_bill_manager/app/employee/core/widgets/home_page_stat_card.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/core/widgets/quick_action_items.dart';
import 'package:water_bill_manager/app/employee/features/home/presentation/water_billing_stats_provider.dart';

enum StatsPeriod { today, thisWeek, thisMonth }

class EmployeeHomePage extends ConsumerStatefulWidget {
  const EmployeeHomePage({super.key});

  @override
  ConsumerState<EmployeeHomePage> createState() => _EmployeeHomePageState();
}

class _EmployeeHomePageState extends ConsumerState<EmployeeHomePage> {
  // NOTE: period tabs are currently visual-only — no filter logic wired up
  // yet, so switching tabs doesn't change the stats below.
  StatsPeriod _selectedPeriod = StatsPeriod.today;

  String _periodLabel(StatsPeriod period, dynamic s) {
    switch (period) {
      case StatsPeriod.today:
        return 'Today';
      case StatsPeriod.thisWeek:
        return 'This Week';
      case StatsPeriod.thisMonth:
        return 'This Month';
    }
  }

  String _fmt(int? n) => n?.toString() ?? '—';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final authState = ref.watch(authNotifierProvider);
    final userName = switch (authState) {
      AuthAuthenticated(:final session) => session.claims.name,
      _ => '',
    };

    final billingCountsAsync = ref.watch(waterBillingCountsProvider);
    final counts = billingCountsAsync.value?.fold(
      (failure) => null,
      (counts) => counts,
    );
    final activityAsync = ref.watch(activityNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ── Welcome Card ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ── User Info + Avatar ────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.welcomeBack,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  s.meterReader,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),

                        /// ── Profile Avatar (Tappable) ─────────────────
                        GestureDetector(
                          onTap: () {
                            context.push(AppRoutes.employeeProfile);
                          },
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2,
                              ),
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    s.todaysOverview,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                ],
              ),

              const SizedBox(height: 15),

              /// ── Period Filter ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: StatsPeriod.values.map((period) {
                    final isSelected = period == _selectedPeriod;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPeriod = period),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              _periodLabel(period, s),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.6,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              /// ── Stat Cards ───────────────────────────────────────────
              /// Readings Done is a placeholder (no readings repo wired up
              /// here yet). Bills Generated / Pending come from
              /// waterBillingCountsProvider — raw counts, no period
              /// filtering applied.
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.speed_rounded,
                      label: s.readingsDone,
                      value: '—',
                      total: '—',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      icon: Icons.receipt_long_rounded,
                      label: s.billsGenerated,
                      value: _fmt(counts?.paid),
                      total: _fmt(counts?.total),
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      icon: Icons.pending_actions_rounded,
                      label: s.pending,
                      value: _fmt(counts?.outstanding),
                      total: _fmt(counts?.total),
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// ── Quick Actions ─────────────────────────────────────────
              Text(
                s.quickActions,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              QuickActionsGrid(
                actions: <QuickActionItem>[
                  QuickActionItem(
                    icon: Icons.payments_rounded,
                    label: 'Add Payment',
                    color: AppColors.success,
                    onTap: () {
                      context.push(AppRoutes.employeeAddWaterPayment);
                    },
                  ),
                  QuickActionItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Add Receipt',
                    color: theme.colorScheme.secondary,
                    onTap: () {
                      context.push(AppRoutes.employeeAddWaterReceipt);
                    },
                  ),
                  QuickActionItem(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Add Household',
                    color: theme.colorScheme.primary,
                    onTap: () => context.push(AppRoutes.employeeAddHousehold),
                  ),
                  /* QuickActionItem(
                    icon: Icons.speed_rounded,
                    label: 'Add Meter Reading',
                    color: AppColors.warning,
                    onTap: () =>
                        context.push(AppRoutes.employeeAddMeterReading),
                  ),*/
                  QuickActionItem(
                    icon: Icons.groups_rounded,
                    label: 'View Households',
                    color: theme.colorScheme.tertiary,
                    onTap: () => context.push(AppRoutes.employeeViewHousehold),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              /// ── Recent Activity ───────────────────────────────────────
              Row(
                children: [
                  Text(
                    s.recentActivity,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      context.push(AppRoutes.employeeActivityList);
                    },
                    child: Text(
                      s.viewAll,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              activityAsync.when(
                loading: () => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (err, stack) {
                  debugPrint('Activity feed error: $err');
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('Could not load recent activity'),
                    ),
                  );
                },
                data: (items) {
                  if (items.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'No recent activity',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }

                  final preview = items.take(5).toList();

                  return Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < preview.length; i++)
                          AdminActivityTile(
                            title: preview[i].title,
                            subtitle: preview[i].subtitle,
                            time: preview[i].date,
                            icon: _activityIcon(preview[i].type),
                            iconColor: _activityColor(preview[i].type),
                            isLast: i == preview.length - 1,
                          ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              /// ── Pending Consumers ─────────────────────────────────────
              Row(
                children: [
                  Text(
                    s.pendingConsumers,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      s.leftCount(counts?.outstanding ?? 0),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: const [
                    PendingTile(
                      name: 'Gita Thapa',
                      consumerId: 'WB-00424',
                      address: 'Damak-1, Jhapa',
                    ),
                    PendingTile(
                      name: 'Bikash Rai',
                      consumerId: 'WB-00425',
                      address: 'Damak-6, Jhapa',
                    ),
                    PendingTile(
                      name: 'Sunita Karki',
                      consumerId: 'WB-00426',
                      address: 'Damak-4, Jhapa',
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  IconData _activityIcon(ActivityType type) {
    return switch (type) {
      ActivityType.billing => Icons.receipt_long_rounded,
      ActivityType.receipt => Icons.description_rounded,
      ActivityType.payment => Icons.payments_rounded,
      ActivityType.meterReading => Icons.speed_rounded,
    };
  }

  Color _activityColor(ActivityType type) {
    return switch (type) {
      ActivityType.billing => Colors.blue,
      ActivityType.receipt => Colors.purple,
      ActivityType.payment => Colors.green,
      ActivityType.meterReading => Colors.orange,
    };
  }
}
