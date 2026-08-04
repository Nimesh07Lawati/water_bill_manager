// lib/app/comitee/features/finance/data/water_expense_mapper.dart

import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';

extension WaterExpenseMapper on WaterExpenseModel {
  FinanceEntry toFinanceEntry() {
    return FinanceEntry(
      id: id,
      title: vendorName.isNotEmpty ? '$vendorName · $expensesNo' : expensesNo,
      category: category,
      amount: amount,
      // Same BS→AD assumption/caveat as WaterIncomeMapper — verify against
      // your actual Nepali date package API.
      date: NepaliDateTime.parse(expensesDate).toDateTime(),
      type: TransactionType.expense,
      note: description.isEmpty ? null : description,
    );
  }
}
