// lib/app/comitee/features/activity/presentation/recent_activity_section.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
import 'package:water_bill_manager/app/comitee/features/activity/data/recent_activity.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';

class RecentActivitySection extends ConsumerWidget {
  const RecentActivitySection({super.key, this.onViewAll});

  /// Where "View all" goes. Null leaves the link inert — the admin side
  /// has no full activity list screen of its own yet.
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final activityAsync = ref.watch(activityNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              onTap: onViewAll,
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
            AppLog.error('Activity feed failed to load', err, stack);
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

            // Dashboard preview — show a handful, not the full feed.
            // The full list belongs behind "View all".
            final preview = items.take(5).toList();

            return Card(
              child: Column(
                children: [
                  for (var i = 0; i < preview.length; i++)
                    AdminActivityTile(
                      title: preview[i].title,
                      subtitle: preview[i].subtitle,
                      time: preview[i].date,
                      icon: _iconFor(preview[i].type),
                      iconColor: _colorFor(preview[i].type),
                      isLast: i == preview.length - 1,
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  IconData _iconFor(ActivityType type) {
    return switch (type) {
      ActivityType.billing => Icons.receipt_long_rounded,
      ActivityType.receipt => Icons.description_rounded,
      ActivityType.payment => Icons.payments_rounded,
      ActivityType.meterReading => Icons.speed_rounded,
    };
  }

  Color _colorFor(ActivityType type) {
    return switch (type) {
      ActivityType.billing => Colors.blue,
      ActivityType.receipt => Colors.purple,
      ActivityType.payment => Colors.green,
      ActivityType.meterReading => Colors.orange,
    };
  }
}

class AdminActivityTile extends StatelessWidget {
  const AdminActivityTile({
    super.key,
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
