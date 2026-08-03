import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/report_widgets/report_shared_widget.dart';

class IncomeReportPreview extends StatelessWidget {
  const IncomeReportPreview({super.key});

  static const _rows = [
    ('01 Jun 2025', 'Bill Payment', 'WB-00422 · Sita Sharma', 'Rs. 450'),
    ('02 Jun 2025', 'Bill Payment', 'WB-00209 · Gita Rai', 'Rs. 510'),
    ('03 Jun 2025', 'Connection Fee', 'WB-00651 · Hari Prasad', 'Rs. 1,500'),
    ('05 Jun 2025', 'Bill Payment', 'WB-00774 · Bishnu Karki', 'Rs. 290'),
    ('07 Jun 2025', 'Fine', 'WB-00318 · Ram Bahadur', 'Rs. 200'),
  ];

  static const _color = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatChip(label: 'Total Entries', value: '124', color: _color),
            const SizedBox(width: 10),
            StatChip(
              label: 'Total Income',
              value: 'Rs. 1,24,500',
              color: _color,
            ),
            const SizedBox(width: 10),
            StatChip(
              label: 'This Month',
              value: 'Rs. 42,300',
              color: Colors.teal,
            ),
          ],
        ),

        const SizedBox(height: 16),

        TableHeader(
          columns: const ['Date', 'Type', 'Source', 'Amount'],
          color: _color,
        ),

        ...List.generate(_rows.length, (i) {
          final r = _rows[i];
          return TableRowReport(
            cells: [r.$1, r.$2, r.$3, r.$4],
            isEven: i.isEven,
          );
        }),
      ],
    );
  }
}
