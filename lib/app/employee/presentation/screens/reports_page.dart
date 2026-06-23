import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/employee/core/constants/app_colors.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 20, 5, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header — mirrors the home page top section style
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reports',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your billing summary and history',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withOpacity(
                          0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// Summary Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Total Usage',
                        value: '2,450 L',
                        icon: Icons.water_drop_outlined,
                        variant: _CardVariant.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Total Bill',
                        value: 'Rs 245.80',
                        icon: Icons.attach_money,
                        variant: _CardVariant.success,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Avg. Monthly',
                        value: 'Rs 81.93',
                        icon: Icons.trending_up,
                        variant: _CardVariant.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        title: 'Pending',
                        value: '1 Bill',
                        icon: Icons.pending_actions_outlined,
                        variant: _CardVariant.error,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// Section title — matches 'Recent Bills' / 'Quick Actions' style
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Monthly Usage Report',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ReportTile(
                        month: 'January',
                        usage: '520 L',
                        cost: 'Rs 45.60',
                        isPaid: true,
                      ),
                      ReportTile(
                        month: 'December',
                        usage: '430 L',
                        cost: 'Rs 38.20',
                        isPaid: true,
                      ),
                      ReportTile(
                        month: 'November',
                        usage: '580 L',
                        cost: 'Rs 52.80',
                        isPaid: false,
                      ),
                      ReportTile(
                        month: 'October',
                        usage: '490 L',
                        cost: 'Rs 42.50',
                        isPaid: true,
                      ),
                      ReportTile(
                        month: 'September',
                        usage: '510 L',
                        cost: 'Rs 44.30',
                        isPaid: true,
                      ),
                      ReportTile(
                        month: 'August',
                        usage: '470 L',
                        cost: 'Rs 40.90',
                        isPaid: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required _CardVariant variant,
  }) {
    final theme = Theme.of(context);

    final Color iconBg;
    final Color iconColor;

    switch (variant) {
      case _CardVariant.primary:
        iconBg = theme.colorScheme.primary.withOpacity(0.12);
        iconColor = theme.colorScheme.primary;
      case _CardVariant.success:
        iconBg = AppColors.success.withOpacity(0.12);
        iconColor = AppColors.success;
      case _CardVariant.warning:
        iconBg = AppColors.warning.withOpacity(0.12);
        iconColor = AppColors.warning;
      case _CardVariant.error:
        iconBg = AppColors.error.withOpacity(0.12);
        iconColor = AppColors.error;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _CardVariant { primary, success, warning, error }

class ReportTile extends StatelessWidget {
  final String month;
  final String usage;
  final String cost;
  final bool isPaid;

  const ReportTile({
    super.key,
    required this.month,
    required this.usage,
    required this.cost,
    required this.isPaid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color statusColor = isPaid ? AppColors.success : AppColors.warning;
    final IconData statusIcon = isPaid
        ? Icons.calendar_month
        : Icons.calendar_today_outlined;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(statusIcon, color: statusColor, size: 18),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    month,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$usage used',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  cost,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPaid ? 'Paid' : 'Pending',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
