import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/report_widgets/report_shared_widget.dart';

class BillCollectionReportPreview extends StatelessWidget {
  const BillCollectionReportPreview({super.key});

  static const _rows = [
    ('WB-00422', 'Sita Sharma', 'June 2025', 'Rs. 450', 'Paid'),
    ('WB-00651', 'Hari Prasad', 'June 2025', 'Rs. 620', 'Unpaid'),
    ('WB-00318', 'Ram Bahadur', 'June 2025', 'Rs. 380', 'Overdue'),
    ('WB-00209', 'Gita Rai', 'May 2025', 'Rs. 510', 'Paid'),
    ('WB-00774', 'Bishnu Karki', 'May 2025', 'Rs. 290', 'Paid'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const color = Colors.teal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// ── Summary strip ──────────────────────────────────────────────
        Row(
          children: [
            StatChip(label: 'Total Bills', value: '598', color: color),
            const SizedBox(width: 10),
            StatChip(
              label: 'Collected',
              value: 'Rs. 1,24,500',
              color: AppColors.success,
            ),
            const SizedBox(width: 10),
            StatChip(
              label: 'Pending',
              value: 'Rs. 18,400',
              color: AppColors.warning,
            ),
          ],
        ),

        const SizedBox(height: 16),

        /// ── Table header ───────────────────────────────────────────────
        TableHeader(
          columns: const ['Meter ID', 'Consumer', 'Month', 'Amount', 'Status'],
          color: color,
        ),

        /// ── Rows ───────────────────────────────────────────────────────
        ...List.generate(_rows.length, (i) {
          final r = _rows[i];
          final isEven = i.isEven;
          return TableRowReport(
            cells: [r.$1, r.$2, r.$3, r.$4, r.$5],
            isEven: isEven,
            statusIndex: 4,
          );
        }),
      ],
    );
  }
}
