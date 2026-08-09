import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/report_preview_helpers.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';

/// Repurposed "Bill Collection" tile — shows outstanding dues (DueReports
/// API). Works with or without a specific consumer: leave houseHoldId
/// null for "All Consumers".
class BillCollectionReportPreview extends ConsumerWidget {
  const BillCollectionReportPreview({super.key, required this.houseHoldId});

  final String? houseHoldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dueAsync = ref.watch(dueReportsProvider(houseHoldId));

    return dueAsync.when(
      loading: () => const PreviewLoading(),
      error: (error, _) => PreviewError(message: error.toString()),
      data: (report) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: PreviewStatColumn(
                  label: 'Total Outstanding',
                  value: report.totalOutstandingAmount,
                  color: Colors.redAccent,
                ),
              ),
              Expanded(
                child: PreviewStatColumn(
                  label: 'Consumers',
                  value: report.totalConsumer,
                ),
              ),
              Expanded(
                child: PreviewStatColumn(
                  label: 'Bills Due',
                  value: report.totalOutStandingBillCount,
                ),
              ),
            ],
          ),
          if (report.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
            ...report.items
                .take(4)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.consumerName,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${item.consumerId} · ${item.oldersDueDays}d overdue',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Rs. ${item.outStandingBillAmount}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (report.items.length > 4)
              Text(
                '+ ${report.items.length - 4} more consumers',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'No outstanding dues',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
