import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/report_widgets/report_shared_widget.dart';

class AnnualSummaryReportPreview extends StatelessWidget {
  const AnnualSummaryReportPreview({super.key});

  static const _rows = [
    ('January', 'Rs. 98,200', 'Rs. 31,000', 'Rs. 67,200'),
    ('February', 'Rs. 1,02,400', 'Rs. 29,500', 'Rs. 72,900'),
    ('March', 'Rs. 1,11,000', 'Rs. 34,200', 'Rs. 76,800'),
    ('April', 'Rs. 1,08,700', 'Rs. 40,100', 'Rs. 68,600'),
    ('May', 'Rs. 1,19,300', 'Rs. 38,800', 'Rs. 80,500'),
    ('June', 'Rs. 1,24,500', 'Rs. 42,300', 'Rs. 82,200'),
  ];

  static const _color = Colors.indigo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatChip(
              label: 'Total Income',
              value: 'Rs. 6,64,100',
              color: AppColors.success,
            ),
            const SizedBox(width: 10),
            StatChip(
              label: 'Total Expense',
              value: 'Rs. 2,15,900',
              color: Color(0xFFC62828),
            ),
            const SizedBox(width: 10),
            StatChip(label: 'Net', value: 'Rs. 4,48,200', color: _color),
          ],
        ),

        const SizedBox(height: 16),

        TableHeader(
          columns: const ['Month', 'Income', 'Expense', 'Net'],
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
