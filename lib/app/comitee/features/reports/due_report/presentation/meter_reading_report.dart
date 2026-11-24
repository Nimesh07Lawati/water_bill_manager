import 'package:water_bill_manager/app/comitee/features/reports/report_record_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/report_preview_helpers.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';

/// Due Details — every individual outstanding bill for one consumer.
/// This is the drill-down opened from a Due Report row.
class MeterReadingsReportPreview extends ConsumerWidget {
  const MeterReadingsReportPreview({super.key, required this.houseHoldId});

  final String? houseHoldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final id = houseHoldId;
    if (id == null) {
      return const SelectConsumerPrompt(
        message: 'Select a consumer to view their due details',
      );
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
          const SizedBox(height: 12),
          Divider(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
          const SizedBox(height: 8),
          if (report.bills.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No outstanding bills for this consumer',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            // Card per bill rather than a six-column table — outstanding
            // and due used to sit off the right edge of a phone.
            Column(
              children: [
                for (final bill in report.bills)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportRecordCard(
                      title: bill.billingNumber,
                      subtitle: bill.billingDate,
                      rows: [
                        ReportField('Total', formatAmount(bill.totalAmount)),
                        ReportField(
                          'Paid',
                          formatAmount(bill.paidAmount),
                          color: Colors.green,
                        ),
                        ReportField('Due', '${bill.dueDays} days'),
                        ReportField(
                          'Outstanding',
                          formatAmount(bill.outStandingAmount),
                          color: Colors.redAccent,
                          emphasis: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
