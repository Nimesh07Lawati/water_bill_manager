import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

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
              icon: Icons.payment_rounded,
              label: "Water payment",
              color: Colors.teal,
              onTap: () {
                //context.push(AppRoutes.adminWaterPayment);
              },
            ),
            QuickActionItem(
              icon: Icons.receipt_sharp,
              label: "Water Bills ",
              color: AppColors.success,
              onTap: () {
                // context.push(AppRoutes.adminWaterBilling);
              },
            ),
            QuickActionItem(
              icon: Icons.receipt_long_rounded,
              label: "Water Receipt",
              color: AppColors.warning,
              onTap: () {
                //context.push(AppRoutes.adminWaterReceipt);
              },
            ),

            QuickActionItem(
              icon: Icons.people_alt_rounded,
              label: s.employees,
              color: Colors.indigo,
              onTap: () => context.push(AppRoutes.adminStaffList),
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
