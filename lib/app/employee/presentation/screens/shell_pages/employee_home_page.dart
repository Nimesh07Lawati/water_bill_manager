import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/home_page_stat_card.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/quick_action_items.dart';

class EmployeeHomePage extends ConsumerWidget {
  const EmployeeHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final authState = ref.watch(authNotifierProvider);
    final userName = switch (authState) {
      AuthAuthenticated(:final session) => session.claims.name,
      _ => '',
    };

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

              const SizedBox(height: 20),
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
                    icon: Icons.person_add_alt_1_rounded,
                    label: "add Household",
                    color: theme.colorScheme.primary,
                    onTap: () => {context.push(AppRoutes.employeeAddHousehold)},
                  ),
                  QuickActionItem(
                    icon: Icons.groups_rounded,
                    label: "view Household",
                    color: AppColors.success,
                    onTap: () => {
                      context.push(AppRoutes.employeeViewHousehold),
                    },
                  ),
                  QuickActionItem(
                    icon: Icons.speed_rounded,
                    label: "add Meter Reading",
                    color: AppColors.warning,
                    onTap: () => {
                      context.push(AppRoutes.employeeAddMeterReading),
                    },
                  ),
                  QuickActionItem(
                    icon: Icons.receipt_long_rounded,
                    label: "view Meter Reading",
                    color: theme.colorScheme.secondary,
                    onTap: () => {
                      context.push(AppRoutes.employeeMeterReadingList),
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              /// ── Today's Stats ─────────────────────────────────────────
              Text(
                s.todaysOverview,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.speed_rounded,
                      label: s.readingsDone,
                      value: '12',
                      total: '45',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.receipt_long_rounded,
                      label: s.billsGenerated,
                      value: '10',
                      total: '45',
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.pending_actions_rounded,
                      label: s.pending,
                      value: '33',
                      total: '45',
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// ── Weekly Stats Strip ────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_view_week_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      s.thisWeek,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const Spacer(),
                    WeekStat(label: s.readings, value: '68'),
                    const SizedBox(width: 16),
                    WeekStat(label: s.bills, value: '61'),
                    const SizedBox(width: 16),
                    WeekStat(
                      label: s.collection,
                      value: 'Rs. 12.4k',
                      highlight: true,
                      color: AppColors.success,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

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
                      // TODO: navigate to full activity list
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

              Card(
                child: Column(
                  children: const [
                    ActivityTile(
                      name: 'Raman Upanya',
                      consumerId: 'WB-00421',
                      reading: '1,245 L',
                      time: '10:32 AM',
                      status: ActivityStatus.billed,
                    ),
                    ActivityTile(
                      name: 'Sita Sharma',
                      consumerId: 'WB-00422',
                      reading: '980 L',
                      time: '10:15 AM',
                      status: ActivityStatus.billed,
                    ),
                    ActivityTile(
                      name: 'Hari Prasad',
                      consumerId: 'WB-00423',
                      reading: '1,102 L',
                      time: '09:58 AM',
                      status: ActivityStatus.readingOnly,
                      isLast: true,
                    ),
                  ],
                ),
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
                      s.leftCount(33),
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
}
