import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/report_preview_helpers.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';

/// Repurposed "Consumer" tile — shows a consumer's billing statement
/// (ConsumerStatement API). Requires a specific consumer to be selected;
/// pass the household's real houseHoldId (GUID), not the display consumerId.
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
          if (statement.transactions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
            ...statement.transactions
                .take(3)
                .map(
                  (t) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.description,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          t.debit > 0
                              ? '+ Rs. ${t.debit}'
                              : '- Rs. ${t.credit}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: t.debit > 0
                                ? Colors.redAccent
                                : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (statement.transactions.length > 3)
              Text(
                '+ ${statement.transactions.length - 3} more transactions',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
