import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/report_widgets/report_shared_widget.dart';

class ConsumerReportPreview extends StatelessWidget {
  const ConsumerReportPreview({super.key});

  static const _rows = [
    ('WB-00422', 'Sita Sharma', 'Ward 3', 'Active', 'Rs. 450'),
    ('WB-00651', 'Hari Prasad', 'Ward 5', 'Active', 'Rs. 620'),
    ('WB-00318', 'Ram Bahadur', 'Ward 2', 'Overdue', 'Rs. 380'),
    ('WB-00209', 'Gita Rai', 'Ward 1', 'Active', 'Rs. 510'),
    ('WB-00774', 'Bishnu Karki', 'Ward 4', 'Inactive', 'Rs. 0'),
  ];

  static const _color = Colors.purple;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatChip(label: 'Total', value: '648', color: _color),
            const SizedBox(width: 10),
            StatChip(label: 'Active', value: '612', color: AppColors.success),
            const SizedBox(width: 10),
            StatChip(label: 'Inactive', value: '36', color: AppColors.warning),
          ],
        ),

        const SizedBox(height: 16),

        TableHeader(
          columns: const ['Meter ID', 'Name', 'Ward', 'Status', 'Last Bill'],
          color: _color,
        ),

        ...List.generate(_rows.length, (i) {
          final r = _rows[i];
          return TableRowReport(
            cells: [r.$1, r.$2, r.$3, r.$4, r.$5],
            isEven: i.isEven,
            statusIndex: 3,
          );
        }),
      ],
    );
  }
}
