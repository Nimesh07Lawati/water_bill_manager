import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/comitee/features/activity/data/recent_activity.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/core/widgets/home_page_stat_card.dart';
import 'package:water_bill_manager/app/employee/core/widgets/quick_action_items.dart';
import 'package:water_bill_manager/app/employee/features/home/presentation/water_billing_stats_provider.dart';

enum StatsPeriod { today, thisWeek, thisMonth }

class EmployeeHomePage extends ConsumerStatefulWidget {
  const EmployeeHomePage({super.key});

  @override
  ConsumerState<EmployeeHomePage> createState() => _EmployeeHomePageState();
}

class _EmployeeHomePageState extends ConsumerState<EmployeeHomePage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final authState = ref.watch(authNotifierProvider);
    final userName = switch (authState) {
      AuthAuthenticated(:final session) => session.claims.name,
      _ => '',
    };

    // --- Firebase name lookup, kept for reference / future Firebase restore ---
    // AuthAuthenticated(:final user) => user.displayName ?? user.email,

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
              /// ── Header ─────────────────────────────────────────────
              /// Lifted off the page with a soft shadow + rounded card.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: theme.colorScheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        color: theme.colorScheme.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push(AppRoutes.employeeProfile),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.meterReader,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.55,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        // TODO: navigate to notifications screen
                      },
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.surfaceContainerLow,
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.12,
                            ),
                          ),
                        ),
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.75,
                          ),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ── Monthly Stats (static) ────────────────────────────────
              /// Hardcoded for now — swap for a real provider once monthly
              /// aggregation is available on the backend.
              Text(
                'This Month',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MonthlyStatCard(
                      icon: Icons.speed_rounded,
                      label: 'Readings',
                      value: '182',
                      total: '210',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MonthlyStatCard(
                      icon: Icons.receipt_long_rounded,
                      label: 'Bills Generated',
                      value: '164',
                      total: '210',
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MonthlyStatCard(
                      icon: Icons.payments_rounded,
                      label: 'Collected',
                      value: 'Rs. 82K',
                      total: 'Rs. 96K',
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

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
                    label: 'View Receipt',
                    color: theme.colorScheme.secondary,
                    onTap: () {
                      context.push(AppRoutes.employeeWaterReceipt);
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

// ── Monthly stat card ─────────────────────────────────────────────────────────
// Local to this page — no external StatCard widget exists in the project, so
// this mirrors the icon-chip + value/label style already used by
// _QuickActionCard / ActivityTile / PendingTile in recent_activities.dart.

class _MonthlyStatCard extends StatelessWidget {
  const _MonthlyStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 17),
            ),
            const SizedBox(height: 10),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(
                    text: ' / $total',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
