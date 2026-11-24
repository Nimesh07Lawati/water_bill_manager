import 'package:water_bill_manager/app/comitee/features/reports/report_record_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/report_preview_helpers.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';

/// Consumer Statement — full transaction ledger for one household,
/// matching the Date/Reference/Description/Debit/Credit/Balance layout.
class ConsumerReportPreview extends ConsumerWidget {
  const ConsumerReportPreview({super.key, required this.houseHoldId});

  final String? houseHoldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final id = houseHoldId;
    if (id == null) {
      return const SelectConsumerPrompt();
    }

    final statementAsync = ref.watch(consumerStatementProvider(id));

    return statementAsync.when(
      loading: () => const PreviewLoading(),
      error: (error, _) => PreviewError(message: error.toString()),
      data: (statement) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            statement.consumerName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${statement.consumerId} · Meter: ${statement.meterNumber}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PreviewStatColumn(
                  label: 'Billed',
                  value: statement.totalBilled,
                ),
              ),
              Expanded(
                child: PreviewStatColumn(
                  label: 'Paid',
                  value: statement.totalPaid,
                  color: Colors.green,
                ),
              ),
              Expanded(
                child: PreviewStatColumn(
                  label: 'Outstanding',
                  value: statement.outStandingAmount,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
          const SizedBox(height: 8),
          if (statement.transactions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No transactions on record',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            // Card per transaction rather than a six-column table — the
            // running balance used to sit off the right edge of a phone.
            Column(
              children: [
                for (final t in statement.transactions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportRecordCard(
                      title: t.description,
                      subtitle: t.referenceNumber,
                      rows: [
                        ReportField('Date', t.date),
                        if (t.debit > 0)
                          ReportField(
                            'Debit',
                            formatAmount(t.debit),
                            color: Colors.redAccent,
                          ),
                        if (t.credit > 0)
                          ReportField(
                            'Credit',
                            formatAmount(t.credit),
                            color: Colors.green,
                          ),
                        ReportField(
                          'Balance',
                          formatAmount(t.balance),
                          emphasis: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Outstanding: Rs. ${formatAmount(statement.outStandingAmount)}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
