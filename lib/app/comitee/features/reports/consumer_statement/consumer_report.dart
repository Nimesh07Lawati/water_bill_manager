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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 32,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 44,
                columnSpacing: 20,
                columns: const [
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Reference')),
                  DataColumn(label: Text('Description')),
                  DataColumn(label: Text('Debit'), numeric: true),
                  DataColumn(label: Text('Credit'), numeric: true),
                  DataColumn(label: Text('Balance'), numeric: true),
                ],
                rows: statement.transactions.map((t) {
                  return DataRow(
                    cells: [
                      DataCell(Text(t.date, style: theme.textTheme.bodySmall)),
                      DataCell(
                        Text(
                          t.referenceNumber,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      DataCell(
                        Text(t.description, style: theme.textTheme.bodySmall),
                      ),
                      DataCell(
                        Text(
                          t.debit > 0 ? formatAmount(t.debit) : '-',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: t.debit > 0 ? Colors.redAccent : null,
                            fontWeight: t.debit > 0 ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          t.credit > 0 ? formatAmount(t.credit) : '-',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: t.credit > 0 ? Colors.green : null,
                            fontWeight: t.credit > 0 ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          formatAmount(t.balance),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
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
