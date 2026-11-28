// lib/app/employee/features/home/presentation/employee_activity_list_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
import 'package:water_bill_manager/app/comitee/features/activity/data/recent_activity.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';

class EmployeeActivityListPage extends ConsumerWidget {
  const EmployeeActivityListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final activityAsync = ref.watch(activityNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recent Activity'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(activityNotifierProvider.notifier).refresh(),
        child: activityAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) {
            AppLog.error('Activity list failed to load', err, stack);
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load recent activity',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () =>
                          ref.read(activityNotifierProvider.notifier).refresh(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          },
          data: (items) {
            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inbox_rounded,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No recent activity',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: AdminActivityTile(
                    title: item.title,
                    subtitle: item.subtitle,
                    time: item.date,
                    icon: _iconFor(item.type),
                    iconColor: _colorFor(item.type),
                    isLast: true,
                  ),
                );
              },
            );
          },
        ),
      ),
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
