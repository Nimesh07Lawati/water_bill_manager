import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';

class QuickActionsSection extends ConsumerWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            QuickActionItem(
              icon: Icons.person_add_rounded,
              label: s.addConsumer,
              color: theme.colorScheme.primary,
              onTap: () {
                // TODO: navigate to add consumer
              },
            ),
            QuickActionItem(
              icon: Icons.receipt_long_rounded,
              label: s.billHistory,
              color: Colors.teal,
              onTap: () {
                // TODO: navigate to bill history
              },
            ),
            QuickActionItem(
              icon: Icons.trending_up_rounded,
              label: s.income,
              color: AppColors.success,
              onTap: () {
                // TODO: navigate to income management
              },
            ),
            QuickActionItem(
              icon: Icons.trending_down_rounded,
              label: s.expense,
              color: AppColors.warning,
              onTap: () {
                // TODO: navigate to expense management
              },
            ),
            QuickActionItem(
              icon: Icons.bar_chart_rounded,
              label: s.reports,
              color: Colors.purple,
              onTap: () {
                // TODO: navigate to reports
              },
            ),
            QuickActionItem(
              icon: Icons.manage_accounts_rounded,
              label: s.employees,
              color: Colors.indigo,
              onTap: () {
                // TODO: navigate to employee management
              },
            ),
            QuickActionItem(
              icon: Icons.qr_code_scanner_rounded,
              label: s.qrGenerator,
              color: Colors.blueGrey,
              onTap: () {
                // TODO: navigate to QR generator
              },
            ),
            QuickActionItem(
              icon: Icons.settings_rounded,
              label: s.settings,
              color: Colors.grey,
              onTap: () {
                // TODO: navigate to settings
              },
            ),
          ],
        ),
      ],
    );
  }
}

class QuickActionItem extends StatelessWidget {
  const QuickActionItem({
    super.key,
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
