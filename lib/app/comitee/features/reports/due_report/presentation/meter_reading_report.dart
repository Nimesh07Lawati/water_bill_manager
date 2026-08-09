import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/report_preview_helpers.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';

/// Repurposed from "Meter Readings" to "Due Details" — shows a
/// per-consumer breakdown of individual outstanding bills
/// (DueDetailsReport API). Requires a specific consumer.
class MeterReadingsReportPreview extends ConsumerWidget {
  const MeterReadingsReportPreview({super.key, required this.houseHoldId});

  final String? houseHoldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final id = houseHoldId;
    if (id == null) {
      return const SelectConsumerPrompt();
    }

    final detailsAsync = ref.watch(dueDetailsReportProvider(id));

    return detailsAsync.when(
      loading: () => const PreviewLoading(),
      error: (error, _) => PreviewError(message: error.toString()),
      data: (report) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.consumerName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${report.consumerId} · Meter: ${report.waterMeterNumber}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PreviewStatColumn(
                  label: 'Total Outstanding',
                  value: report.totalOutstanding,
                  color: Colors.redAccent,
                ),
              ),
              Expanded(
                child: PreviewStatColumn(
                  label: 'Bills Due',
                  value: report.outstandingCount,
                ),
              ),
            ],
          ),
          if (report.bills.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
            ...report.bills.map(
              (bill) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bill.billingNumber,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${bill.billingDate} · ${bill.dueDays}d overdue',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rs. ${bill.outStandingAmount}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
