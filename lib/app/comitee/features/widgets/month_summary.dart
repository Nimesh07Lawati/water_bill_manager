import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

/// Static placeholder version — swap back to the provider-driven build
/// once the real data sources (readings count, billing/payment/income
/// notifiers) are ready to wire back in.
class ThisMonthSummarySection extends StatelessWidget {
  const ThisMonthSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'This Month Summary',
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
                'View All',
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
              SummaryRow(
                label: 'Readings',
                value: '—',
                icon: Icons.speed_rounded,
                color: theme.colorScheme.primary,
              ),
              const Divider(height: 20),
              SummaryRow(
                label: 'Bills Generated',
                value: '0',
                icon: Icons.receipt_long_rounded,
                color: AppColors.success,
              ),
              const Divider(height: 20),
              SummaryRow(
                label: 'Collection',
                value: 'Rs. 0',
                icon: Icons.payments_rounded,
                color: Colors.teal,
              ),
              const Divider(height: 20),
              SummaryRow(
                label: 'Pending',
                value: '0',
                icon: Icons.pending_actions_rounded,
                color: AppColors.warning,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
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
