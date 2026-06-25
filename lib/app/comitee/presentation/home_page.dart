import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);
    final isNepali = locale.languageCode == 'ne';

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
                                'Jalayan Kanya WUSC',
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
                                  s.administrator,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),

                        /// ── Profile Avatar ────────────────────────────
                        GestureDetector(
                          onTap: () {
                            // TODO: navigate to admin profile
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
                              Icons.admin_panel_settings_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// ── Income / Expense summary strip ────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _HeaderFinanceStat(
                            label: s.monthlyIncome,
                            value: 'Rs. 1,24,500',
                            icon: Icons.arrow_upward_rounded,
                            color: Colors.greenAccent,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderFinanceStat(
                            label: s.monthlyExpense,
                            value: 'Rs. 42,300',
                            icon: Icons.arrow_downward_rounded,
                            color: Colors.redAccent.shade100,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderFinanceStat(
                            label: s.netBalance,
                            value: 'Rs. 82,200',
                            icon: Icons.account_balance_rounded,
                            color: Colors.amberAccent,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ── Dashboard Stats ───────────────────────────────────────
              Text(
                s.dashboardOverview,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  _DashboardStatCard(
                    icon: Icons.people_rounded,
                    label: s.totalConsumers,
                    value: '648',
                    color: theme.colorScheme.primary,
                  ),
                  _DashboardStatCard(
                    icon: Icons.how_to_reg_rounded,
                    label: s.activeConsumers,
                    value: '612',
                    color: AppColors.success,
                  ),
                  _DashboardStatCard(
                    icon: Icons.receipt_long_rounded,
                    label: s.totalBillCollection,
                    value: 'Rs. 1.24L',
                    color: Colors.teal,
                  ),
                  _DashboardStatCard(
                    icon: Icons.warning_amber_rounded,
                    label: s.pendingDues,
                    value: 'Rs. 18,400',
                    color: AppColors.warning,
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

              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _QuickActionItem(
                    icon: Icons.person_add_rounded,
                    label: s.addConsumer,
                    color: theme.colorScheme.primary,
                    onTap: () {
                      // TODO: navigate to add consumer
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.receipt_long_rounded,
                    label: s.billHistory,
                    color: Colors.teal,
                    onTap: () {
                      // TODO: navigate to bill history
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.trending_up_rounded,
                    label: s.income,
                    color: AppColors.success,
                    onTap: () {
                      // TODO: navigate to income management
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.trending_down_rounded,
                    label: s.expense,
                    color: AppColors.warning,
                    onTap: () {
                      // TODO: navigate to expense management
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.bar_chart_rounded,
                    label: s.reports,
                    color: Colors.purple,
                    onTap: () {
                      // TODO: navigate to reports
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.manage_accounts_rounded,
                    label: s.employees,
                    color: Colors.indigo,
                    onTap: () {
                      // TODO: navigate to employee management
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.qr_code_scanner_rounded,
                    label: s.qrGenerator,
                    color: Colors.blueGrey,
                    onTap: () {
                      // TODO: navigate to QR generator
                    },
                  ),
                  _QuickActionItem(
                    icon: Icons.settings_rounded,
                    label: s.settings,
                    color: Colors.grey,
                    onTap: () {
                      // TODO: navigate to settings
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// ── Monthly Summary ───────────────────────────────────────
              Row(
                children: [
                  Text(
                    s.thisMonthSummary,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      // TODO: navigate to full reports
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

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: [
                    _SummaryRow(
                      label: s.readings,
                      value: '612',
                      icon: Icons.speed_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: s.billsGenerated,
                      value: '598',
                      icon: Icons.receipt_long_rounded,
                      color: AppColors.success,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: s.collection,
                      value: 'Rs. 1,24,500',
                      icon: Icons.payments_rounded,
                      color: Colors.teal,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: s.pending,
                      value: '50',
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.warning,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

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
                    _AdminActivityTile(
                      title: 'Meter reading submitted',
                      subtitle: 'By Raman Upanya · 48 consumers',
                      time: '10:32 AM',
                      icon: Icons.speed_rounded,
                      iconColor: Colors.blue,
                    ),
                    _AdminActivityTile(
                      title: 'Payment received',
                      subtitle: 'Sita Sharma · WB-00422 · Rs. 450',
                      time: '10:15 AM',
                      icon: Icons.payments_rounded,
                      iconColor: Colors.green,
                    ),
                    _AdminActivityTile(
                      title: 'New consumer registered',
                      subtitle: 'Hari Prasad · WB-00651',
                      time: '09:48 AM',
                      icon: Icons.person_add_rounded,
                      iconColor: Colors.purple,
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

// ── Private Widgets ──────────────────────────────────────────────────────────

class _HeaderFinanceStat extends StatelessWidget {
  const _HeaderFinanceStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _DashboardStatCard extends StatelessWidget {
  const _DashboardStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Text(label, style: theme.textTheme.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _AdminActivityTile extends StatelessWidget {
  const _AdminActivityTile({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.iconColor,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color iconColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                time,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}
