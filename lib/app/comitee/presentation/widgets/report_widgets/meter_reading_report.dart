import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/report_widgets/report_shared_widget.dart';

class MeterReadingsReportPreview extends StatelessWidget {
  const MeterReadingsReportPreview({super.key});

  static const _rows = [
    ('WB-00422', 'Sita Sharma', '1,240', '1,258', '18 kL'),
    ('WB-00651', 'Hari Prasad', '3,102', '3,127', '25 kL'),
    ('WB-00318', 'Ram Bahadur', '870', '885', '15 kL'),
    ('WB-00209', 'Gita Rai', '2,455', '2,475', '20 kL'),
    ('WB-00774', 'Bishnu Karki', '610', '621', '11 kL'),
  ];

  static const _color = Colors.blueGrey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatChip(label: 'Readings', value: '612', color: _color),
            const SizedBox(width: 10),
            StatChip(
              label: 'Total Units',
              value: '9,840 kL',
              color: Colors.teal,
            ),
            const SizedBox(width: 10),
            StatChip(
              label: 'Avg/Consumer',
              value: '16.1 kL',
              color: Colors.indigo,
            ),
          ],
        ),

        const SizedBox(height: 16),

        TableHeader(
          columns: const ['Meter ID', 'Consumer', 'Prev', 'Current', 'Units'],
          color: _color,
        ),

        ...List.generate(_rows.length, (i) {
          final r = _rows[i];
          return TableRowReport(
            cells: [r.$1, r.$2, r.$3, r.$4, r.$5],
            isEven: i.isEven,
          );
        }),
      ],
    );
  }
}
