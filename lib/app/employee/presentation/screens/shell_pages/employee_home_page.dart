import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/home_page_stat_card.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/quick_action_items.dart';

enum StatsPeriod { today, thisWeek, thisMonth }

class _PeriodStats {
  final String readingsValue;
  final String readingsTotal;
  final String billsValue;
  final String billsTotal;
  final String pendingValue;
  final String pendingTotal;

  const _PeriodStats({
    required this.readingsValue,
    required this.readingsTotal,
    required this.billsValue,
    required this.billsTotal,
    required this.pendingValue,
    required this.pendingTotal,
  });
}

class EmployeeHomePage extends ConsumerStatefulWidget {
  const EmployeeHomePage({super.key});

  @override
  ConsumerState<EmployeeHomePage> createState() => _EmployeeHomePageState();
}

class _EmployeeHomePageState extends ConsumerState<EmployeeHomePage> {
  StatsPeriod _selectedPeriod = StatsPeriod.today;

  // TODO: replace with real data from your provider, keyed by period.
  static const Map<StatsPeriod, _PeriodStats> _statsByPeriod = {
    StatsPeriod.today: _PeriodStats(
      readingsValue: '12',
      readingsTotal: '45',
      billsValue: '10',
      billsTotal: '45',
      pendingValue: '33',
      pendingTotal: '45',
    ),
    StatsPeriod.thisWeek: _PeriodStats(
      readingsValue: '68',
      readingsTotal: '210',
      billsValue: '61',
      billsTotal: '210',
      pendingValue: '84',
      pendingTotal: '210',
    ),
    StatsPeriod.thisMonth: _PeriodStats(
      readingsValue: '240',
      readingsTotal: '900',
      billsValue: '215',
      billsTotal: '900',
      pendingValue: '310',
      pendingTotal: '900',
    ),
  };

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final authState = ref.watch(authNotifierProvider);
    final userName = switch (authState) {
      AuthAuthenticated(:final session) => session.claims.name,
      _ => '',
    };

    final stats = _statsByPeriod[_selectedPeriod]!;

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
                    icon: Icons.payments_rounded,
                    label: 'Add Payment',
                    color: AppColors.success,
                    onTap: () {
                      context.push(AppRoutes.adminAddWaterPayment);
                    },
                  ),
                  QuickActionItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Add Receipt',
                    color: theme.colorScheme.secondary,
                    onTap: () {
                      context.push(AppRoutes.adminAddWaterReceipt);
                    },
                  ),
                  QuickActionItem(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Add Household',
                    color: theme.colorScheme.primary,
                    onTap: () => context.push(AppRoutes.employeeAddHousehold),
                  ),
                  QuickActionItem(
                    icon: Icons.speed_rounded,
                    label: 'Add Meter Reading',
                    color: AppColors.warning,
                    onTap: () =>
                        context.push(AppRoutes.employeeAddMeterReading),
                  ),
                  QuickActionItem(
                    icon: Icons.groups_rounded,
                    label: 'View Households',
                    color: theme.colorScheme.tertiary,
                    onTap: () => context.push(AppRoutes.employeeViewHousehold),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              /// ── Today's Stats ─────────────────────────────────────────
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

              const SizedBox(height: 10),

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

              /// Smaller stat cards — wrapped tighter; for a proper resize
              /// share StatCard's source so padding/font can shrink internally.
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.speed_rounded,
                      label: s.readingsDone,
                      value: stats.readingsValue,
                      total: stats.readingsTotal,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      icon: Icons.receipt_long_rounded,
                      label: s.billsGenerated,
                      value: stats.billsValue,
                      total: stats.billsTotal,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      icon: Icons.pending_actions_rounded,
                      label: s.pending,
                      value: stats.pendingValue,
                      total: stats.pendingTotal,
                      color: AppColors.warning,
                    ),
                  ),
                ],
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
