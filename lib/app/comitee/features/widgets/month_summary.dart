import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

class ThisMonthSummarySection extends ConsumerWidget {
  const ThisMonthSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              SummaryRow(
                label: s.readings,
                value: s.formatNumber(612),
                icon: Icons.speed_rounded,
                color: theme.colorScheme.primary,
              ),
              const Divider(height: 20),
              SummaryRow(
                label: s.billsGenerated,
                value: s.formatNumber(598),
                icon: Icons.receipt_long_rounded,
                color: AppColors.success,
              ),
              const Divider(height: 20),
              SummaryRow(
                label: s.collection,
                value: s.formatAmount(124500),
                icon: Icons.payments_rounded,
                color: Colors.teal,
              ),
              const Divider(height: 20),
              SummaryRow(
                label: s.pending,
                value: s.formatNumber(50),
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
