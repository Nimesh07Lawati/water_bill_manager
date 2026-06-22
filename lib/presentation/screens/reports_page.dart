import 'package:flutter/material.dart';
import 'package:water_bill_manager/core/constants/app_colors.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    title: 'Total Usage',
                    value: '2,450 L',
                    icon: Icons.water_drop,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    title: 'Total Bill',
                    value: '\$245.80',
                    icon: Icons.attach_money,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    title: 'Avg. Monthly',
                    value: '\$81.93',
                    icon: Icons.trending_up,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    title: 'Pending',
                    value: '1 Bill',
                    icon: Icons.pending_actions,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Monthly Usage Report',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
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
                      cost: '\$45.60',
                    ),
                    ReportTile(
                      month: 'December',
                      usage: '430 L',
                      cost: '\$38.20',
                    ),
                    ReportTile(
                      month: 'November',
                      usage: '580 L',
                      cost: '\$52.80',
                    ),
                    ReportTile(
                      month: 'October',
                      usage: '490 L',
                      cost: '\$42.50',
                    ),
                    ReportTile(
                      month: 'September',
                      usage: '510 L',
                      cost: '\$44.30',
                    ),
                    ReportTile(
                      month: 'August',
                      usage: '470 L',
                      cost: '\$40.90',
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

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportTile extends StatelessWidget {
  final String month;
  final String usage;
  final String cost;

  const ReportTile({
    super.key,
    required this.month,
    required this.usage,
    required this.cost,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.calendar_month, color: theme.colorScheme.primary),
        title: Text(month),
        subtitle: Text('Usage: $usage'),
        trailing: Text(
          cost,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: () {},
      ),
    );
  }
}
