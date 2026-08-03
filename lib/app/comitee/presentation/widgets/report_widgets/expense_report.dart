import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/report_widgets/report_shared_widget.dart';

class ExpenseReportPreview extends StatelessWidget {
  const ExpenseReportPreview({super.key});

  static const _rows = [
    ('02 Jun 2025', 'Maintenance', 'Pipe repair – Ward 4', 'Rs. 8,500'),
    ('04 Jun 2025', 'Salary', 'Staff payroll – June', 'Rs. 22,000'),
    ('06 Jun 2025', 'Electricity', 'Pump station bill', 'Rs. 4,200'),
    ('10 Jun 2025', 'Equipment', 'Meter replacement × 3', 'Rs. 6,000'),
    ('15 Jun 2025', 'Miscellaneous', 'Office supplies', 'Rs. 1,600'),
  ];

  static const _color = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatChip(label: 'Total Entries', value: '38', color: _color),
            const SizedBox(width: 10),
            StatChip(
              label: 'Total Expense',
              value: 'Rs. 42,300',
              color: _color,
            ),
            const SizedBox(width: 10),
            StatChip(
              label: 'Largest',
              value: 'Rs. 22,000',
              color: AppColors.warning,
            ),
          ],
        ),

        const SizedBox(height: 16),

        TableHeader(
          columns: const ['Date', 'Category', 'Description', 'Amount'],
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
