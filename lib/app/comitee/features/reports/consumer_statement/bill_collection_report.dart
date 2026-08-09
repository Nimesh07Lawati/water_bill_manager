import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/report_preview_helpers.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';

String _agingBucket(int days) {
  if (days <= 30) return '0-30';
  if (days <= 60) return '31-60';
  if (days <= 90) return '61-90';
  return '90+';
}

/// Due Report — outstanding-dues summary across consumers, with local
/// search + aging filters. Tapping "View" on a row drills into Due Details
/// for that consumer via [onViewDetails].
///
/// NOTE: the mockup also had a "Ward" filter, but DueReportItem carries no
/// ward field yet — omitted until that's available on the API response.
class BillCollectionReportPreview extends ConsumerStatefulWidget {
  const BillCollectionReportPreview({
    super.key,
    required this.houseHoldId,
    this.onViewDetails,
  });

  final String? houseHoldId;
  final void Function(String houseHoldId, String consumerName)? onViewDetails;

  @override
  ConsumerState<BillCollectionReportPreview> createState() =>
      _BillCollectionReportPreviewState();
}

class _BillCollectionReportPreviewState
    extends ConsumerState<BillCollectionReportPreview> {
  final _searchController = TextEditingController();
  final String _search = '';
  final String _aging = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DueReportItem> _filter(List<DueReportItem> items) {
    return items.where((item) {
      final matchesSearch =
          _search.isEmpty ||
          item.consumerName.toLowerCase().contains(_search.toLowerCase()) ||
          item.consumerId.toLowerCase().contains(_search.toLowerCase());
      final matchesAging =
          _aging == 'All' || _agingBucket(item.oldersDueDays) == _aging;
      return matchesSearch && matchesAging;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueAsync = ref.watch(dueReportsProvider(widget.houseHoldId));

    return dueAsync.when(
      loading: () => const PreviewLoading(),
      error: (error, _) => PreviewError(message: error.toString()),
      data: (report) {
        final filtered = _filter(report.items);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: PreviewStatColumn(
                    label: 'Total Consumers',
                    value: report.totalConsumer,
                  ),
                ),
                Expanded(
                  child: PreviewStatColumn(
                    label: 'Outstanding Bills',
                    value: report.totalOutStandingBillCount,
                  ),
                ),
                Expanded(
                  child: PreviewStatColumn(
                    label: 'Total Outstanding',
                    value: report.totalOutstandingAmount,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
            const SizedBox(height: 8),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  report.items.isEmpty
                      ? 'No outstanding dues'
                      : 'No consumers match this filter',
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
                  dataRowMinHeight: 40,
                  dataRowMaxHeight: 48,
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('Consumer')),
                    DataColumn(label: Text('Bills'), numeric: true),
                    DataColumn(label: Text('Outstanding'), numeric: true),
                    DataColumn(label: Text('Oldest Due')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: filtered.map((item) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            item.consumerName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${item.outStandingBillCount}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        DataCell(
                          Text(
                            formatAmount(item.outStandingBillAmount),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${item.oldersDueDays} days',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        DataCell(
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: widget.onViewDetails == null
                                ? null
                                : () => widget.onViewDetails!(
                                    item.houseHoldsId,
                                    item.consumerName,
                                  ),
                            child: const Text('View'),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }
}
